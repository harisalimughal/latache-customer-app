import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';

class CustomCircleContainer extends StatelessWidget {
  final double width;
  final double height;
  final double imageHeight;
  final double imageWidth;
  final String imagePath;
  final List<Color>? gradientColors;

  const CustomCircleContainer({
    super.key,
    required this.width,
    required this.height,
    required this.imageHeight,
    required this.imageWidth,
    required this.imagePath,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.white70, blurRadius: 0, spreadRadius: 0),
          BoxShadow(color: Colors.white70, blurRadius: 0, spreadRadius: 0),
        ],
        gradient: gradientColors != null
            ? LinearGradient(
          colors: gradientColors!,
        )
            : LinearGradient(
          colors: [AppColor.buttoncolor, AppColor.buttonColor1],
        ),
      ),
      child: Center(
        child:    Image.asset(
          imagePath,
          height: imageHeight,
          width: imageWidth,

        ),
      ),
    );
  }
}