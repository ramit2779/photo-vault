import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeVaultFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Vault files live in the app's Documents directory. Setting
  // NSURLIsExcludedFromBackupKey prevents them from being uploaded to iCloud
  // Backup or iTunes, so encrypted vault data never leaves the device.
  private func excludeVaultFromBackup() {
    guard var docsUrl = FileManager.default.urls(
      for: .documentDirectory, in: .userDomainMask
    ).first else { return }
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? docsUrl.setResourceValues(values)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
