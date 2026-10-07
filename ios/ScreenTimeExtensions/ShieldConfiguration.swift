import ManagedSettings
import ManagedSettingsUI
import UIKit
final class BloomShieldConfiguration:ShieldConfigurationDataSource {
 private func appearance()->ShieldConfiguration {
  let name=UserDefaults(suiteName:"group.com.boilerplate.stopdoomscrolling")?.string(forKey:"creatureName") ?? "Bloom"
  return ShieldConfiguration(backgroundBlurStyle:.systemUltraThinMaterialDark,
   backgroundColor:UIColor(red:0.09,green:0.08,blue:0.18,alpha:1),
   icon:UIImage(systemName:"leaf.fill"),
   title:.init(text:"A little room to bloom.",color:.white),
   subtitle:.init(text:"\(name) is saving space for your real life. Take a breath and come back to your day.",color:.lightGray),
   primaryButtonLabel:.init(text:"Back to my day",color:.black),
   primaryButtonBackgroundColor:UIColor(red:0.54,green:0.9,blue:0.74,alpha:1))
 }
 override func configuration(shielding application:Application)->ShieldConfiguration {appearance()}
 override func configuration(shielding webDomain:WebDomain)->ShieldConfiguration {appearance()}
 override func configuration(shielding application:Application,in category:ActivityCategory)->ShieldConfiguration {appearance()}
 override func configuration(shielding webDomain:WebDomain,in category:ActivityCategory)->ShieldConfiguration {appearance()}
}
