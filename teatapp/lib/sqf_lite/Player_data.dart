import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:teatapp/Model/Player_model.dart';
import 'package:teatapp/Model/Result_player.dart';

dynamic database;

Future<void> insertPlayerData(playerObj) async {
  Database localdb = await database;
  localdb.update(
    "Player",
    playerObj.resultMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<Map>> getResult() async {
  Database localdb = await database;
  return await localdb.query("Player");
}

void updateResult(Player_model playerObj) async {
  Database db = await database;
  db.update(
    "Player",
    playerObj.player(),
    where: "player_id=?",
    whereArgs: [playerObj.id],
  );
}

void deleteResult(int playerId) async {
  Database db = await database;
  db.delete("Player", where: "player_id=?", whereArgs: [playerId]);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  database = openDatabase(
    join(await getDatabasesPath(), "{PlayerDB.db"),
    version: 1,
    onCreate: (db, version) {
      db.execute("""
      create table Player{
            player_id int primary key,
            player_name text,
            player_dob date,
            player_gender,
            player_mobile,
            player_email,
            player_password
      }
""");
    },
  );
}
