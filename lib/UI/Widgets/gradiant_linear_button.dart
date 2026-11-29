import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';

class GradientElevatedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final bool isRowButton;
  final bool enabled;

  const GradientElevatedButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.isRowButton,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.gradiantColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(width * 0.05),
      ),
      child: isRowButton
          ? elevatedwithRow(height, width)
          : elevatedButton(height, width),
    );
  }

  ElevatedButton elevatedwithRow(double height, double width) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        fixedSize: Size.fromWidth(width),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.06,
          vertical: height * 0.015,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(width * 0.02),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: height * 0.02,
            ),
          ),
          Icon(
            Icons.arrow_forward_sharp,
            color: Colors.white,
            size: height * 0.025,
          )
        ],
      ),
    );
  }

  ElevatedButton elevatedButton(double height, double width) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        fixedSize: Size.fromWidth(width),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.06,
          vertical: height * 0.015,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(width * 0.02),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: height * 0.02,
        ),
      ),
    );
  }
}