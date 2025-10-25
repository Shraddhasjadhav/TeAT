import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:teatapp/Model/Coach_model.dart';
import 'package:teatapp/Model/Player_model.dart';
import 'package:teatapp/Model/Result_player.dart';

dynamic database;

Future<void> insertCoachData(playerObj) async {
  Database localdb = await database;
  localdb.update(
    "Coach",
    playerObj.resultMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<Map>> getResult() async {
  Database localdb = await database;
  return await localdb.query("Coach");
}

void updateResult(Coach_model CoachObj) async {
  Database db = await database;
  db.update(
    "Coach",
    CoachObj.Coach_map(),
    where: "coach_id=?",
    whereArgs: [CoachObj.id],
  );
}

void deleteResult(int CoachId) async {
  Database db = await database;
  db.delete("Coach", where: "coach_id=?", whereArgs: [CoachId]);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  database = openDatabase(
    join(await getDatabasesPath(), "{CoachDB.db"),
    version: 1,
    onCreate: (db, version) {
      db.execute("""
      create table Coach{
            coach_id int primary key,
            coach_name text,
            coach_dob date,
            coach_gender,
            coach_mobile,
            coach_email,
            coach_password,
            coach_expetize
      }
""");
    },
  );
}
