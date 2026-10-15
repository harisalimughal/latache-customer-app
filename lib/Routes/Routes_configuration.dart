//
// import 'package:cosmochat/Authentications/signup/screen/Registration.dart';
// import 'package:cosmochat/Authentications/SignIn/screen/login_screen.dart';
// import 'package:cosmochat/Routes/routes.dart';
// import 'package:flutter/material.dart';
//
//
// import '../Splash/splash_screen.dart';
//
//
//
// class Routes {
//   static final Map<String, WidgetBuilder> routes = {
//     RouteName.splashscreen: (_) => const Splashscreen(),
//     RouteName.Siginup: (_) =>  Signup(),
//     RouteName.  LoginPage: (_) =>  Login(),
//
//
//
//
//
//
//
//   };
//
//   static Route<dynamic> generateRoute(RouteSettings settings) {
//     final String? routeName = settings.name;
//     final WidgetBuilder? builder = routes[routeName!];
//
//     if (builder != null) {
//       return PageRouteBuilder(
//         pageBuilder: (context, animation, secondaryAnimation) => builder(context),
//         transitionDuration: const Duration(milliseconds: 600),
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           const double begin = 0.0;
//           const double end = 1.0;
//           const Curve curve = Curves.easeInOut;
//
//           var tween = Tween<double>(begin: begin, end: end).chain(
//             CurveTween(curve: curve),
//           );
//
//           var opacityAnimation = tween.animate(animation);
//
//           // Add slide effect
//           var slideAnimation = Tween<Offset>(
//             begin: const Offset(1.0, 0.0),
//             end: Offset.zero,
//           ).animate(
//             CurvedAnimation(
//               parent: animation,
//               curve: Interval(0.0, 1.0, curve: Curves.easeInOut),
//             ),
//           );
//
//           return SlideTransition(
//             position: slideAnimation,
//             child: FadeTransition(
//               opacity: opacityAnimation,
//               child: child,
//             ),
//           );
//         },
//         settings: settings,
//       );
//     }
//
//     return MaterialPageRoute(
//       builder: (_) => const Scaffold(
//         body: Center(
//           child: Text('No Routes'),
//         ),
//       ),
//     );
//   }
//
// }
