import 'package:latache/Utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class DataLoading extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  const DataLoading({super.key, required this.child, required this.isLoading});

  @override
  State<DataLoading> createState() => _DataLoadingState();
}

class _DataLoadingState extends State<DataLoading> {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Stack(
      children: [
        widget.child,
        widget.isLoading
            ? Container(
                width: size.width,
                height: size.height,
                color: AppColor.surface,
                child: Center(
                  child: SpinKitThreeInOut(
                    itemBuilder: (BuildContext context, int index) {
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: index.isEven
                              ? AppColor.darkmodeColor
                              : AppColor.fieldsColor,
                          shape: BoxShape.circle,
                        ),
                      );
                    },
                    size: 40.0,
                  ),
                ),
              )
            : const SizedBox(),
      ],
    );
  }
}
