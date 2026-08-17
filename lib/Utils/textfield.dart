import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget buildTextField({
  required BoxConstraints constraints,
  required String hintText,
  // required String assetName,
  required TextEditingController controller,
  required String? Function(String?)? validator,
  bool obscureText = false,
  double borderRadius = 15.0,
}) {
  return TextFormField(

    controller: controller,
    obscureText: obscureText,
    style: const TextStyle(
      color: Color(0xFF45526F),
    ),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: Colors.grey.shade100,
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide:  BorderSide(
          color: Colors.grey.shade100,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(
          color: Color(0xFFFF0000), // Red color for error border
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(
          color: Color(0xFFFF0000), // Red color for focused error border
          width: 2,
        ),
      ),
      hintText: hintText,

      hintStyle: TextStyle(

        fontFamily: 'Manrope',
        fontSize: constraints.maxWidth * 0.035,
        fontWeight: FontWeight.w400,


      ),
      fillColor: Colors.grey.shade100,
        filled: true
      // prefixIcon: Padding(
      //   padding: EdgeInsets.all(constraints.maxWidth * 0.04),
      //   child: SvgPicture.asset(
      //     assetName,
      //     height: constraints.maxWidth * 0.05,
      //     width: constraints.maxWidth * 0.05,
      //   ),
      // ),
    ),

    textAlign: TextAlign.center,
    validator: validator,
  );
}