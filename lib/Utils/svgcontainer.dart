// import 'package:flutter/material.dart';
//
// class RoundedIconContainer extends StatelessWidget {
//   final Widget child;
//   final Color backgroundColor;
//   final double height;
//   final double width;
//   final double padding;
//   final double borderRadius;
//
//
//   const RoundedIconContainer({
//
//     required this.child,
//     this.backgroundColor = Colors.blue,
//     this.height = 45,
//     this.width = 35,
//     this.padding = 8, this.borderRadius=17,
//   }) ;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: height,
//       width: width,
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: BorderRadius.circular(borderRadius),
//       ),
//       padding: EdgeInsets.all(padding),
//       child: child,
//     );
//   }
// }
import 'package:flutter/material.dart';

class RoundedIconContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double height;
  final double width;
  final double padding;
  final double borderRadius;
  final VoidCallback? onTap; // Add this line for the onTap callback

  const RoundedIconContainer({
    required this.child,
    this.backgroundColor = Colors.blue,
    this.height = 45,
    this.width = 35,
    this.padding = 8,
    this.borderRadius = 17,
    this.onTap, // Initialize the onTap callback
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Use GestureDetector for the onTap functionality
      onTap: onTap, // Assign the onTap callback
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: EdgeInsets.all(padding),
        child: child,
      ),
    );
  }
}
