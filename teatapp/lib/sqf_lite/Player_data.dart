import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:teatapp/Model/Player_model.dart';
import 'package:teatapp/Model/Result_player.dart';

dynamic database;

Future<void> insertPlayerData(Player_model playerObj) async {
  Database localdb = await database;
  await localdb.insert(
    "Player",
    playerObj.player_map(),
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
    playerObj.player_map(),
    where: "id=?",
    whereArgs: [playerObj.id],
  );
}

void deleteResult(int playerId) async {
  Database db = await database;
  db.delete("Player", where: "id=?", whereArgs: [playerId]);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  database = openDatabase(
    join(await getDatabasesPath(), "{PlayerDB.db"),
    version: 1,
    onCreate: (db, version) {
      db.execute("""
      create table Player{
            id int primary key,
            Name text,
            Date Of Birth date,
            Gender text,
            Mobile Number text,
            Email text,
            password text
      }
""");
    },
  );
}
