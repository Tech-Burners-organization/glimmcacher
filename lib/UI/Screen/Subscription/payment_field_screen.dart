import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/controller/subscription_controller.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/payment_datails_screen.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentFieldScreen extends StatefulWidget {
  const PaymentFieldScreen({super.key});

  @override
  State<PaymentFieldScreen> createState() => _PaymentFieldScreenState();
}

class _PaymentFieldScreenState extends State<PaymentFieldScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  late SubscriptionController subscriptionController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    subscriptionController = Get.find<SubscriptionController>();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.subscriotionAppBarColor,
          title: Text(
            'Payment',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.subscriotionGradiantrColor,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(height / 72),
              child: paymentBuildForm(context),
            ),
          ),
        ),
      ),
    );
  }

  Column paymentBuildForm(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Name Field
              GradientText(
                'Account Name',
                style: GoogleFonts.urbanist(
                    fontSize: height / 44, fontWeight: FontWeight.w400),
                gradientDirection: GradientDirection.ttb,
                colors: AppColors.gradiantColors,
                gradientType: GradientType.linear,
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Alex Carter',
                  hintStyle: GoogleFonts.nunito(color: Colors.grey.shade600),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                  contentPadding: EdgeInsets.all(16),
                ),
                style: TextStyle(color: Colors.black, fontSize: 16),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter account name';
                  }
                  return null;
                },
              ),
              SizedBox(height: height / 36),

              // Card Details Section
              GradientText(
                'Card Details',
                style: GoogleFonts.urbanist(
                    fontSize: height / 44, fontWeight: FontWeight.w400),
                gradientDirection: GradientDirection.ttb,
                colors: AppColors.gradiantColors,
                gradientType: GradientType.linear,
              ),
              SizedBox(height: 8),

              // Card Number Field
              TextFormField(
                controller: _cardNumberController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: '1234 5678 9012 3456',
                  hintStyle: GoogleFonts.nunito(color: Colors.grey.shade600),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.blue),
                  ),
                  contentPadding: EdgeInsets.all(16),
                  prefixIcon: Icon(Icons.credit_card, color: Colors.grey.shade600),
                ),
                style: TextStyle(color: Colors.black, fontSize: 16),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(19),
                  CardNumberFormatter(),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter card number';
                  }
                  if (value.replaceAll(' ', '').length < 13) {
                    return 'Please enter valid card number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Expiry and CVV Row
              Row(
                children: [
                  // Expiry Date
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'MM/YY',
                        hintStyle: GoogleFonts.nunito(color: Colors.grey.shade600),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        contentPadding: EdgeInsets.all(16),
                        prefixIcon: Icon(Icons.calendar_today, color: Colors.grey.shade600),
                      ),
                      style: TextStyle(color: Colors.black, fontSize: 16),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                        CardExpiryFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter expiry date';
                        }
                        if (value.length < 5) {
                          return 'Enter valid expiry';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  // CVV
                  Expanded(
                    child: TextFormField(
                      controller: _cvvController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'CVV',
                        hintStyle: GoogleFonts.nunito(color: Colors.grey.shade600),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        contentPadding: EdgeInsets.all(16),
                        prefixIcon: Icon(Icons.lock, color: Colors.grey.shade600),
                      ),
                      style: TextStyle(color: Colors.black, fontSize: 16),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter CVV';
                        }
                        if (value.length < 3) {
                          return 'Enter valid CVV';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: height / 30),

              // Payment Summary
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Summary',
                      style: GoogleFonts.urbanist(
                        fontSize: height / 50,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          subscriptionController.isMonthly.value ? 'Monthly Plan' : 'Yearly Plan',
                          style: GoogleFonts.urbanist(color: Colors.white70),
                        ),
                        Text(
                          '\$${subscriptionController.selectedAmount}.00',
                          style: GoogleFonts.urbanist(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: height / 20),
            ],
          ),
        ),

        // Subscribe Button
        Obx(() => GradientElevatedButton(
          onPressed: (_isProcessing || subscriptionController.isLoading.value)
              ? null
              : _handlePayment,
          text: _isProcessing
              ? 'Processing Payment...'
              : 'Pay \$${subscriptionController.selectedAmount}.00',
          isRowButton: false,
        )),
      ],
    );
  }

  // Generate reference number
  String _generateReferenceNumber() {
    return 'A${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
  }

  // MAIN PAYMENT METHOD - Uses PaymentSheet (Recommended)
  Future<void> _handlePayment() async {
    print('🔥 Payment button clicked!');

    if (!_formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Get client secret from controller
      await subscriptionController.createPaymentIntent();
      String clientSecret = subscriptionController.getClientSecret();
      print('🔑 Client Secret: ${clientSecret.isEmpty ? "EMPTY" : "Available"}');

      if (clientSecret.isEmpty) {
        print('❌ Client secret is empty');
        Get.snackbar(
          'Error',
          'Payment session expired. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      print('💳 Initializing PaymentSheet...');

      // Initialize PaymentSheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Glimm Catcher',
          style: ThemeMode.system,
          billingDetails: BillingDetails(
            name: _nameController.text.trim(),
          ),
        ),
      );

      print('📱 Presenting PaymentSheet...');

      // Present PaymentSheet
      await Stripe.instance.presentPaymentSheet();

      print('🎉 Payment successful!');

      // Payment completed successfully
      final transactionId = 'payment_completed_${DateTime.now().millisecondsSinceEpoch}';
      await subscriptionController.savePaymentDetails(transactionId);
      subscriptionController.clearClientSecret();

      // Create payment data to pass to next screen
      final paymentData = {
        'amount': subscriptionController.selectedAmount,
        'accountName': _nameController.text.trim(),
        'referenceNumber': _generateReferenceNumber(),
        'subscriptionType': subscriptionController.isMonthly.value ? 'Monthly Plan' : 'Yearly Plan',
        'paymentDate': DateTime.now(),
        'transactionId': transactionId,
        'status': 'Success',
      };

      // Show success message
      Get.snackbar(
        'Success',
        'Payment completed successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Navigate to success screen with payment data
      Get.off(() => PaymentDatailsFieldScreen(paymentData: paymentData));

    } on StripeException catch (e) {
      print('❌ Stripe Exception: ${e.error.code}');
      print('❌ Stripe Message: ${e.error.localizedMessage}');

      // Don't show error for user cancellation
      if (e.error.code != FailureCode.Canceled) {
        String errorMessage = 'Payment failed. Please try again.';

        // Handle specific error codes
        switch (e.error.code) {
          case FailureCode.Failed:
            errorMessage = e.error.localizedMessage ?? 'Payment failed. Please try again.';
            break;
          case FailureCode.Timeout:
            errorMessage = 'Payment timed out. Please try again.';
            break;
          default:
            errorMessage = e.error.localizedMessage ?? 'Payment failed. Please try again.';
        }

        Get.snackbar(
          'Payment Failed',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        print('🔄 Payment cancelled by user');
      }
    } catch (e) {
      print('❌ General Error: $e');
      Get.snackbar(
        'Error',
        'Payment failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // ALTERNATIVE: Backend Payment Method (Fixed Version)
  Future<void> _handlePaymentWithBackend() async {
    print('🔥 Payment button clicked!');

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Parse expiry date
      final expiryParts = _expiryController.text.split('/');
      final month = int.parse(expiryParts[0]);
      final year = int.parse('20${expiryParts[1]}');

      // Get client secret
      String clientSecret = subscriptionController.getClientSecret();

      if (clientSecret.isEmpty) {
        throw Exception('Client secret is empty');
      }

      // Create PaymentMethodParams with card details
      final paymentMethodParams = PaymentMethodParams.card(
        paymentMethodData: PaymentMethodData(
          billingDetails: BillingDetails(
            name: _nameController.text.trim(),
          ),
        ),
      );

      // Confirm payment with the payment method
      final paymentIntent = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: paymentMethodParams,
      );

      if (paymentIntent.status == PaymentIntentsStatus.Succeeded) {
        print('🎉 Payment successful!');
        await subscriptionController.savePaymentDetails(paymentIntent.id);
        subscriptionController.clearClientSecret();

        // Create payment data to pass to next screen
        final paymentData = {
          'amount': subscriptionController.selectedAmount,
          'accountName': _nameController.text.trim(),
          'referenceNumber': _generateReferenceNumber(),
          'subscriptionType': subscriptionController.isMonthly.value ? 'Monthly Plan' : 'Yearly Plan',
          'paymentDate': DateTime.now(),
          'transactionId': paymentIntent.id,
          'status': 'Success',
        };

        Get.snackbar(
          'Success',
          'Payment completed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.off(() => PaymentDatailsFieldScreen(paymentData: paymentData));
      } else {
        throw Exception('Payment failed with status: ${paymentIntent.status}');
      }

    } on StripeException catch (e) {
      print('❌ Stripe Exception: ${e.error.code}');
      print('❌ Stripe Message: ${e.error.localizedMessage}');

      if (e.error.code != FailureCode.Canceled) {
        Get.snackbar(
          'Payment Failed',
          e.error.localizedMessage ?? 'Payment failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      Get.snackbar(
        'Error',
        'Payment failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }
}

// Card Number Formatter
class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// Card Expiry Formatter
class CardExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 2 == 0 && nonZeroIndex != text.length) {
        buffer.write('/');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}