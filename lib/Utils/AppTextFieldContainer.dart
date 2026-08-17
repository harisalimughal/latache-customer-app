import 'package:latache/Utils/colors.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomTextFieldContainer extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final double? height;
  final double? width;

  const CustomTextFieldContainer({super.key,
    required this.controller,
    required this.hintText, this.height, this.width,
  });

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);

    return Container(
      height: height ?? 80.0, // Default height is 80 if not provided
      width: width, // Width
      decoration: BoxDecoration(
        gradient: AppColor.Appthemecolor,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child: Container(
          padding: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            color: startViewModel.mode == ThemeMode.light?Colors.white:AppColor.darkmodeColor,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: TextField(
            textInputAction: TextInputAction.done,
            controller: controller,
            maxLines: null,
            expands: true,
            cursorWidth: 1.5,
            style: TextStyle(color: startViewModel.mode == ThemeMode.light?Colors.black:Colors.white70),
            textAlignVertical: height != null ? TextAlignVertical.center : TextAlignVertical.top,

            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hintText,

              hintStyle:  TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                fontWeight: FontWeight.w500,

                color: startViewModel.mode == ThemeMode.light?Color(0xFF043D6C):Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
