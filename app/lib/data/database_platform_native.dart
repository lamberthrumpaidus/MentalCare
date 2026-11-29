import 'dart:io' show Platform;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
import 'package:path_provider/path_provider.dart';

Future<void> initializeDatabasePlatform() async {
  if (Platform.isWindows || Platform.isLinux) {
    ffi.sqfliteFfiInit();
    sqflite.databaseFactory = ffi.databaseFactoryFfi;
  }
}
Future<String> mentalCareDatabasePath() async {
  final directory = await getApplicationDocumentsDirectory();
  return '${directory.path}/mentalcare.db';
}
