import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:teatapp/Model/Result_player.dart';

dynamic database;

Future<void> insertResultData(Result_player_model playerObj) async {
  Database localdb = await database;
  localdb.update(
    "Result",
    playerObj.resultMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<Map>> getResult() async {
  Database localdb = await database;
  return await localdb.query("Result");
}

void updateResult(Result_player_model playerObj) async {
  Database db = await database;
  db.update(
    "Result",
    playerObj.resultMap(),
    where: "player_id=?",
    whereArgs: [playerObj.playerId],
  );
}

void deleteResult(int playerId) async {
  Database db = await database;
  db.delete("Result", where: "player_id=?", whereArgs: [playerId]);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  database = openDatabase(
    join(await getDatabasesPath(), "ResultDB.db"),
    version: 1,
    onCreate: (db, version) {
      db.execute("""
      create table Result{
            player_id int primary key,
            pose_score text,
            left_elbo_angle text,
            left_wrist_velocity text,
            right_knee_angle text,
            risk_score text,
            arm_straightness text,
            depth_achieved text,
            elbow_angle text,
            max_elbo_angle text,
            max_knee_angle text,
            min_elbo_angle text,
            min_knee_angle text,
            peak_wrist_velocity text,
      }
""");
    },
  );
}
