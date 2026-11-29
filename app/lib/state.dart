import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/repository.dart';
import 'data/password_hasher.dart';
import 'core/email_validation.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppState extends ChangeNotifier {
  AppState(this.repo);
  final LocalRepository repo;
  String language = 'id';
  String? role;
  String? email;
  String? fullName;
  StreamSubscription<AuthState>? _authSubscription;
  bool get isCloud => repo is CloudRepository;
  void _clearAccount() { role=null; email=null; fullName=null; notifyListeners(); }
  void _applyAccount(Map<String,Object?> account) {
    role=account['role'] as String; email=account['email'] as String; fullName=account['name'] as String;
    notifyListeners();
  }

  bool get isEnglish => language == 'en';
  bool get isAdmin => role == 'admin';
  String l(String id, String en) => isEnglish ? en : id;

  Future<void> initialize() async {
    await repo.init();
    final prefs = SharedPreferencesAsync();
    language = await prefs.getString('mc_language') ?? 'id';
    final cloud=repo;
    if(cloud is CloudRepository) {
      _authSubscription=cloud.client.auth.onAuthStateChange.listen((event) {
        if(event.event==AuthChangeEvent.signedOut) _clearAccount();
      },onError:(Object _) { /* Network errors do not grant access. */ });
      final account=await cloud.account();
      if(account!=null && !(account['role']=='user' && EmailValidation.reserved(account['email'] as String))) {
        _applyAccount(account);
      } else if(cloud.client.auth.currentSession!=null) {
        await cloud.signOutCloud();
      }
    }
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    if (!['id','en'].contains(code)) return;
    language = code;
    await SharedPreferencesAsync().setString('mc_language', code);
    notifyListeners();
  }

  Future<String?> signIn(String selectedRole, String enteredEmail, String enteredPassword) async {
    final normalized = EmailValidation.normalize(enteredEmail);
    final invalid = l('Email atau kata sandi tidak sesuai.', 'Email or password is incorrect.');
    if (!EmailValidation.validSyntax(normalized) || enteredPassword.isEmpty ||
        enteredPassword.length > 128) return invalid;
    if(selectedRole!='admin' && selectedRole!='user') return invalid;
    if(selectedRole=='admin' && normalized!=(isCloud?'admin@mentalcare.co.id':EmailValidation.adminEmail)) return invalid;
    if(selectedRole=='user' && EmailValidation.reserved(normalized)) return invalid;
    final cloud=repo;
    if(cloud is CloudRepository) {
      try {
        final account=await cloud.signInCloud(selectedRole,normalized,enteredPassword);
        if(account==null)return invalid;
        _applyAccount(account);
        return null;
      } on AuthException catch(e) {
        if(e.code=='email_not_confirmed') return l('Verifikasi email terlebih dahulu melalui tautan konfirmasi.','Confirm your email before signing in.');
        return invalid;
      } catch (_) {
        try { await cloud.signOutCloud(); } catch (_) {}
        return l('Koneksi gagal. Silakan coba kembali.','Connection failed. Please retry.');
      }
    }
    String? nextName;
    if (selectedRole == 'admin') {
      if (normalized != EmailValidation.adminEmail) return invalid;
      // Local academic demo only: this verifier is not a server authorization boundary.
      final valid = await const PasswordHasher().verify(enteredPassword,
        'bWVudGFsY2FyZS1hZG1pbi12Mi1sb2NhbA==',
        'vE1DcHagHbSYm8EmWpV2tyCLPnhjI/Uaw/Ef/bxbPb0=');
      if (!valid) return invalid;
      nextName = 'Admin MentalCare';
    } else if (selectedRole == 'user') {
      if (EmailValidation.reserved(normalized)) return invalid;
      final account = await repo.authenticateUser(normalized, enteredPassword);
      if (account == null) return invalid;
      nextName = account['name'] as String;
    } else {
      return invalid;
    }
    final prefs = SharedPreferencesAsync();
    final savedName = await prefs.getString('mc_name_$normalized');
    role = selectedRole;
    email = normalized;
    fullName = savedName ?? nextName;
    notifyListeners();
    return null;
  }

  Future<String?> registerUser(String fullName, String email, String password) async {
    final normalized = EmailValidation.normalize(email);
    if (!EmailValidation.allowedRegistration(normalized)) {
      return l('Gunakan alamat email pribadi atau institusi yang valid.',
        'Use a valid personal or institutional email address.');
    }
    if (fullName.trim().length < 3 || fullName.trim().length > 80 ||
        password.length < 8 || password.length > 128) {
      return l('Periksa nama dan kata sandi.', 'Check your name and password.');
    }
    try {
      if (!await EmailValidation.hasMailDomain(normalized)) {
        return l('Domain email tidak menerima email. Periksa kembali alamat Anda.',
          'The email domain does not accept mail. Check your address.');
      }
    } catch (_) {
      return l('Domain email belum dapat diperiksa. Periksa koneksi dan coba kembali.',
        'Email domain verification is unavailable. Check your connection and try again.');
    }
    try {
      await repo.registerUser(fullName, normalized, password);
      return null;
    } on AuthException catch(e) {
      if(e.code=='over_email_send_rate_limit'||e.code=='over_request_rate_limit') {
        return l('Pengiriman email dibatasi. Silakan coba kembali nanti.','Email sending is rate limited. Try again later.');
      }
      return l('Pendaftaran belum berhasil. Periksa email dan coba kembali.','Registration failed. Check your email and retry.');
    } on AccountAlreadyExistsException {
      return l('Email sudah terdaftar. Silakan masuk.',
        'Email already exists. Please sign in.');
    }
  }

  Future<void> updateFullName(String name) async {
    final currentEmail = email;
    if (currentEmail == null || name.trim().isEmpty) return;
    if (isCloud || role == 'user') await repo.updateUserName(currentEmail, name);
    final prefs = SharedPreferencesAsync();
    await prefs.setString('mc_name_$currentEmail', name.trim());
    fullName = name.trim();
    notifyListeners();
  }

  Future<void> signOut() async {
    final cloud=repo;
    if(cloud is CloudRepository) await cloud.signOutCloud();
    _clearAccount();
  }

  @override void dispose() { _authSubscription?.cancel(); super.dispose(); }

  void changed() => notifyListeners();
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan');
    return scope!.notifier!;
  }
}
