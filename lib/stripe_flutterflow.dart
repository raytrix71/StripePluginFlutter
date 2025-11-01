library stripe_flutterflow;

export 'src/types.dart' show PaymentSheetConfiguration, PaymentSheetResult;

import 'src/stripe_flutterflow_platform_interface.dart';
import 'src/types.dart';

/// High level API exposed to FlutterFlow via Method Channels.
class StripeFlutterflow {
  StripeFlutterflow._internal();

  /// Singleton instance exposed to app code.
  static final StripeFlutterflow instance = StripeFlutterflow._internal();

  StripeFlutterflowPlatform get _platform =>
      StripeFlutterflowPlatform.instance;

  /// Initializes Stripe with the provided publishable key and optional account.
  Future<void> initialize({
    required String publishableKey,
    String? stripeAccountId,
  }) {
    return _platform.initialize(
      publishableKey: publishableKey,
      stripeAccountId: stripeAccountId,
    );
  }

  /// Configures the native PaymentSheet. Call this before [presentPaymentSheet].
  Future<void> initPaymentSheet({
    required String paymentIntentClientSecret,
    String? customerId,
    String? customerEphemeralKeySecret,
    String? merchantDisplayName,
    bool allowsDelayedPaymentMethods = false,
    Map<String, dynamic>? applePay,
    Map<String, dynamic>? googlePay,
    String? returnUrl,
    String? currencyCode,
    Map<String, dynamic>? appearance,
  }) {
    final configuration = PaymentSheetConfiguration(
      paymentIntentClientSecret: paymentIntentClientSecret,
      customerId: customerId,
      customerEphemeralKeySecret: customerEphemeralKeySecret,
      merchantDisplayName: merchantDisplayName,
      allowsDelayedPaymentMethods: allowsDelayedPaymentMethods,
      applePay: applePay,
      googlePay: googlePay,
      returnUrl: returnUrl,
      currencyCode: currencyCode,
      appearance: appearance,
    );
    return _platform.initPaymentSheet(configuration);
  }

  /// Presents the native PaymentSheet UI.
  Future<PaymentSheetResult> presentPaymentSheet() {
    return _platform.presentPaymentSheet();
  }

}
