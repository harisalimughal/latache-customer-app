
import 'package:latache/Utils/colors.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';


class CustomDropdown extends StatefulWidget {
  final double? height;
  final double? width;
  final double? radius;
  final Color? color;
  final Color? focusedColor;
  final Color? dropdownColor;
  final Color? textColor;
  final Color? focusBorderColor;
  final Color? borderColor;
  final String? selectedOption;
  final String? imagePath;
  final EdgeInsetsGeometry? selectedTextPadding;
  final List<String> options;
  final ValueChanged<String>? onChanged;

  const CustomDropdown({
    Key? key,
    this.height,
    this.width,
    this.radius,
    this.color,
    this.focusedColor,
    this.dropdownColor,
    this.textColor,
    this.focusBorderColor,
    this.borderColor,
    this.selectedOption,
    this.imagePath,
    this.selectedTextPadding,
    required this.options,
    this.onChanged,
  }) : super(key: key);

  @override
  _CustomDropdownState createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  late FocusNode _containerFocusNode;
  late TextEditingController _searchController;
  late ScrollController _scrollController;
  bool _isFocused = false;
  bool _isExpanded = false;
  bool _isSearchMode = false;
  List<String> _filteredOptions = [];

  @override
  void initState() {
    super.initState();
    _containerFocusNode = FocusNode();
    _containerFocusNode.addListener(_onFocusChange);
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
    _scrollController = ScrollController();
    _filteredOptions = widget.options;
  }

  @override
  void dispose() {
    _containerFocusNode.removeListener(_onFocusChange);
    _containerFocusNode.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _containerFocusNode.hasFocus;
    });
  }

  void _onSearchChanged() {
    setState(() {
      _filteredOptions = widget.options
          .where((option) => option.toLowerCase().contains(_searchController.text.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    StartViewModel startViewModel = Provider.of<StartViewModel>(context);


  return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Focus(
          focusNode: _containerFocusNode,
          child: InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
                if (_isExpanded) {
                  _containerFocusNode.requestFocus();
                  _isSearchMode = true;
                } else {
                  _isSearchMode = false;
                  _searchController.clear();
                  _filteredOptions = widget.options;
                }
              });
            },
            child: Container(
              height: widget.height,
              width: widget.width,
              decoration: BoxDecoration(
                color: _isFocused
                    ? startViewModel.mode == ThemeMode.light
                    ? widget.focusedColor:AppColor.darkmodeColor
                    : startViewModel.mode == ThemeMode.light
                    ? widget.color :AppColor.darkmodeColor ,
                borderRadius: BorderRadius.circular(widget.radius ?? 7.0),
                border: Border.all(
                  color: _isFocused
                      ? widget.focusBorderColor ?? Theme.of(context).primaryColor
                      : widget.borderColor ?? Theme.of(context).dividerColor,
                ),
              ),
              child: Row(
                children: [
                  if (widget.imagePath != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFF086FC4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: SvgPicture.asset(
                          widget.imagePath!,
                          width: 2,
                          height: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Expanded(
                    child: _isSearchMode
                        ? TextField(
                      style: TextStyle(color: startViewModel.mode == ThemeMode.light
                          ? Colors.black:Colors.white70),
                      controller: _searchController,
                      decoration:  InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(color: startViewModel.mode == ThemeMode.light
                            ? Colors.black:Colors.white70),
                        border: InputBorder.none,


                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    )
                        : Padding(
                      padding: widget.selectedTextPadding ?? const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        widget.selectedOption ?? 'Please Select Options',
                        style:  TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: startViewModel.mode == ThemeMode.light
                              ? const Color(0xFF043D6C): Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  if (!_isSearchMode)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: SvgPicture.asset(
                        'assets/SVG/dropdownarrow.svg',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_isExpanded)
          Container(
            constraints: BoxConstraints(
              maxHeight: 200,
              minWidth: widget.width ?? double.infinity,
            ),
            decoration: BoxDecoration(
              color: startViewModel.mode == ThemeMode.light
                  ?  widget.dropdownColor:AppColor.darkmodeColor ,
              borderRadius: BorderRadius.circular(widget.radius ?? 7.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _filteredOptions.length,
                itemBuilder: (BuildContext context, int index) {
                  return ListTile(
                    title: Text(
                      _filteredOptions[index],
                      style:  TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color:startViewModel.mode == ThemeMode.light
                            ?  const Color(0xFF043D6C):Colors.white70,
                      ),
                    ),
                    onTap: () {
                      widget.onChanged?.call(_filteredOptions[index]);
                      setState(() {
                        _isExpanded = false;
                        _isSearchMode = false;
                      });
                    },
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

