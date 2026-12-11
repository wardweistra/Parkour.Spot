import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // GMSApiKey comes from GOOGLE_MAPS_IOS_API_KEY in Flutter/Secrets.xcconfig.
    // google_maps_flutter needs the key before the first map is created.
    let mapsKey = (Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String) ?? ""
    if mapsKey.isEmpty {
      NSLog("GOOGLE_MAPS_IOS_API_KEY is not set (ios/Flutter/Secrets.xcconfig): maps will stay blank.")
    }
    GMSServices.provideAPIKey(mapsKey.isEmpty ? "missing-key" : mapsKey)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
