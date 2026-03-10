import Flutter
import UIKit
import AirgapKit



func makeError(_ message:String) -> FlutterError {
    return FlutterError(code: "app.rkz.flutter_airgap.error", message: message, details: nil)
}

public class FlutterAirgapPlugin: NSObject, FlutterPlugin, UIAdaptivePresentationControllerDelegate {
    private var callback: FlutterResult?
    private var data: NSObject? = nil
    private var nav: UINavigationController?
    private let finishLock = DispatchQueue(label: "app.rkz.flutter_airgap.finish_lock")


  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "app.rkz.flutter_airgap", binaryMessenger: registrar.messenger())
    let instance = FlutterAirgapPlugin()
    
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    self.callback = result
    switch call.method {
    case "scan":
        let scanner = QRScannerViewController()
        scanner.onDataReceived = { [weak self] data in
            guard let self = self else {
                return
            }
            self.data = FlutterStandardTypedData(bytes: data)
            self.nav?.dismiss(animated: true) { [weak self] in
                self?.finish()
            }
        }
        scanner.onClose = { [weak self] in
            guard let self = self else {
                return
            }
            self.data = nil
            self.nav?.dismiss(animated: true) { [weak self] in
                self?.finish()
            }
        }
        scanner.setupCloseButton()
        showController(controller: scanner)
        
    case "show":
        guard let dict = call.arguments as? [String:Any] else {
           result(makeError("no dict"))
           return
        }
        guard let dataBase64 = dict["data"] as? String, let utf8 = dataBase64.data(using: .utf8),  let data = Data(base64Encoded: utf8) else {
           result(makeError("Data is invalid. Should be base64 encoding"))
           return
       }
        let title = dict["title"] as? String ?? "QR Player"
        let player = QRPlayerViewController(data: data, title: title)
        player.onClose = { [weak self] in
            guard let self = self else {
                return
            }
            self.nav?.dismiss(animated: true) { [weak self] in
                self?.finish()
            }
        }
        player.setupCloseButton()
        showController(controller: player)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
    public func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        self.finish()
    }

    func finish() {
        finishLock.sync {
            guard let cb = self.callback else { return }
            cb(data)
            data = nil
            callback = nil
        }
    }
    
    func showController(controller: UIViewController) {
        guard
               let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first(where: { $0.isKeyWindow }),
               let root = window.rootViewController
           else {
               return
           }
        nav = UINavigationController(rootViewController: controller)
        nav!.presentationController?.delegate = self
        root.present(nav!, animated: true, completion: nil)
    }
}
