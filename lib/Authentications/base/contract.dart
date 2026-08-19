

import 'package:latache/Authentications/base/base_view.dart';

abstract class SignupView extends BaseView{
  showError(String msg); //called when the is an error to display
  showSuccess(String msg); //message displayed when login is successful
  gotoScreen(String goto);
}



abstract class HomeView extends BaseView{
  onError({required String errorMsg});
  onSuccess({required String msg, });

  goto({required String screen});






}
abstract class BaseLoginViewModel  {
  sendSocialCredential({required String id,required String firstName,required String lastName,required String email,required String signupType,required String firebaseToken});
  appleSignIn();
  facebookSignIn();
  googleSignIn();
  faceIdOrFingerSignIn();
  Future doLogin({required String userEmail, required String userPass, required String type});
  setLoading(bool loading);
  initialize({required LoginView loginView});

}
abstract class BaseSignupViewModel extends HomeView {

  initialize({required HomeView homeView});

}

abstract class LoginView extends BaseView{
  showError(String msg); //called when the is an error to display
  showSuccess(String msg); //message displayed when login is successful
  gotoScreen(String goto,String routeType, );
}


abstract class DashboardView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

abstract class HomeScreenView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

abstract class TaskerView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}
