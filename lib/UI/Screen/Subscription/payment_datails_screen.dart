import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PaymentDatailsFieldScreen extends StatefulWidget {
  final Map<String, dynamic> paymentData;

  const PaymentDatailsFieldScreen({
    super.key,
    required this.paymentData,
  });

  @override
  State<PaymentDatailsFieldScreen> createState() =>
      _PaymentDatailsFieldScreenState();
}

class _PaymentDatailsFieldScreenState extends State<PaymentDatailsFieldScreen> {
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
          child: Padding(
            padding: EdgeInsets.all(height / 72),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: detailsBox(height, width),
                ),
                SizedBox(
                  width: width / 1.4,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MainButtonNavbarScreen(),
                        ),
                            (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.black,
                      shadowColor: Colors.transparent,
                      side: BorderSide(color: Colors.black, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                          ),
                          SizedBox(width: 4),
                          Text('Back to Homepage'),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget detailsBox(double height, double width) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: height / 2.2,
          width: width / 1.3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AppColors.gradiantColors,
            ),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: height / 28),
                  Text(
                    'Payment Receipt',
                    style: GoogleFonts.roboto(
                      color: Colors.white,
                      fontSize: height / 50,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '\$${widget.paymentData['amount'] ?? 0}.00',
                    style: GoogleFonts.roboto(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: height / 80),

                  // Payment Details using actual data
                  customRow(
                    'Date',
                    DateFormat('dd MMM yyyy').format(
                      widget.paymentData['paymentDate'] ?? DateTime.now(),
                    ),
                  ),
                  SizedBox(height: height / 80),

                  customRow(
                    'Plan Type',
                    widget.paymentData['subscriptionType'] ?? 'Monthly Plan',
                  ),
                  SizedBox(height: height / 80),

                  customRow(
                    'Reference Number',
                    widget.paymentData['referenceNumber'] ?? 'N/A',
                  ),
                  SizedBox(height: height / 80),

                  customRow(
                    'Account',
                    widget.paymentData['accountName'] ?? 'User',
                  ),
                  SizedBox(height: height / 80),

                  customRow(
                    'Transaction ID',
                    widget.paymentData['transactionId']?.toString().substring(0, 12) ?? 'N/A',
                  ),
                  SizedBox(height: height / 80),

                  customRow(
                    'Status',
                    widget.paymentData['status'] ?? 'Success',
                  ),
                  SizedBox(height: height / 28),

                  // Payment Summary
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        customRow(
                          'Subtotal',
                          '\$${widget.paymentData['amount'] ?? 0}.00',
                        ),
                        SizedBox(height: 4),
                        customRow(
                          'Total Payment',
                          '\$${widget.paymentData['amount'] ?? 0}.00',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: width / 3.6,
          right: width / 3.6,
          top: -(height / 18),
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppColors.gradiantColors,
              ),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Center(
              child: Icon(
                Icons.done,
                size: height / 18,
                color: Colors.white,
              ),
            ),
          ),
        )
      ],
    );
  }

  Row customRow(String name, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          name,
          style: GoogleFonts.roboto(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.roboto(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}