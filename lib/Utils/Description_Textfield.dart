
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import flutter_svg package

// class CustomTextField extends StatefulWidget {
//   final String? hintText;
//   final int maxLines;
//   final double? width;
//   final double? height;
//   final Color? borderColor;
//   final Color? focusedBorderColor;
//   final Function(String)? onChanged;
//   final TextEditingController? controller;
//   final String? prefixSvgPath;
//   final double? prefixSvgWidth;
//   final double? prefixSvgHeight;
//
//   const CustomTextField({
//     Key? key,
//     this.hintText,
//     this.maxLines = 1,
//     this.width,
//     this.height,
//     this.borderColor,
//     this.focusedBorderColor,
//     this.onChanged,
//     this.controller,
//     this.prefixSvgPath, this.prefixSvgWidth=24, this.prefixSvgHeight=24, // Initialize SVG path parameter
//   }) : super(key: key);
//
//   @override
//   _CustomTextFieldState createState() => _CustomTextFieldState();
// }
//
// class _CustomTextFieldState extends State<CustomTextField> {
//   late FocusNode _focusNode;
//   bool _isFocused = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode = FocusNode();
//     _focusNode.addListener(_onFocusChange);
//   }
//
//   @override
//   void dispose() {
//     _focusNode.removeListener(_onFocusChange);
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   void _onFocusChange() {
//     setState(() {
//       _isFocused = _focusNode.hasFocus;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: widget.width,
//       height: widget.height,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         decoration: BoxDecoration(
//           border: Border.all(
//             color: _isFocused
//                 ? widget.focusedBorderColor ?? Colors.blue
//                 : widget.borderColor ?? Theme.of(context).dividerColor,
//           ),
//           borderRadius: BorderRadius.circular(7),
//         ),
//         child: Row(
//           children: [
//             if (widget.prefixSvgPath != null) // Show SVG icon if provided
//               Padding(
//                 padding: const EdgeInsets.only(left: 0.0, right: 8.0),
//                 child: SvgPicture.asset(
//                   widget.prefixSvgPath!,
//                   width: widget.prefixSvgWidth,
//                   height:  widget.prefixSvgHeight,
//                   // Adjust color as needed
//                 ),
//               ),
//             Expanded(
//               child: TextField(
//                 controller: widget.controller,
//                 textAlign: TextAlign.start,
//                 focusNode: _focusNode,
//                 decoration: InputDecoration(
//                   hintText: widget.hintText,
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.zero,
//                 ),
//                 maxLines: widget.maxLines,
//                 style: const TextStyle(height: 1),
//                 onChanged: widget.onChanged,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
class CustomTextField extends StatefulWidget {
  final String? hintText;
  final int maxLines;
  final double? width;
  final double? height;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final String? prefixSvgPath;
  final double? prefixSvgWidth;
  final double? prefixSvgHeight;
  final String? Function(String?)? validator;

  const CustomTextField({
    Key? key,
    this.hintText,
    this.maxLines = 1,
    this.width,
    this.height,
    this.borderColor,
    this.focusedBorderColor,
    this.onChanged,
    this.controller,
    this.prefixSvgPath,
    this.prefixSvgWidth = 24,
    this.prefixSvgHeight = 24,
    this.validator, // Add validator parameter
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: _isFocused
                ? widget.focusedBorderColor ?? Colors.blue
                : widget.borderColor ?? Theme.of(context).dividerColor,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          children: [
            if (widget.prefixSvgPath != null) // Show SVG icon if provided
              Padding(
                padding: const EdgeInsets.only(left: 0.0, right: 8.0),
                child: SvgPicture.asset(
                  widget.prefixSvgPath!,
                  width: widget.prefixSvgWidth,
                  height: widget.prefixSvgHeight,
                  // Adjust color as needed
                ),
              ),
            Expanded(
              child: TextFormField(

                controller: widget.controller,
                textAlign: TextAlign.start,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                maxLines: widget.maxLines,
                style: const TextStyle(height: 1),
                onChanged: widget.onChanged,
                validator: widget.validator, // Add validator here
              ),
            ),
          ],
        ),
      ),
    );
  }
}
