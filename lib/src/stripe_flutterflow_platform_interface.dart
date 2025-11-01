import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'method_channel_stripe_flutterflow.dart';
import 'types.dart';

/// Base platform interface for the Stripe FlutterFlow plugin.
abstract class StripeFlutterflowPlatform extends PlatformInterface {
  StripeFlutterflowPlatform() : super(token: _token);

  static final Object _token = Object();

  static StripeFlutterflowPlatform _instance = MethodChannelStripeFlutterflow();

  /// Returns the active platform instance.
  static StripeFlutterflowPlatform get instance => _instance;

  /// Sets the active [StripeFlutterflowPlatform] instance.
  static set instance(StripeFlutterflowPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Initializes Stripe SDK with the provided publishable key.
  Future<void> initialize({
    required String publishableKey,
    String? stripeAccountId,
  }) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  /// Configures the native PaymentSheet.
  Future<void> initPaymentSheet(PaymentSheetConfiguration configuration) {
    throw UnimplementedError('initPaymentSheet() has not been implemented.');
  }

  /// Presents the previously configured PaymentSheet.
  Future<PaymentSheetResult> presentPaymentSheet() {
    throw UnimplementedError('presentPaymentSheet() has not been implemented.');
  }
}
