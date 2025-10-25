class Player_model {
  String id;
  String name;
  String dob;
  String gender;
  String mobile_no;
  String email;
  String password;

  Player_model({
    required this.name,
    required this.dob,
    required this.email,
    required this.gender,
    required this.id,
    required this.mobile_no,
    required this.password,
  });

  Map<String, dynamic> player_map() {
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
