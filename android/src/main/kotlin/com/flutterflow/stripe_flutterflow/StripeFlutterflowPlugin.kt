package com.flutterflow.stripe_flutterflow

import android.app.Activity
import android.content.Context
import android.graphics.Color
import androidx.activity.ComponentActivity
import com.stripe.android.PaymentConfiguration
import com.stripe.android.paymentsheet.PaymentSheet
import com.stripe.android.paymentsheet.PaymentSheetResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry.Registrar

/** StripeFlutterflowPlugin */
class StripeFlutterflowPlugin : FlutterPlugin, MethodChannel.MethodCallHandler,
    ActivityAware {

    private lateinit var channel: MethodChannel
    private lateinit var applicationContext: Context

    private var componentActivity: ComponentActivity? = null
    private var paymentSheet: PaymentSheet? = null
    private var pendingResult: MethodChannel.Result? = null
    private var paymentIntentClientSecret: String? = null
    private var paymentSheetConfiguration: PaymentSheet.Configuration? = null

    companion object {
        @JvmStatic
        fun registerWith(registrar: Registrar) {
            val plugin = StripeFlutterflowPlugin()
            plugin.onAttachedToEngine(registrar.context(), registrar.messenger())
            plugin.setActivity(registrar.activity())
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        onAttachedToEngine(binding.applicationContext, binding.binaryMessenger)
    }

    private fun onAttachedToEngine(context: Context, messenger: io.flutter.plugin.common.BinaryMessenger) {
        applicationContext = context
        channel = MethodChannel(messenger, "stripe_flutterflow/methods")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> handleInitialize(call, result)
            "initPaymentSheet" -> handleInitPaymentSheet(call, result)
            "presentPaymentSheet" -> handlePresentPaymentSheet(result)
            else -> result.notImplemented()
        }
    }

    private fun handleInitialize(call: MethodCall, result: MethodChannel.Result) {
        val publishableKey = call.argument<String>("publishableKey")
        if (publishableKey.isNullOrBlank()) {
            result.error(
                "missing_publishable_key",
                "Stripe publishableKey is required.",
                null
            )
            return
        }
        val stripeAccountId = call.argument<String>("stripeAccountId")
        PaymentConfiguration.init(applicationContext, publishableKey)
        if (!stripeAccountId.isNullOrEmpty()) {
            PaymentConfiguration.stripeAccountId = stripeAccountId
        }
        result.success(null)
    }

    private fun handleInitPaymentSheet(call: MethodCall, result: MethodChannel.Result) {
        val arguments = call.arguments<Map<String, Any?>>() ?: run {
            result.error("invalid_arguments", "Configuration map is required.", null)
            return
        }

        val clientSecret =
            arguments["paymentIntentClientSecret"] as? String ?: run {
                result.error(
                    "missing_client_secret",
                    "paymentIntentClientSecret is required.",
                    null
                )
                return
            }
        val merchantDisplayName =
            arguments["merchantDisplayName"] as? String ?: "FlutterFlow Store"
        val allowsDelayed = arguments["allowsDelayedPaymentMethods"] as? Boolean ?: false
        val customerId = arguments["customerId"] as? String
        val customerEphemeralKeySecret =
            arguments["customerEphemeralKeySecret"] as? String
        val returnUrl = arguments["returnUrl"] as? String
        val appearanceMap = arguments["appearance"] as? Map<*, *>
        val googlePayMap = arguments["googlePay"] as? Map<*, *>

        val customerConfiguration =
            if (!customerId.isNullOrBlank() && !customerEphemeralKeySecret.isNullOrBlank()) {
                PaymentSheet.CustomerConfiguration(
                    customerId,
                    customerEphemeralKeySecret
                )
            } else {
                null
            }

        val primaryButtonColor = appearanceMap
            ?.get("primaryButtonColor")
            ?.let { it as? String }
            ?.let { parseColorOrNull(it) }

        val googlePayConfig = parseGooglePayConfiguration(googlePayMap)

        paymentSheetConfiguration = PaymentSheet.Configuration(
            merchantDisplayName = merchantDisplayName,
            customer = customerConfiguration,
            googlePay = googlePayConfig,
            allowsDelayedPaymentMethods = allowsDelayed,
            primaryButtonColor = primaryButtonColor,
            returnUrl = returnUrl
        )

        paymentIntentClientSecret = clientSecret
        result.success(null)
    }

    private fun handlePresentPaymentSheet(result: MethodChannel.Result) {
        val clientSecret = paymentIntentClientSecret
        val configuration = paymentSheetConfiguration
        val activity = componentActivity

        if (clientSecret.isNullOrBlank() || configuration == null) {
            result.error(
                "payment_sheet_not_initialized",
                "initPaymentSheet must be called before presenting the sheet.",
                null
            )
            return
        }

        if (activity == null) {
            result.error(
                "activity_unavailable",
                "Stripe PaymentSheet requires a foreground activity.",
                null
            )
            return
        }

        if (pendingResult != null) {
            result.error(
                "payment_in_progress",
                "Another PaymentSheet presentation is still running.",
                null
            )
            return
        }

        if (paymentSheet == null) {
            paymentSheet = PaymentSheet(activity, ::onPaymentSheetResult)
        }

        pendingResult = result
        paymentSheet?.presentWithPaymentIntent(clientSecret, configuration)
    }

    private fun onPaymentSheetResult(result: PaymentSheetResult) {
        val methodChannelResult = pendingResult ?: return
        pendingResult = null

        when (result) {
            is PaymentSheetResult.Completed -> methodChannelResult.success("completed")
            is PaymentSheetResult.Canceled -> methodChannelResult.success("canceled")
            is PaymentSheetResult.Failed -> methodChannelResult.error(
                "payment_sheet_failed",
                result.error.localizedMessage,
                mapOf("message" to result.error.localizedMessage)
            )
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        setActivity(binding.activity)
    }

    override fun onDetachedFromActivity() {
        setActivity(null)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        setActivity(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        setActivity(null)
    }

    private fun setActivity(activity: Activity?) {
        componentActivity = activity as? ComponentActivity
        if (activity != null && componentActivity == null) {
            // Require ComponentActivity to support PaymentSheet.
            throw IllegalStateException(
                "Host activity must extend ComponentActivity to use Stripe PaymentSheet."
            )
        }
        if (componentActivity == null) {
            paymentSheet = null
        }
    }

    private fun parseColorOrNull(colorString: String): Int? = try {
        Color.parseColor(colorString)
    } catch (ex: IllegalArgumentException) {
        null
    }

    private fun parseGooglePayConfiguration(
        map: Map<*, *>?
    ): PaymentSheet.GooglePayConfiguration? {
        if (map == null) return null
        val countryCode = map["merchantCountryCode"] as? String ?: return null
        val environmentValue =
            (map["environment"] as? String)?.lowercase() ?: "test"
        val environment =
            if (environmentValue == "production") {
                PaymentSheet.GooglePayConfiguration.Environment.Production
            } else {
                PaymentSheet.GooglePayConfiguration.Environment.Test
            }

        val billingAddressConfig = parseBillingAddressConfiguration(
            map["billingAddressConfig"] as? Map<*, *>
        )

        return PaymentSheet.GooglePayConfiguration(
            environment = environment,
            countryCode = countryCode,
            billingAddressConfig = billingAddressConfig,
            isEmailRequired = map["isEmailRequired"] as? Boolean ?: false
        )
    }

    private fun parseBillingAddressConfiguration(
        map: Map<*, *>?
    ): PaymentSheet.GooglePayConfiguration.BillingAddressConfig? {
        if (map == null) return null
        val isRequired = map["isRequired"] as? Boolean ?: false
        val formatValue = (map["format"] as? String)?.lowercase() ?: "min"
        val format =
            if (formatValue == "full") {
                PaymentSheet.GooglePayConfiguration.BillingAddressConfig.Format.Full
            } else {
                PaymentSheet.GooglePayConfiguration.BillingAddressConfig.Format.Min
            }
        val isPhoneRequired = map["isPhoneNumberRequired"] as? Boolean ?: false
        return PaymentSheet.GooglePayConfiguration.BillingAddressConfig(
            isRequired,
            format,
            isPhoneRequired
        )
    }
}
