import 'package:flutter/foundation.dart';

/// Result returned by native PaymentSheet presentation.
enum PaymentSheetResult { completed, canceled, failed }

/// Configuration object passed down to the native SDK when preparing
/// the PaymentSheet.
@immutable
class PaymentSheetConfiguration {
  const PaymentSheetConfiguration({
    required this.paymentIntentClientSecret,
    this.customerId,
    this.customerEphemeralKeySecret,
    this.merchantDisplayName,
    this.allowsDelayedPaymentMethods = false,
    this.applePay,
    this.googlePay,
    this.returnUrl,
    this.currencyCode,
    this.appearance,
  });

  final String paymentIntentClientSecret;
  final String? customerId;
  final String? customerEphemeralKeySecret;
  final String? merchantDisplayName;
  final bool allowsDelayedPaymentMethods;
  final Map<String, dynamic>? applePay;
  final Map<String, dynamic>? googlePay;
  final String? returnUrl;
  final String? currencyCode;
  final Map<String, dynamic>? appearance;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'paymentIntentClientSecret': paymentIntentClientSecret,
        if (customerId != null) 'customerId': customerId,
        if (customerEphemeralKeySecret != null)
          'customerEphemeralKeySecret': customerEphemeralKeySecret,
        if (merchantDisplayName != null)
          'merchantDisplayName': merchantDisplayName,
        'allowsDelayedPaymentMethods': allowsDelayedPaymentMethods,
        if (applePay != null) 'applePay': applePay,
        if (googlePay != null) 'googlePay': googlePay,
        if (returnUrl != null) 'returnUrl': returnUrl,
        if (currencyCode != null) 'currencyCode': currencyCode,
        if (appearance != null) 'appearance': appearance,
      };
}
