import 'package:shared_preferences/shared_preferences.dart';

class PlayerLogin {
  String email = "";
  String password = "";
  bool isUserLoggedIn = false;

  void setSharedPrefData(Map<String, dynamic> obj) async {
    SharedPreferences sharedPreferencesObj =
        await SharedPreferences.getInstance();

    await sharedPreferencesObj.setString("email", obj['email']);
    await sharedPreferencesObj.setString("password", obj['password']);
    await sharedPreferencesObj.setBool("isUseroggedIn", obj['loginFlag']);
  }

  Future<void> getSharedPrefData() async {
    SharedPreferences sharedPrefernecesObj =
        await SharedPreferences.getInstance();

    email = sharedPrefernecesObj.getString("email") ?? "";
    password = sharedPrefernecesObj.getString("password") ?? "";
    isUserLoggedIn = sharedPrefernecesObj.getBool("isUserLoggedIn") ?? false;
  }
}
