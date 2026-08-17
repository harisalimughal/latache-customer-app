import 'package:latache/Utils/colors.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class DrawerAppButton extends StatelessWidget {
  final String svgAssetPath;
  final double size;
  final Color backgroundColor;
  final Color iconColor;

  const DrawerAppButton ({
    super.key,
    required this.svgAssetPath,
    this.size = 42.0,
    this.backgroundColor = const Color(0xFFE6F1F9),
    this.iconColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);

    return InkWell(
      onTap: () => Scaffold.of(context).openDrawer(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: startViewModel.mode == ThemeMode.light
                    ?   backgroundColor
                    : AppColor.buttoncolor,
              ),
              child: Center(
                child: SvgPicture.asset(
                  svgAssetPath,
                  width: size * 0.33,
                  height: size * 0.24,
                  color: iconColor, // Change the color of the SVG image
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
