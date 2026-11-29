import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/repository.dart';

class AppState extends ChangeNotifier {
  AppState(this.repo);
  final LocalRepository repo;
  String language = 'id';
  String? role;
  String? email;
  String? fullName;

  bool get isEnglish => language == 'en';
  bool get isAdmin => role == 'admin';
  String l(String id, String en) => isEnglish ? en : id;

  Future<void> initialize() async {
    await repo.init();
    final prefs = SharedPreferencesAsync();
    language = await prefs.getString('mc_language') ?? 'id';
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    if (!['id','en'].contains(code)) return;
    language = code;
    await SharedPreferencesAsync().setString('mc_language', code);
    notifyListeners();
  }

  /// Akun Admin contoh tetap dibatasi; pendaftaran hanya untuk Pengguna.
  Future<String?> signIn(String selectedRole, String enteredEmail, String enteredPassword) async {
    final normalized = enteredEmail.trim().toLowerCase();
    const samplePassword = 'MentalCare123!';
    if (selectedRole == 'admin') {
      if (normalized != 'admin@mentalcare.co.id' || enteredPassword != samplePassword) {
        return l('Email atau sandi Admin tidak sesuai.', 'Admin email or password is incorrect.');
      }
      role = 'admin';
      email = 'Admin@mentalcare.co.id';
      fullName = 'Admin MentalCare';
    } else if (selectedRole == 'user') {
      if (normalized == 'mentalcare@gmail.com' && enteredPassword == samplePassword) {
        role = 'user';
        email = 'mentalcare@gmail.com';
        fullName = 'Pengguna MentalCare';
      } else {
        final account = await repo.authenticateUser(normalized, enteredPassword);
        if (account == null) {
          return l('Email atau kata sandi tidak sesuai.', 'Email or password is incorrect.');
        }
        role = 'user';
        email = account['email'] as String;
        fullName = account['name'] as String;
      }
    } else {
      return l('Jenis akun tidak sesuai.', 'Invalid account type.');
    }
    final prefs = SharedPreferencesAsync();
    fullName = await prefs.getString('mc_name_$email') ?? fullName;
    notifyListeners();
    return null;
  }

  Future<String?> registerUser(String fullName, String email, String password) async {
    try {
      await repo.registerUser(fullName, email, password);
      return null;
    } on AccountAlreadyExistsException {
      return l('Email sudah terdaftar. Silakan masuk.',
        'Email already exists. Please sign in.');
    }
  }

  Future<void> updateFullName(String name) async {
    final currentEmail = email;
    if (currentEmail == null || name.trim().isEmpty) return;
    if (role == 'user') await repo.updateUserName(currentEmail, name);
    final prefs = SharedPreferencesAsync();
    await prefs.setString('mc_name_$currentEmail', name.trim());
    fullName = name.trim();
    notifyListeners();
  }

  void signOut() { role = null; email = null; fullName = null; notifyListeners(); }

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
