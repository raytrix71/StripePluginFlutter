import 'package:flutter/material.dart';
import 'package:stripe_flutterflow/stripe_flutterflow.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StripeExampleApp());
}

class StripeExampleApp extends StatefulWidget {
  const StripeExampleApp({super.key});

  @override
  State<StripeExampleApp> createState() => _StripeExampleAppState();
}

class _StripeExampleAppState extends State<StripeExampleApp> {
  String _status = 'Idle';

  Future<void> _initializeStripe() async {
    try {
      await StripeFlutterflow.instance.initialize(
        publishableKey: 'pk_test_REPLACE_ME',
      );
      setState(() => _status = 'Stripe initialized.');
    } catch (error) {
      setState(() => _status = 'Initialization failed: $error');
    }
  }

  Future<void> _launchPaymentSheet() async {
    try {
      await StripeFlutterflow.instance.initPaymentSheet(
        paymentIntentClientSecret: 'pi_client_secret_REPLACE_ME',
        merchantDisplayName: 'FlutterFlow Store',
      );
      final result = await StripeFlutterflow.instance.presentPaymentSheet();
      setState(() => _status = 'Payment result: $result');
    } catch (error) {
      setState(() => _status = 'Payment failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Stripe FlutterFlow Example')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: _initializeStripe,
                child: const Text('Initialize Stripe'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _launchPaymentSheet,
                child: const Text('Present PaymentSheet'),
              ),
              const SizedBox(height: 24),
              Text(_status),
            ],
          ),
        ),
      ),
    );
  }
}
