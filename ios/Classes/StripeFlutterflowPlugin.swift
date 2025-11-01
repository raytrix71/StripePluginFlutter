import Flutter
import UIKit
import PassKit
import StripePaymentSheet

public class StripeFlutterflowPlugin: NSObject, FlutterPlugin {

  private var paymentSheet: PaymentSheet?
  private var pendingResult: FlutterResult?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "stripe_flutterflow/methods",
      binaryMessenger: registrar.messenger()
    )
    let instance = StripeFlutterflowPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      initialize(call.arguments, result: result)
    case "initPaymentSheet":
      initPaymentSheet(call.arguments, result: result)
    case "presentPaymentSheet":
      presentPaymentSheet(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func initialize(_ arguments: Any?, result: @escaping FlutterResult) {
    guard
      let params = arguments as? [String: Any],
      let publishableKey = params["publishableKey"] as? String,
      !publishableKey.isEmpty
    else {
      result(
        FlutterError(
          code: "missing_publishable_key",
          message: "Stripe publishableKey is required.",
          details: nil
        )
      )
      return
    }

    STPAPIClient.shared.publishableKey = publishableKey
    if let stripeAccountId = params["stripeAccountId"] as? String,
       !stripeAccountId.isEmpty {
      STPAPIClient.shared.stripeAccount = stripeAccountId
    }
    result(nil)
  }

  private func initPaymentSheet(_ arguments: Any?, result: @escaping FlutterResult) {
    guard let params = arguments as? [String: Any] else {
      result(
        FlutterError(
          code: "invalid_arguments",
          message: "Configuration map is required.",
          details: nil
        )
      )
      return
    }

    guard let clientSecret = params["paymentIntentClientSecret"] as? String,
          !clientSecret.isEmpty else {
      result(
        FlutterError(
          code: "missing_client_secret",
          message: "paymentIntentClientSecret is required.",
          details: nil
        )
      )
      return
    }

    var configuration = PaymentSheet.Configuration()
    configuration.merchantDisplayName = params["merchantDisplayName"] as? String
      ?? "FlutterFlow Store"
    configuration.allowsDelayedPaymentMethods =
      params["allowsDelayedPaymentMethods"] as? Bool ?? false
    configuration.returnURL = params["returnUrl"] as? String

    if let customerId = params["customerId"] as? String,
       let ephemeralKey = params["customerEphemeralKeySecret"] as? String,
       !customerId.isEmpty,
       !ephemeralKey.isEmpty {
      configuration.customer = .init(id: customerId, ephemeralKeySecret: ephemeralKey)
    }

    if let applePayMap = params["applePay"] as? [String: Any] {
      configuration.applePay = parseApplePayConfiguration(applePayMap)
    }

    if let appearance = params["appearance"] as? [String: Any],
       let primaryColorHex = appearance["primaryButtonColor"] as? String,
       let uiColor = UIColor(hex: primaryColorHex) {
      configuration.primaryButtonColor = uiColor
    }

    paymentSheet = PaymentSheet(
      paymentIntentClientSecret: clientSecret,
      configuration: configuration
    )

    result(nil)
  }

  private func presentPaymentSheet(result: @escaping FlutterResult) {
    guard let paymentSheet = paymentSheet else {
      result(
        FlutterError(
          code: "payment_sheet_not_initialized",
          message: "initPaymentSheet must be called before presenting.",
          details: nil
        )
      )
      return
    }

    guard pendingResult == nil else {
      result(
        FlutterError(
          code: "payment_in_progress",
          message: "Another PaymentSheet presentation is still running.",
          details: nil
        )
      )
      return
    }

    guard let rootViewController = topViewController() else {
      result(
        FlutterError(
          code: "no_view_controller",
          message: "Unable to determine the top-most view controller.",
          details: nil
        )
      )
      return
    }

    pendingResult = result
    paymentSheet.present(from: rootViewController) { [weak self] paymentResult in
      self?.handlePaymentSheetResult(paymentResult)
    }
  }

  private func handlePaymentSheetResult(_ paymentResult: PaymentSheetResult) {
    guard let callback = pendingResult else { return }
    pendingResult = nil

    switch paymentResult {
    case .completed:
      callback("completed")
    case .canceled:
      callback("canceled")
    case .failed(let error):
      callback(
        FlutterError(
          code: "payment_sheet_failed",
          message: error.localizedDescription,
          details: nil
        )
      )
    @unknown default:
      callback(
        FlutterError(
          code: "payment_sheet_unknown",
          message: "An unknown Stripe PaymentSheet result was received.",
          details: nil
        )
      )
    }
  }

  private func parseApplePayConfiguration(
    _ map: [String: Any]
  ) -> PaymentSheet.ApplePayConfiguration? {
    guard let merchantId = map["merchantId"] as? String,
          !merchantId.isEmpty else {
      return nil
    }

    let merchantCountryCode = map["merchantCountryCode"] as? String ?? "US"
    let additionalSummaryItems = map["summaryItems"] as? [[String: Any]]
    let summaryItems = additionalSummaryItems?.compactMap { item -> PKPaymentSummaryItem? in
      guard let label = item["label"] as? String,
            let amount = item["amount"] as? NSNumber else {
        return nil
      }
      return PKPaymentSummaryItem(label: label, amount: NSDecimalNumber(value: amount.doubleValue))
    }

    var configuration = PaymentSheet.ApplePayConfiguration(
      merchantId: merchantId,
      merchantCountryCode: merchantCountryCode
    )
    configuration.additionalPaymentSummaryItems = summaryItems ?? []
    return configuration
  }

  private func topViewController(
    root: UIViewController? = {
      if #available(iOS 13.0, *) {
        return UIApplication.shared.connectedScenes
          .compactMap { scene in
            (scene as? UIWindowScene)?.keyWindow
          }
          .first?.rootViewController
      } else {
        return UIApplication.shared.keyWindow?.rootViewController
      }
    }()
  ) -> UIViewController? {
    if let navigationController = root as? UINavigationController {
      return topViewController(root: navigationController.visibleViewController)
    }
    if let tabController = root as? UITabBarController {
      return topViewController(root: tabController.selectedViewController)
    }
    if let presented = root?.presentedViewController {
      return topViewController(root: presented)
    }
    return root
  }
}

private extension UIColor {
  convenience init?(hex: String) {
    var formatted = hex.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
    formatted = formatted.replacingOccurrences(of: "#", with: "")

    guard formatted.count == 6 || formatted.count == 8 else {
      return nil
    }

    var rgbValue: UInt64 = 0
    Scanner(string: formatted).scanHexInt64(&rgbValue)

    let alpha: CGFloat
    let red: CGFloat
    let green: CGFloat
    let blue: CGFloat

    if formatted.count == 6 {
      alpha = 1.0
      red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
      green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
      blue = CGFloat(rgbValue & 0x0000FF) / 255.0
    } else {
      alpha = CGFloat((rgbValue & 0xFF000000) >> 24) / 255.0
      red = CGFloat((rgbValue & 0x00FF0000) >> 16) / 255.0
      green = CGFloat((rgbValue & 0x0000FF00) >> 8) / 255.0
      blue = CGFloat(rgbValue & 0x000000FF) / 255.0
    }

    self.init(red: red, green: green, blue: blue, alpha: alpha)
  }
}
