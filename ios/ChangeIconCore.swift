import Foundation
import React

@objc(ChangeIconCore)
class ChangeIconCore: NSObject, RCTBridgeModule {
  static func moduleName() -> String! {
    return "ChangeIcon"
  }

  static func requiresMainQueueSetup() -> Bool {
    return true
  }

  @objc(getIcon:withRejecter:)
  static func getIcon(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    DispatchQueue.main.async {
      let currentIcon = UIApplication.shared.alternateIconName
      resolve(currentIcon ?? "Default")
    }
  }

  @objc(changeIcon:withResolver:withRejecter:)
  static func changeIcon(_ iconName: String?, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    DispatchQueue.main.async {
      if !UIApplication.shared.supportsAlternateIcons {
        reject("Error", "IOS:NOT_SUPPORTED", nil)
        return
      }

      let currentIcon = UIApplication.shared.alternateIconName
      if iconName == currentIcon {
        reject("Error", "IOS:ICON_ALREADY_USED", nil)
        return
      }

      let newIconName: String?
      if iconName == nil || iconName!.isEmpty || iconName == "Default" {
        newIconName = nil
        resolve("Default")
      } else {
        newIconName = iconName
        resolve(newIconName)
      }

      UIApplication.shared.setAlternateIconName(newIconName) { error in
        if let error = error {
          print("Error changing app icon: \(error.localizedDescription)")
        }
      }
    }
  }

  @objc(resetIcon:withRejecter:)
  static func resetIcon(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    changeIcon("Default", resolve: resolve, reject: reject)
  }
}

// TurboModule registration for New Architecture
@objc(ChangeIconCoreSpec)
protocol ChangeIconCoreSpec: JSExport {
  static func getIcon(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock)
  static func changeIcon(_ iconName: String?, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock)
  static func resetIcon(_ resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock)
}

extension ChangeIconCore: ChangeIconCoreSpec {}
