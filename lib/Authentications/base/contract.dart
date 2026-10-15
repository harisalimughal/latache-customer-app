import 'package:latache/Authentications/base/base_view.dart';

abstract class SignupView extends BaseView {
  showError(String msg); //called when the is an error to display
  showSuccess(String msg); //message displayed when login is successful
  gotoScreen(String goto);
}

abstract class HomeView extends BaseView {
  onError({required String errorMsg});
  onSuccess({required String msg});

  goto({required String screen});
}

abstract class BaseLoginViewModel {
  sendSocialCredential({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    required String signupType,
    required String firebaseToken,
  });
  appleSignIn();
  facebookSignIn();
  googleSignIn();
  faceIdOrFingerSignIn();
  Future doLogin({
    required String userEmail,
    required String userPass,
    required String type,
  });
  setLoading(bool loading);
  initialize({required LoginView loginView});
}

abstract class BaseSignupViewModel extends HomeView {
  initialize({required HomeView homeView});
}

abstract class LoginView extends BaseView {
  showError(String msg); //called when the is an error to display
  showSuccess(String msg); //message displayed when login is successful
  gotoScreen(String goto, String routeType);
}

/// Shared by every screen backed by the app-wide `HomeViewModel` — the
/// dashboard shell, the Home tab, the category results, the tasker profile
/// and the booking confirmation. The view model keeps a stack of attached
/// views and talks to whichever screen is on top.
abstract class HomeScreenView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

/// Shared by the two steps of the password reset flow — asking for the code
/// and redeeming it — which run over one `ForgotPasswordViewModel`.
abstract class ForgotPasswordView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

abstract class TaskerView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

/// Shared by the two steps of the booking flow (schedule and cost estimate),
/// which run over one `BookingViewModel`.
abstract class BookingView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}

abstract class TaskerChatView extends BaseView {
  showError(String msg);
}

abstract class LocationPickerView extends BaseView {
  showError(String msg);
}

/// A task's details screen, backed by its own `TaskDetailsViewModel`.
abstract class TaskDetailsView extends BaseView {
  showError(String msg);
  showSuccess(String msg);
}
