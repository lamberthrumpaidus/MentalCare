import 'package:flutter/foundation.dart';
import 'data/database_platform_native.dart'
  if (dart.library.js_interop) 'data/database_platform_web.dart';
import 'package:flutter/material.dart';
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
  await initializeDatabasePlatform();
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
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
  try {
    await state.initialize();
    runApp(MentalCareApp(state: state));
  } catch (error) {
    runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: MC.theme,
      home: Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24),
        child: Text('Penyimpanan lokal tidak dapat dibuka. Aktifkan penyimpanan browser, lalu muat ulang halaman.\\n$error', textAlign: TextAlign.center))))));
  }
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
      builder: (context, child) => LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth <= 640) return child!;
        return ColoredBox(color: MC.background, child: Center(child: SizedBox(
          width: 640, height: constraints.maxHeight, child: child!)));
      }),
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
