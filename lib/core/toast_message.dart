import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ToastMessages {
  static late FToast fToast;

  static showToast({
    required BuildContext context,
    required Color bgColor,
    required Icon icon,
    required String text,
    ToastGravity gravity = ToastGravity.BOTTOM,
  }) {
    fToast = FToast();
    fToast.init(context);

    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double fontSize = screenWidth * 0.035; // 4% of screen width
    double paddingVertical = screenHeight * 0.01; // 1% of screen height
    double paddingHorizontal = screenWidth * 0.05; // 5% of screen width

    Widget toast = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(
        screenWidth * 0.05,
      ), // 5% of screen width
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: paddingHorizontal,
          vertical: paddingVertical,
        ),
        child: ListTile(
          leading: icon,
          title: Text(
            '$text',
            style: AppFonts.body(fontSize: fontSize, color: Colors.white),
          ),
        ),
      ),
    );

    fToast.showToast(
      child: toast,
      gravity: gravity,
      toastDuration: Duration(seconds: 3),
    );
  }
}
