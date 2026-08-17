// import 'package:flutter/material.dart';
//
// class Appbutton extends StatelessWidget {
//   final VoidCallback onPressed;
//   final String buttonText;
//   final double? height;
//   final double? width;
//   final double? fontSize;
//   final FontWeight? fontWeight;
//
//   const Appbutton({
//     Key? key,
//     required this.onPressed,
//     required this.buttonText,
//     this.height,
//     this.width,
//     this.fontSize,
//     this.fontWeight,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: height ?? 60,
//       width: width ?? 400,
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF086FC4), Color(0xFF73CAEB)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(7),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.3), // Shadow color
//             spreadRadius: 2, // Spread radius
//             blurRadius: 10, // Blur radius
//             offset: const Offset(0, 6), // Offset in x and y directions
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ButtonStyle(
//           backgroundColor: MaterialStateProperty.all(Colors.transparent),
//           shape: MaterialStateProperty.all(
//             RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(7),
//             ),
//           ),
//           elevation: MaterialStateProperty.all(0),
//         ),
//         child: Text(
//           buttonText,
//           style: TextStyle(
//             fontFamily: 'Manrope',
//             fontSize: fontSize ?? 14,
//             color: Colors.white,
//             fontWeight: fontWeight ?? FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:latache/Utils/CustomTextWidget.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class  Appbutton extends StatelessWidget {
  final VoidCallback onPressed;
  final String buttonText;
  final double? height;
  final double? width;
  final double? fontSize;
  final FontWeight? fontWeight;
  final IconData? icon;
  final EdgeInsetsGeometry? padding;
  double borderRadius;
   Appbutton({
    Key? key,
    required this.onPressed,
    required this.buttonText,
    this.height,
    this.width,
    this.fontSize,
    this.fontWeight,
    this.icon,
    this.padding,
    this.borderRadius=15.0,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: height ?? 60,
      // width: width ?? 400,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF086FC4), Color(0xFF73CAEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.3), // Shadow color
        //     spreadRadius: 2, // Spread radius
        //     blurRadius: 10, // Blur radius
        //     offset: const Offset(0, 6), // Offset in x and y directions
        //   ),
        // ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          padding: WidgetStateProperty.all(padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
          elevation: WidgetStateProperty.all(0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: Colors.white,
                size: fontSize ?? 14,
              ),
              const SizedBox(width: 8), // Space between icon and text
            ],
            Text(
              buttonText,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: fontSize ?? 14,
                color: Colors.white,
                fontWeight: fontWeight ?? FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GradientBorderButton extends StatelessWidget {
  final String text;
  final double height;
  final double width;
  final VoidCallback onPressed;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;

  const GradientBorderButton({
    Key? key,
    required this.text,
    required this.height,
    required this.width,
    required this.onPressed,
    this.fontSize = 18.0, // Default font size
    this.fontWeight = FontWeight.w700, this.color= const Color(0xFF043D6C), // Default font weight
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(2), // Border width
        decoration: BoxDecoration(
          color: color!,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:startViewModel.mode == ThemeMode.light
                ? Colors.white
                : Color(0xFF043D6C),
            borderRadius: BorderRadius.circular(15),
          ),
          child: CustomTextWidget(
            text: text,
            fontSize: fontSize,
            color: Color(0xFF043D6C),
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}
