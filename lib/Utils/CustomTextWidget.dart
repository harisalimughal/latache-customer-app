import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomTextWidget extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;
  final Color color;
  final TextAlign textAlign;
  final double? height;
  final int? maxLines;


  const CustomTextWidget({
    super.key,
    required this.text,
    this.fontSize = 32.0,
    this.fontWeight = FontWeight.w700,
    this.letterSpacing = -0.05,
    this.color = const Color(0xFF032F52),
    this.textAlign = TextAlign.center, this.height, this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);

    return Text(
      maxLines: maxLines,
      text,

      textAlign: textAlign,
      style: TextStyle(
        height: height,

        fontFamily: 'Manrope',
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        color: startViewModel.mode == ThemeMode.light
            ?   color
            : Colors.white,
      ),
    );
  }
}
