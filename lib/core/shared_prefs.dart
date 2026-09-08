import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';


class SharedPrefs {
 
    String loginResponseKey  = 'login_response_data';
    String firebaseTokenKey  = 'firebase_token';
    String adminIdKey        = 'admin_id';
    String userIdKey         = 'user_id';

    String accessCodeKey     = 'access_code';
    String userNameKey       = 'user_name';
    String userEmailKey      = 'user_email';
    String userSignInKey      = 'user_sign_in';
    String userPasswordKey   = 'user_password';

    String isLogoutOKKey     = 'is_logout';
    String isModeKey     = 'isMode';
    String langCode     = 'LangCode';
    String countryCode  = 'CountryCode';
    String jwtTokenKey  = 'Jwt token';
    String roleID = 'Role Id';
    String serviceLocationKey = 'service_location';





    Future<void> saveLanguageCode(String email)async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(langCode, email);
    }

    Future getLangCode() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(langCode);
    }

    Future<void> saveCountryCode(String email)async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(countryCode, email);
    }

    Future getCountryCode() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(countryCode);
    }


    Future<void> saveJWTToken({required String jwtToken})async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(jwtTokenKey, jwtToken);
    }

    Future getJWTToken() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(jwtTokenKey);
    }

    Future<void> saveMode({required bool isOK})async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool(isModeKey, isOK);
    }

    Future<bool?> getMode() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(isModeKey);
    }

    Future<void> isLogoutOk({required bool isOK})async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool(isLogoutOKKey, isOK);
    }

    Future<bool?> getLogoutOk() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(isLogoutOKKey);
    }



    Future<void> saveEmail(String email)async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(userEmailKey, email);
    }

    Future getEmail() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(userEmailKey);
    }

    Future<void> savePassword({required String password})async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(userPasswordKey, password);

    }

    Future getPassword() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(userPasswordKey);
    }

    Future<void> saveAccessCode(String code)async{
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(accessCodeKey, code);

  }

    Future getAccessCode() async{
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessCodeKey);
  }

  
    Future<void> saveUserID(String id)async{
    log("id.....$id", name: "saveUserID | SharedPref");
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(userIdKey, id);

  }

    Future getUserID() async{
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userIdKey);
  }

    Future<void> saveAdminID(String id)async{
    log("id.....$id", name: "saveAdminID | SharedPref");

    final prefs = await SharedPreferences.getInstance();
    prefs.setString(adminIdKey, id);

  }



    Future<void> saveFirebaseToken(String token)async{
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(firebaseTokenKey, token);

  }

    Future getFirebaseToken() async{
    final prefs = await SharedPreferences.getInstance();
    return prefs.get(firebaseTokenKey);
  }

    /// The account cached by the last successful login, or null when nobody is
    /// signed in — a guest never wrote one, and force-unwrapping that absent
    /// string used to throw instead of answering "no user".
    Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? stored = prefs.getString(loginResponseKey);
    if (stored == null || stored.isEmpty) return null;
    try {
      final decoded = json.decode(stored);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (e) {
      log("$e", name: "getUser | SharedPref");
      return null;
    }
  }

    Future<void> saveUser(dynamic value) async {
      log(' this is user details $value');
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(loginResponseKey, json.encode(value));
  }

    Future getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userNameKey);
  }

    Future<void> saveUserName(dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(userNameKey, json.encode(value));
  }

    Future getRoleID() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(roleID);
    }

    Future<void> saveRoleID(dynamic value) async {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(roleID, json.encode(value));
    }



    Future<void> deleteUserInstance() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove(loginResponseKey);
  }

    Future<bool> isUserSignedIn() async => await getUser() != null;


    Future<void> saveUserSignInName({required String signInUser})async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(userSignInKey, signInUser);
    }

    Future getSignInName() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(userSignInKey);
    }

    /// The service location the user picked on first launch. Its presence is
    /// what stops the picker from opening again on every app start.
    Future<void> saveServiceLocation(String encodedLocation)async{
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(serviceLocationKey, encodedLocation);
    }

    Future<String?> getServiceLocation() async{
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(serviceLocationKey);
    }

    Future<void> clearServiceLocation() async{
      final prefs = await SharedPreferences.getInstance();
      prefs.remove(serviceLocationKey);
    }

    Future<void> clearSharedPreData()async{
    SharedPreferences sharedPreferences =  await SharedPreferences.getInstance();



    sharedPreferences.clear();

    SharedPrefs _sharedPrefsB = SharedPrefs();


    _sharedPrefsB.isLogoutOk(isOK: true);

    }

}
