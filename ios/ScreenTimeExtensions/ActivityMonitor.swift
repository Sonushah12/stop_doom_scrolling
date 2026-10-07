import DeviceActivity
import FamilyControls
import ManagedSettings
import Foundation

final class ActivityMonitor:DeviceActivityMonitor {
 private let defaults=UserDefaults(suiteName:"group.com.boilerplate.stopdoomscrolling")!
 private let store=ManagedSettingsStore(named:.init("brainbloom"))
 override func intervalDidStart(for activity:DeviceActivityName) {
  super.intervalDidStart(for:activity)
  var active=Set(defaults.stringArray(forKey:"activeRoutines") ?? [])
  if activity.rawValue.hasPrefix("routine_"){active.insert(activity.rawValue);defaults.set(Array(active),forKey:"activeRoutines")}
  update(active:active)
 }
 override func intervalDidEnd(for activity:DeviceActivityName) {
  super.intervalDidEnd(for:activity)
  var active=Set(defaults.stringArray(forKey:"activeRoutines") ?? [])
  active.remove(activity.rawValue);defaults.set(Array(active),forKey:"activeRoutines")
  if activity.rawValue=="focus"{defaults.set(0,forKey:"focusEnd")}
  update(active:active)
 }
 private func update(active:Set<String>){
  defaults.set(!active.isEmpty,forKey:"scheduleActive")
  let shouldShield=defaults.bool(forKey:"mindfulMode") || !active.isEmpty || defaults.double(forKey:"focusEnd")/1000>Date().timeIntervalSince1970
  guard let data=defaults.data(forKey:"selection"),let selection=try? JSONDecoder().decode(FamilyActivitySelection.self,from:data)else{return}
  store.shield.applications=shouldShield ? selection.applicationTokens:nil
  store.shield.applicationCategories=shouldShield ? .specific(selection.categoryTokens):nil
  store.shield.webDomains=shouldShield ? selection.webDomainTokens:nil
 }
}
