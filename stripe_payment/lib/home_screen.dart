import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_stripe/flutter_stripe.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? paymentIntent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stripe Payment')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              child: const Text('Make Payment'),
              onPressed: () async {
                await makePayment();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> makePayment() async {
    try {
      // ✅ Step 1: Create Payment Intent from your backend
      paymentIntent = await createPaymentIntent('100', 'usd');

      // ✅ Step 2: Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent!['client_secret'],
          style: ThemeMode.dark,
          merchantDisplayName: 'My App',
        ),
      );

      // ✅ Step 3: Present the Payment Sheet
      await displayPaymentSheet();
    } catch (err) {
      print('Error: $err');
    }
  }

  Future<void> displayPaymentSheet() async {
    try {
      await Stripe.instance.presentPaymentSheet();

      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 100.0),
              SizedBox(height: 10.0),
              Text("Payment Successful!"),
            ],
          ),
        ),
      );

      paymentIntent = null;
    } on StripeException catch (e) {
      print('Stripe Exception: $e');
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cancel, color: Colors.red),
              SizedBox(height: 10.0),
              Text("Payment Failed"),
            ],
          ),
        ),
      );
    } catch (e) {
      print('General Exception: $e');
    }
  }

  /// ✅ Calls your FastAPI backend (not Stripe directly)
  Future<Map<String, dynamic>> createPaymentIntent(
    String amount,
    String currency,
  ) async {
    try {
      // ⚙️ Your backend URL — change this if deployed
      final url = Uri.parse(
        'https://junaidkhattak252-str-pay.hf.space/create-payment-intent',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': amount, // backend will multiply by 100
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Failed to create payment intent: ${response.body}');
        throw Exception('Failed to create payment intent');
      }
    } catch (err) {
      print('Error creating payment intent: $err');
      throw Exception(err.toString());
    }
  }
}
