


import 'dart:developer';


import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/services/signupapi_service.dart';
import 'package:provider/provider.dart';

import '../../../sdk/network/flutter_dio.dart';
import 'package:latache/navigation/router_path.dart' as router;

class Signup extends StatefulWidget {
  const Signup({Key? key}) : super(key: key);

  @override
  _SignupState createState() => _SignupState();
}

class _SignupState extends State<Signup> implements HomeView {
  late SignUpViewModel _provider;
  late SignupApiService signupApiService;
  late NavigationService _navigationService;

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();

    signupApiService = SignupApiService(FlutterDio());
    _provider = Provider.of(context, listen: false);
    _provider.initialize(homeView: this);
  }

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  Widget _buildSocialButton({
    required BoxConstraints constraints,
    required String assetName,
    required String buttonText,
  }) {
    return SizedBox(
      height: constraints.maxHeight * 0.06,
      child: ElevatedButton(
        onPressed: null,
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(const Color(0xFFEFF2F3)),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              assetName,
              width: constraints.maxWidth * 0.04,
              height: constraints.maxWidth * 0.04,
            ),
            SizedBox(width: constraints.maxWidth * 0.04),
            Text(
              buttonText,
              style: TextStyle(
                color: const Color(0xFF043D6C),
                fontFamily: 'Manrope',
                letterSpacing: 1.5,
                fontSize: constraints.maxWidth * 0.03,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Image(
                      //   height: constraints.maxHeight * 0.06,
                      //   image: const AssetImage('assets/images/logo.png'),
                      // ),
                      SizedBox(height: constraints.maxHeight * 0.04),
                      Text(
                        'Create Your Account',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: constraints.maxWidth * 0.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.05,
                          color: const Color(0xFF032F52),
                        ),
                      ),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      _buildSocialButton(
                        constraints: constraints,
                        assetName: 'assets/images/google_icon.svg',
                        buttonText: 'Continue With Google',
                      ),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      _buildSocialButton(
                        constraints: constraints,
                        assetName: 'assets/images/apple.svg',
                        buttonText: 'Continue With Apple',
                      ),
                      SizedBox(height: constraints.maxHeight * 0.04),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            color: const Color(0xFFD3DBDE),
                            height: 1,
                            width: constraints.maxWidth * 0.4,
                          ),
                          const Text(
                            'Or',
                            style: TextStyle(
                                color: Color(0xFF3F6F81), fontSize: 18),
                          ),
                          Container(
                            color: const Color(0xFFD3DBDE),
                            height: 1,
                            width: constraints.maxWidth * 0.4,
                          ),
                        ],
                      ),
                      SizedBox(height: constraints.maxHeight * 0.04),
                      buildTextField(
                        constraints: constraints,
                        hintText: 'Enter your name',
                        // assetName: 'assets/SVG/User_icon.svg',
                        controller: _nameController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      buildTextField(
                        constraints: constraints,
                        hintText: 'Email',
                        // assetName: 'assets/SVG/email_icon.svg',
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
                      SizedBox(height: constraints.maxHeight * 0.02),
                      buildTextField(
                        constraints: constraints,
                        hintText: 'Password',
                        // assetName: 'assets/SVG/password_icon.svg',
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
                      SizedBox(height: constraints.maxHeight * 0.02),
                      buildTextField(
                        constraints: constraints,
                        hintText: 'Confirm Password',
                        // assetName: 'assets/SVG/password_icon.svg',
                        controller: _confirmPasswordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        obscureText: true,
                      ),
                      SizedBox(height: constraints.maxHeight * 0.01),
                      //
                      SizedBox(height: constraints.maxHeight * 0.05),
                      Container(
                        height: constraints.maxHeight * 0.07,
                        width: constraints.maxWidth,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF086FC4), Color(0xFF73CAEB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(7),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3), // Shadow color
                              spreadRadius: 2, // Spread radius
                              blurRadius: 10, // Blur radius
                              offset: const Offset(0, 6), // Offset in x and y directions
                            ),
                          ],
                        ),
                        child: Consumer<SignUpViewModel>(
                          builder: (context, provider, child) {
                            return provider.getLoadingSignup
                                ? const Center(
                              child: CircularProgressIndicator(),
                            )
                                : ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  log('Name: ${_nameController.text}');
                                  log('Email: ${_emailController.text}');
                                  log('Password: ${_passwordController.text}');
                                  log('Confirm Password: ${_confirmPasswordController.text}');

                                  var data = {
                                    'name': _nameController.text,
                                    'email': _emailController.text,
                                    'password': _passwordController.text,
                                  };
                                  var signUp = FormData.fromMap(data);
                                  signupApiService.signup(
                                    signUpRequest: signUp,
                                    provider: _provider,
                                  );
                                }
                              },
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all(Colors.transparent),
                                shape: MaterialStateProperty.all(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                ),
                                elevation: MaterialStateProperty.all(0),
                              ),
                              child: Text(
                                'Login',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: constraints.maxWidth * 0.035,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Container(
                      //   height: constraints.maxHeight * 0.07,
                      //   width: constraints.maxWidth,
                      //   decoration: BoxDecoration(
                      //     gradient: const LinearGradient(
                      //       colors: [Color(0xFF086FC4), Color(0xFF73CAEB)],
                      //       begin: Alignment.topLeft,
                      //       end: Alignment.bottomRight,
                      //     ),
                      //     borderRadius: BorderRadius.circular(7),
                      //   ),
                      //   child: ElevatedButton(
                      //     onPressed: () {
                      //       if (_formKey.currentState!.validate()) {
                      //         log('Name: ${_nameController.text}');
                      //         log('Email: ${_emailController.text}');
                      //         log('Password: ${_passwordController.text}');
                      //         log(
                      //             'Confirm Password: ${_confirmPasswordController
                      //                 .text}');
                      //
                      //         var data = {
                      //           'name': '${_nameController.text}',
                      //           'email': '${_emailController.text}',
                      //           'password': '${_passwordController.text}',
                      //
                      //         };
                      //         var signUp = FormData.fromMap(data);
                      //         signupApiService.signup(
                      //             signUpRequest: signUp, provider: _provider);
                      //       }
                      //     },
                      //     style: ButtonStyle(
                      //       backgroundColor: MaterialStateProperty.all(
                      //           Colors.transparent),
                      //       shape: MaterialStateProperty.all(
                      //         RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(7),
                      //         ),
                      //       ),
                      //       elevation: MaterialStateProperty.all(0),
                      //     ),
                      //     child: Text(
                      //       'Login',
                      //       style: TextStyle(
                      //         fontFamily: 'Manrope',
                      //         fontSize: constraints.maxWidth * 0.035,
                      //         color: Colors.white,
                      //         fontWeight: FontWeight.w700,
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: constraints.maxHeight * 0.04),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Already have an account?",
                            style: TextStyle(
                              fontFamily: 'Manrope',

                              fontSize: constraints.maxWidth * 0.034,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF4A475A),
                            ),
                          ),
                          SizedBox(width: constraints.maxWidth * 0.01),
                          InkWell(
                            onTap: () {
                              _navigationService.navigatePushReplace(router.Login);

                            },
                            child: Text(
                              'Sign in Now',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: constraints.maxWidth * 0.034,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF086FC4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }




  @override
  onError({required String errorMsg}) {
    // TODO: implement onError
    throw UnimplementedError();
  }
  setViewModel(t) => _provider.homeView = t;

  @override
  onSuccess({required String msg}) {
    ToastMessages.showToast(
      context: context,
      bgColor: Colors.green,
      icon: const Icon(Icons.login),
      text: '$msg',

    );
    _navigationService.navigatePushReplace(router.Login);


  }

  @override
  goto({required String screen}) {
    // TODO: implement goto
    throw UnimplementedError();
  }




}





