

import 'dart:developer';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Utils/Appbutton.dart';
import 'package:latache/Utils/Circular_image.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/textfield.dart';

import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:flutter/material.dart';


import 'package:latache/locator.dart';
import 'package:provider/provider.dart';

import 'package:latache/Navigation/Navigation_service.dart';

class   Login  extends StatefulWidget {
  const  Login({Key? key}) : super(key: key);

  @override
  State< Login> createState() => _LoginState();
}

class _LoginState extends State<Login> implements LoginView
    {
      
  final String bgImage = 'assets/images/3x/meditation_bg.png';
  final String audioIcon = 'assets/images/3x/audio.png';
  final Widget fav = Image.asset(
    "assets/images/3x/fav.png",
    height: 40,
    width: 40,
  );
  final Widget unFav = Image.asset(
    "assets/images/3x/unfav.png",
    height: 40,
    width: 40,
  );
  late NavigationService _navigationService;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // bool isExpanded = true, isFirst = true;
  // late double expandAbleHeight;
  late SignInViewModel  _provider;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();


    _provider = Provider.of(context, listen: false);
    _provider.init(loginView: this);



  }



  @override
  Widget build(BuildContext context) {

    StartViewModel startViewModel = Provider.of<StartViewModel>(context);
    Size _size = MediaQuery.of(context).size;


    return Container(
 decoration:  BoxDecoration(
    color:startViewModel.mode == ThemeMode.light? AppColor.backgroundColor:AppColor.buttonColor2,
    // image:startViewModel.mode == ThemeMode.light? null
    // DecorationImage(image: AssetImage("assets/images/bg1.png"),fit: BoxFit.fill),

    ),
      child:DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: startViewModel.mode == ThemeMode.light
              ? AppColor.backgroundColor
              : Colors.transparent,
          body:
          // VisibilityDetector(
          //   key: Key('meditation_ctg_key'),
          //   onVisibilityChanged: (visibilityInfo) {
          //     _mainApiService.updateLogs(
          //         actionType: 'Meditation Category', actionID: '');
          //   },
          //   child:
            SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Column(
                      children: [

                        Expanded(
                          flex: 1,
                          child: Container(),
                        ),

                      ],
                    ),
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                       return Align(
                          alignment: Alignment.bottomCenter,

                          child: SingleChildScrollView(
                            child: Form(
                              key: _formKey,
                              child: Container(
                                height: _size.height / 1.3,
                                width: _size.width,
                                padding: const EdgeInsets.symmetric(horizontal: 40),
                                decoration: BoxDecoration(
                                    color: startViewModel.mode == ThemeMode.light
                                        ? Colors.white
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(24),
                                        topRight: Radius.circular(24))),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    SvgPicture.asset(
                                      'assets/svg/logo.svg',
                                // Set your desired color
                                      width: 70,
                                      height:70,// Set your desired width
                                      // Set your desired height
                                    ),
                                    const SizedBox(
                                      height: 16.5,
                                    ),
                                    SvgPicture.asset(
                                      'assets/svg/logo_text.svg',
                                      width: 180,
                                      height:28,
                                      color: const Color(0xFFF141414),

                                      // Set your desired height
                                    ),
                                    const SizedBox(height: 17.5,),
                                    buildTextField(
                                      borderRadius: 30.0,
                                      constraints: constraints,
                                      hintText: 'Enter your name',
                                      // assetName: 'assets/SVG/User_icon.svg',
                                      controller: _emailController,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your email';
                                        }
                                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                                          return 'Please enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 28,),
                                    buildTextField(
                                      borderRadius: 30.0,
                                      constraints: constraints,
                                      hintText: 'Enter your name',
                                      // assetName: 'assets/SVG/User_icon.svg',
                                      controller: _passwordController,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        if (value.length < 8) {
                                          return 'Password must be at least 8 characters';
                                        }
                                        return null;
                                      },
                                      obscureText: true,
                                    ),
                                    const SizedBox(height: 15,),
                                    Appbutton(
                                        borderRadius: 30.0,

                                      onPressed:(){ if (
                                      _formKey.currentState!.validate()) {
                                        log('Email: ${_emailController.text}');
                                        log('Password: ${_passwordController.text}');

                                        _provider.doLogin(userEmail: _emailController.text,
                                            userPass: _passwordController.text, type: 'l');
                                        // Add your form submission logic here
                                      }},
                                      buttonText: 'Login',
                                    ),
                                    const SizedBox(height: 16,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Row(
                                          children: [
                                            CustomCircularCheckbox(
                                              isChecked: false, // Change to `true` if you want it checked initially
                                              onChanged: (value) {

                                                // Handle checkbox state change
                                              },
                                            ),
                                            const SizedBox(width: 10,),
                                            const Text("Keep logged in"),
                                          ],
                                        ),
                                        const Text(
                                          'Forget Password?',
                                          style: TextStyle(
                                            color: Color(0xFF4A475A),
                                            // fontFamily: 'Manrope',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            decoration: TextDecoration.underline,
                                            decorationColor: Color(0xFF4A475A),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 42,),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 25.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Divider(
                                              thickness: 0.5,
                                              color: Colors.grey[400],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                            child: Text(
                                              'OR login WITH',
                                              style: TextStyle(color: Colors.grey[700]),
                                            ),
                                          ),
                                          Expanded(
                                            child: Divider(
                                              thickness: 0.5,
                                              color: Colors.grey[400],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 13,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        CustomCircleContainer(imagePath: 'assets/images/google.png', width: 48,height: 48, imageHeight: 60,imageWidth: 60, gradientColors: [Colors.grey.shade100, Colors.grey.shade100],),
                                       const SizedBox(width: 20,),
                                        CustomCircleContainer(imagePath: 'assets/images/apple.png', width: 48,height: 48, imageHeight: 60,imageWidth: 60, gradientColors: [Colors.grey.shade100, Colors.grey.shade100],),

                                      ],
                                    ),
                                    const SizedBox(height: 38,),
                                    GradientBorderButton(text: 'Create account', height: 40, width: _size.width, onPressed: () {  }, color: Colors.grey.shade200, fontWeight: FontWeight.w400,)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },

                    ),

                  ],
                )),
          ),
        ),
      );

  }

  @override
  gotoScreen(String goto, String routeType) {
    // TODO: implement gotoScreen
    throw UnimplementedError();
  }

  @override
  setViewModel(t) {
    // TODO: implement setViewModel
    throw UnimplementedError();
  }

  @override
  showError(String msg) {
    // TODO: implement showError
    throw UnimplementedError();
  }

  @override
  showSuccess(String msg) {
    // TODO: implement showSuccess
    throw UnimplementedError();
  }



}
class CustomCircularCheckbox extends StatefulWidget {
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  const CustomCircularCheckbox({
    required this.isChecked,
    required this.onChanged,
  });

  @override
  _CustomCircularCheckboxState createState() => _CustomCircularCheckboxState();
}

class _CustomCircularCheckboxState extends State<CustomCircularCheckbox> {
  bool isChecked;

  _CustomCircularCheckboxState() : isChecked = false;

  @override
  void initState() {
    super.initState();
    isChecked = widget.isChecked;
  }

  void _toggleCheckbox() {
    setState(() {
      isChecked = !isChecked;
    });
    widget.onChanged(isChecked);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleCheckbox,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey, width: 2),
        ),
        child: isChecked
            ? Center(
          child: Container(
            width: 12,
            height: 12,
            decoration:  BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade400,
            ),
          ),
        )
            : null,
      ),
    );
  }
}