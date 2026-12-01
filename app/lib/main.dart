import 'package:flutter/foundation.dart';
import 'data/database_platform_native.dart'
  if (dart.library.js_interop) 'data/database_platform_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/cloud_config.dart';
import 'core/email_callback_stub.dart' if (dart.library.html) 'core/email_callback_web.dart';
import 'core/ui.dart';
import 'data/repository.dart';
import 'screens/auth.dart';
import 'screens/user_shell.dart';
import 'screens/admin.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final callback=readEmailCallback();
  // sqflite's built-in MethodChannel implementation is for Android/iOS.
  // Use its desktop FFI database factory on Windows and Linux.
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: MC.background,
    systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }
  try {
    if (!CloudConfig.enabled) await initializeDatabasePlatform();
    if (CloudConfig.enabled) {
      await Supabase.initialize(url: CloudConfig.url, publishableKey: CloudConfig.publishableKey);
    }
    final state = AppState(CloudConfig.enabled ? CloudRepository.instance : LocalRepository.instance,
      emailAction: callback['action'], emailToken: callback['token']);
    await state.initialize();
    runApp(MentalCareApp(state: state));
  } catch (error) {
    runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: MC.theme,
      home: Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24),
        child: const Text('MentalCare tidak dapat dimulai. Periksa koneksi dan muat ulang aplikasi.', textAlign: TextAlign.center))))));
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
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      builder: (context, child) => LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth <= 1200) return child!;
        return ColoredBox(color: MC.background, child: Center(child: SizedBox(
          width: 1200, height: constraints.maxHeight, child: child!)));
      }),
      initialRoute: '/',
      home: AnimatedBuilder(animation: state,
        builder: (context, _) {
          if (state.emailAction!=null) return EmailActionPage(key:ValueKey(state.emailAction));
          if (state.pendingPasswordReset) return const ResetPasswordPage();
          if (state.emailVerifiedSuccess || state.passwordChangedSuccess) return AuthSuccessPage(passwordChanged:state.passwordChangedSuccess);
          if (state.role == 'user') return const UserShell();
          if (state.role == 'admin') return const AdminShell();
          return const RoleSelectPage();
        },
      ),
    ),
  );
}
