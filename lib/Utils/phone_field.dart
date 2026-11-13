import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/textfield.dart';

class Country {
  final String name;
  final String iso;
  final String dialCode;

  const Country(this.name, this.iso, this.dialCode);

  /// Flags are derived from the ISO code (regional indicator symbols) so no
  /// flag assets have to ship with the app.
  String get flag => iso
      .toUpperCase()
      .codeUnits
      .map((c) => String.fromCharCode(c - 0x41 + 0x1F1E6))
      .join();
}

/// Morocco is the default dial code on the sign-up form.
const Country kDefaultCountry = Country('Morocco', 'MA', '+212');

/// Markets Latache serves first, then the usual suspects.
const List<Country> kCountries = [
  kDefaultCountry,
  Country('Algeria', 'DZ', '+213'),
  Country('Tunisia', 'TN', '+216'),
  Country('Egypt', 'EG', '+20'),
  Country('Saudi Arabia', 'SA', '+966'),
  Country('United Arab Emirates', 'AE', '+971'),
  Country('Qatar', 'QA', '+974'),
  Country('Kuwait', 'KW', '+965'),
  Country('Bahrain', 'BH', '+973'),
  Country('Oman', 'OM', '+968'),
  Country('Jordan', 'JO', '+962'),
  Country('Lebanon', 'LB', '+961'),
  Country('Turkey', 'TR', '+90'),
  Country('France', 'FR', '+33'),
  Country('Spain', 'ES', '+34'),
  Country('Italy', 'IT', '+39'),
  Country('Germany', 'DE', '+49'),
  Country('Netherlands', 'NL', '+31'),
  Country('Belgium', 'BE', '+32'),
  Country('United Kingdom', 'GB', '+44'),
  Country('Ireland', 'IE', '+353'),
  Country('United States', 'US', '+1'),
  Country('Canada', 'CA', '+1'),
  Country('India', 'IN', '+91'),
  Country('Pakistan', 'PK', '+92'),
  Country('Bangladesh', 'BD', '+880'),
  Country('Indonesia', 'ID', '+62'),
  Country('Malaysia', 'MY', '+60'),
  Country('Nigeria', 'NG', '+234'),
  Country('South Africa', 'ZA', '+27'),
  Country('Australia', 'AU', '+61'),
];

/// Dial-code selector paired with a phone number field, laid out as two
/// adjacent boxes so the number field can show its own validation error.
class PhoneField extends StatefulWidget {
  final TextEditingController controller;
  final Country initialCountry;
  final ValueChanged<Country>? onCountryChanged;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final void Function(String)? onFieldSubmitted;

  const PhoneField({
    super.key,
    required this.controller,
    this.initialCountry = kDefaultCountry,
    this.onCountryChanged,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late Country _country = widget.initialCountry;

  Future<void> _pickCountry() async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountryPickerSheet(selected: _country),
    );
    if (picked != null && mounted) {
      setState(() => _country = picked);
      widget.onCountryChanged?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _pickCountry,
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColor.fieldFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.fieldBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_country.flag, style: const TextStyle(fontSize: 19)),
                const SizedBox(width: 6),
                Text(
                  _country.dialCode,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.textPrimary,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: AppColor.textSecondary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppTextField(
            controller: widget.controller,
            hintText: AppLocalizations.of(context).utilsPhoneNumber,
            keyboardType: TextInputType.phone,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onFieldSubmitted,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
              LengthLimitingTextInputFormatter(15),
            ],
            validator: widget.validator,
          ),
        ),
      ],
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final Country selected;

  const _CountryPickerSheet({required this.selected});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final TextEditingController _search = TextEditingController();
  List<Country> _results = kCountries;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _filter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _results = q.isEmpty
          ? kCountries
          : kCountries
                .where(
                  (c) =>
                      c.name.toLowerCase().contains(q) ||
                      c.dialCode.contains(q) ||
                      c.iso.toLowerCase() == q,
                )
                .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return GlassBar(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          solidity: 0.88,
          child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.fieldBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).uiSelectCountry,
                      style: AppFonts.heading(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColor.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _search,
                      hintText: AppLocalizations.of(context).utilsSearchCountry,
                      icon: Icons.search_rounded,
                      textInputAction: TextInputAction.search,
                      onChanged: _filter,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: AppColor.fieldBorder,
                    indent: 20,
                    endIndent: 20,
                  ),
                  itemBuilder: (context, i) {
                    final country = _results[i];
                    final selected = country.iso == widget.selected.iso;
                    return ListTile(
                      onTap: () => Navigator.pop(context, country),
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        country.name,
                        style: AppFonts.body(
                          fontSize: 14.5,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      trailing: Text(
                        country.dialCode,
                        style: AppFonts.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppColor.primary
                              : AppColor.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
