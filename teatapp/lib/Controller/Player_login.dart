import 'package:shared_preferences/shared_preferences.dart';

class PlayerLogin {
  String email = "";
  String userId = "";
  bool isUserLoggedIn = false;
  String login = "";

  void setSharedPrefData(Map<String, dynamic> obj) async {
    SharedPreferences sharedPreferencesObj =
        await SharedPreferences.getInstance();

    await sharedPreferencesObj.setString("email", obj['email']);
    await sharedPreferencesObj.setString("userId", obj['userId']);
    await sharedPreferencesObj.setBool("isUserLoggedIn", obj['loginFlag']);
    await sharedPreferencesObj.setString("login", obj['login']);
  }

  Future<void> getSharedPrefData() async {
    SharedPreferences sharedPrefernecesObj =
        await SharedPreferences.getInstance();

    email = sharedPrefernecesObj.getString("email") ?? "";
    userId = sharedPrefernecesObj.getString("userId") ?? "";
    isUserLoggedIn = sharedPrefernecesObj.getBool("isUserLoggedIn") ?? false;
    userId = sharedPrefernecesObj.getString("login") ?? "";
  }
}
