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

// void updateResult(Result_player_model playerObj) async {
//   Database db = await database;
//   db.update("Result", playerObj.resultMap(),where: "")
// }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  database = openDatabase(
    join(await getDatabasesPath(), "ResultDB.db"),
    version: 1,
    onCreate: (db, version) {
      db.execute("""
      create table Result{
        
      }
""");
    },
  );
}
