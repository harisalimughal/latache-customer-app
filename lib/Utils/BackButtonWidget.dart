import 'package:latache/Utils/colors.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class BackButtonWidget extends StatelessWidget {
  final double size;
  final Color borderColor;
  final Color backgroundColor;
  final Color iconColor;

  const BackButtonWidget({
    super.key,
    this.size = 42.0,
    this.borderColor = Colors.blue,
    this.backgroundColor = Colors.white,
    this.iconColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);

    return InkWell(
      onTap: () {
        Navigator.pop(context);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                border: Border.all(
                  color: borderColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(7),
                color:   startViewModel.mode == ThemeMode.light
              ?  backgroundColor
              : AppColor.buttoncolor,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/SVG/back_icon.svg',
                  width: size * 0.71,
                  height: size * 0.71,
                  color: iconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
