

import 'dart:developer';


import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Navigation/navigation_service.dart';
import 'package:latache/Utils/Appbutton.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/dropdown.dart';
import 'package:latache/locator.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';

import 'package:latache/navigation/router_path.dart' as router;
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';


class ChooseLanguage extends StatefulWidget {
  const ChooseLanguage({Key? key}) : super(key: key);

  @override
  State<ChooseLanguage> createState() => _ChooseLanguageState();
}

class _ChooseLanguageState extends State<ChooseLanguage> implements HomeView {
 late StartViewModel _startViewModel;
  late NavigationService _navigationService;
  final List<String> _options = ['English', 'Urdu', 'Hindi', 'Arabic'];
  String _selectedOption = 'English';

  @override
  void initState() {
    super.initState();
    _startViewModel=Provider.of(context,listen: false);

    _navigationService = locator<NavigationService>();
    getsSelectedLanguage();

  
  }

  getsSelectedLanguage(){
    _startViewModel.getLanguageName().then((languageName) {
      setState(() {
        _selectedOption = languageName;
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    final StartViewModel startViewModel = Provider.of<StartViewModel>(context,listen: true);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(

           child:  SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 100),
                        Center(
                          child: SvgPicture.asset(
                            'assets/SVG/language.svg',
                            height: 68,
                            width: 68,
                          ),
                        ),
                        const SizedBox(height: 10),
               Text(
                          AppLocalizations.of(context)!.what_lang,

                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.05,
                            color: Color(0xFF032F52),
                          ),
                        ),
                        const SizedBox(height: 10),
                        CustomDropdown(
                          height: 60,
                          selectedOption: _selectedOption,
                          options: _options,
                          borderColor: const Color(0xFFD3DBDE),
                          focusedColor: AppColor.fieldsColor,
                          focusBorderColor: const Color(0xFF086FC4),
                          dropdownColor: Colors.white,
                          color: Colors.white38,
                          imagePath: 'assets/SVG/search.svg',
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedOption = newValue!;
                              int index = _options.indexOf(newValue);
                              log('Selected index: $index');
                            startViewModel.setLanguageBasedOnIndex(index);

                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 40,),
                    Padding(
                      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: Appbutton(
                        onPressed: () {
                          _navigationService.navigatePushReplace(router.Homescreen);
                        },
                        buttonText: 'Next',
                      ),
                    ),
                  ],
                ),
              ),

    )
    ),
    );

  }

  @override
  goto({required String screen}) {
    // TODO: implement goto
    throw UnimplementedError();
  }

  @override
  onError({required String errorMsg}) {
    // TODO: implement onError
    throw UnimplementedError();
  }

  @override
  onSuccess({required String msg}) {
    // TODO: implement onSuccess
    throw UnimplementedError();
  }

  @override
  setViewModel(t) {
    // TODO: implement setViewModel
    throw UnimplementedError();
  }
}
