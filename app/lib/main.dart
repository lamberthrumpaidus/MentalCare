import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
import 'package:flutter/services.dart';
import 'core/ui.dart';
import 'data/repository.dart';
import 'screens/auth.dart';
import 'screens/user_shell.dart';
import 'screens/admin.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // sqflite's built-in MethodChannel implementation is for Android/iOS.
  // Use its desktop FFI database factory on Windows and Linux.
  if (Platform.isWindows || Platform.isLinux) {
    ffi.sqfliteFfiInit();
    sqflite.databaseFactory = ffi.databaseFactoryFfi;
  }
  if (Platform.isAndroid || Platform.isIOS) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: MC.background,
    systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }
  final state = AppState(LocalRepository.instance);
  await state.initialize();
  runApp(MentalCareApp(state: state));
}

class MentalCareApp extends StatelessWidget {
  const MentalCareApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: 'MentalCare',
      debugShowCheckedModeBanner: false,
      theme: MC.theme,
      home: AnimatedBuilder(animation: state,
        builder: (context, _) {
          if (state.role == 'user') return const UserShell();
          if (state.role == 'admin') return const AdminShell();
          return const RoleSelectPage();
        },
      ),
    ),
  );
}
