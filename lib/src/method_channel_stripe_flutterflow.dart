import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'stripe_flutterflow_platform_interface.dart';
import 'types.dart';

/// Method channel implementation that bridges to the native Stripe SDKs.
class MethodChannelStripeFlutterflow extends StripeFlutterflowPlatform {
  @visibleForTesting
  final MethodChannel methodChannel =
      const MethodChannel('stripe_flutterflow/methods');

  @override
  Future<void> initialize({
    required String publishableKey,
    String? stripeAccountId,
  }) async {
    await methodChannel.invokeMethod<void>('initialize', {
      'publishableKey': publishableKey,
      if (stripeAccountId != null) 'stripeAccountId': stripeAccountId,
    });
  }

  @override
  Future<void> initPaymentSheet(
    PaymentSheetConfiguration configuration,
  ) async {
    await methodChannel.invokeMethod<void>(
      'initPaymentSheet',
      configuration.toJson(),
    );
  }

  @override
  Future<PaymentSheetResult> presentPaymentSheet() async {
    final result = await methodChannel.invokeMethod<String>(
      'presentPaymentSheet',
    );
    return _parseResult(result);
  }

  PaymentSheetResult _parseResult(String? result) {
    if (result == null) {
      return PaymentSheetResult.failed;
    }
    return PaymentSheetResult.values.firstWhere(
      (value) => describeEnum(value) == result,
      orElse: () => PaymentSheetResult.failed,
    );
  }
}
