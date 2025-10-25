import 'package:flutter/cupertino.dart';

class Coach_model {
  String? id;
  String? name;
  String? dob;
  String? gender;
  String? mobile_no;
  String? email;
  String? password;
  String? expetize;

  Coach_model({
    this.name,
    this.dob,
    this.email,
    this.gender,
    this.id,
    this.mobile_no,
    this.password,
    this.expetize,
  });

  Map<String, dynamic> Coach_map() {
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
