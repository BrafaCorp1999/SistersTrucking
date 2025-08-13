import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class RoundButton2 extends StatelessWidget {
  const RoundButton2({
    super.key,
    required this.onPressed,
    required this.label,
    this.color = const Color.fromARGB(255, 124, 124, 124),
    this.height = 50,
    required CircularProgressIndicator,
  });

  final VoidCallback? onPressed;
  final String label;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: onPressed == null ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Color.fromARGB(204, 255, 255, 253),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.blackColor,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}
