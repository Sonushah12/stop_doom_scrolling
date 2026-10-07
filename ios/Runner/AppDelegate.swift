import Flutter
import UIKit
import SwiftUI
import FamilyControls
import ManagedSettings
import DeviceActivity

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var screenTime: ScreenTimeBridge?
  override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if #available(iOS 16.0, *), let controller = window?.rootViewController as? FlutterViewController {
      screenTime = ScreenTimeBridge(controller: controller)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

@available(iOS 16.0, *)
final class ScreenTimeBridge {
  static let group = "group.com.boilerplate.stopdoomscrolling"
  private let channel: FlutterMethodChannel
  private weak var controller: FlutterViewController?
  private let defaults = UserDefaults(suiteName: ScreenTimeBridge.group)!
  private let store = ManagedSettingsStore(named: .init("brainbloom"))
  private let center = DeviceActivityCenter()
  private var selection: FamilyActivitySelection {
    guard let data = defaults.data(forKey: "selection"), let value = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return FamilyActivitySelection() }
    return value
  }
  init(controller: FlutterViewController) {
    self.controller = controller
    channel = FlutterMethodChannel(name: "brainbloom/screen_time", binaryMessenger: controller.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result: result) }
  }
  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "access":
      let authorized = AuthorizationCenter.shared.authorizationStatus == .approved
      result(["platform":"ios", "blocking":authorized, "usage":false, "selectionCount":selection.applicationTokens.count])
    case "permission":
      if call.arguments as? String == "selection" {
        guard let controller else { result(FlutterError(code:"no_view",message:"App view unavailable",details:nil)); return }
        let picker = UIHostingController(rootView: SelectionView(initial:selection) { [weak self] selected in
          guard let self else { return }
          if let data = try? JSONEncoder().encode(selected) { self.defaults.set(data,forKey:"selection") }
          controller.dismiss(animated:true)
          self.applyShield()
          result(nil)
        })
        controller.present(picker,animated:true)
      } else if call.arguments as? String == "blocking" {
        Task { @MainActor in
          do { try await AuthorizationCenter.shared.requestAuthorization(for:.individual); result(nil) }
          catch { result(FlutterError(code:"authorization",message:error.localizedDescription,details:nil)) }
        }
      } else { result(nil) }
    case "apps": result([]) // Apple keeps application identities opaque.
    case "usage": result(["apps":[],"days":[],"passes":0,"breaks":0,"intercepted":0])
    case "configure":
      guard let data = call.arguments as? [String:Any] else { result(FlutterError(code:"invalid",message:"Invalid configuration",details:nil)); return }
      defaults.set(data["focusEnd"],forKey:"focusEnd")
      defaults.set(data["mindfulMode"],forKey:"mindfulMode")
      defaults.set(data["creatureName"],forKey:"creatureName")
      defaults.set(data["health"],forKey:"health")
      defaults.set(data["strict"],forKey:"strict")
      do {
        center.stopMonitoring()
        if let rules = data["schedules"] as? [[String:Any]] {
          for rule in rules where rule["enabled"] as? Bool != false {
            guard let id=rule["id"] as? String, let start=rule["startMinute"] as? Int, let end=rule["endMinute"] as? Int, let days=rule["days"] as? [Int] else { continue }
            for day in days {
              let appleDay = day == 7 ? 1 : day + 1
              let nextDay = appleDay == 7 ? 1 : appleDay + 1
              let schedule = DeviceActivitySchedule(intervalStart:DateComponents(weekday:appleDay,hour:start/60,minute:start%60),
                intervalEnd:DateComponents(weekday:start>end ? nextDay:appleDay,hour:end/60,minute:end%60), repeats:true)
              try center.startMonitoring(.init("routine_\(id)_\(day)"),during:schedule)
            }
          }
        }
        if let endMs=data["focusEnd"] as? NSNumber, endMs.doubleValue > Date().timeIntervalSince1970 * 1000 {
          let end=Date(timeIntervalSince1970:endMs.doubleValue/1000)
          let calendar=Calendar.current
          // DeviceActivity requires sufficiently long intervals; shorter sessions still expire on resume.
          if end.timeIntervalSinceNow >= 900 {
            try center.startMonitoring(.init("focus"),during:DeviceActivitySchedule(
              intervalStart:calendar.dateComponents([.year,.month,.day,.hour,.minute,.second],from:Date()),
              intervalEnd:calendar.dateComponents([.year,.month,.day,.hour,.minute,.second],from:end),repeats:false))
          }
        }
        applyShield(); result(nil)
      } catch { result(FlutterError(code:"monitoring",message:error.localizedDescription,details:nil)) }
    case "completeBreak": defaults.set(defaults.integer(forKey:"breaks")+1,forKey:"breaks"); result(nil)
    case "reset": center.stopMonitoring(); store.clearAllSettings(); defaults.removePersistentDomain(forName:ScreenTimeBridge.group); result(nil)
    case "share":
      let activity=UIActivityViewController(activityItems:[call.arguments as? String ?? ""],applicationActivities:nil)
      if let popover=activity.popoverPresentationController, let view=controller?.view { popover.sourceView=view; popover.sourceRect=CGRect(x:view.bounds.midX,y:view.bounds.midY,width:1,height:1) }
      controller?.present(activity,animated:true); result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }
  private func applyShield() {
    let until=defaults.double(forKey:"focusEnd")/1000
    let active=defaults.bool(forKey:"mindfulMode") || until>Date().timeIntervalSince1970 || defaults.bool(forKey:"scheduleActive")
    store.shield.applications=active ? selection.applicationTokens:nil
    store.shield.applicationCategories=active ? .specific(selection.categoryTokens):nil
    store.shield.webDomains=active ? selection.webDomainTokens:nil
  }
}
@available(iOS 16.0, *)
private struct SelectionView: View {
  @State var selected:FamilyActivitySelection
  let done:(FamilyActivitySelection)->Void
  init(initial:FamilyActivitySelection,done:@escaping (FamilyActivitySelection)->Void){_selected=State(initialValue:initial);self.done=done}
  var body:some View { NavigationView { FamilyActivityPicker(selection:$selected).navigationTitle("Your quiet zone").toolbar { ToolbarItem(placement:.confirmationAction){Button("Done"){done(selected)}} } } }
}
