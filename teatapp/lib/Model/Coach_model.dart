import 'package:flutter/cupertino.dart';

class Coach_model {
  String? _id;
  String? _name;
  String? _dob;
  String? _gender;
  String? _mobile_no;
  String? _email;
  String? _password;
  String? _expetize;

  String? get expetize => _expetize;

  set expetize(String? value) {
    _expetize = value;
  }

  String? get id => _id;

  set id(String? value) {
    _id = value;
  }

  String? get name => _name;

  set name(String? value) {
    _name = value;
  }

  String? get dob => _dob;

  set dob(String? value) {
    _dob = value;
  }

  String? get gender => _gender;

  set gender(String? value) {
    _gender = value;
  }

  String? get mobile_no => _mobile_no;

  set mobile_no(String? value) {
    _mobile_no = value;
  }

  String? get email => _email;

  set email(String? value) {
    _email = value;
  }

  String? get password => _password;

  set password(String? value) {
    _password = value;
  }

  Map<String, dynamic> player() {
    return {
      "id": id,
      "name": name,
      "dob": dob,
      "gender": gender,
      "mobile_no": mobile_no,
      "email": email,
      "password": password,
    };
  }
}
