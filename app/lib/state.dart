import 'dart:typed_data';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/cloud_config.dart';
import 'data/repository.dart';
import 'data/password_hasher.dart';
import 'core/email_validation.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppState extends ChangeNotifier {
  AppState(this.repo,{this.emailAction, String? emailToken}):_emailToken=emailToken;
  String? emailAction;
  String? _emailToken;
  bool emailVerifiedSuccess=false;
  bool passwordChangedSuccess=false;
  final LocalRepository repo;
  String language = 'id';
  String? role;
  String? email;
  String? fullName;
  Uint8List? avatar;
  int _avatarGeneration=0;
  bool pendingPasswordReset = false;
  DateTime? _lastResendAt;
  DateTime? _lastResetAt;
  static const resendCooldown = Duration(seconds: 60);
  StreamSubscription<AuthState>? _authSubscription;
  bool get isCloud => repo is CloudRepository;
  void _clearAccount() { role=null; email=null; fullName=null; avatar=null; _avatarGeneration++; notifyListeners(); }
  void _applyAccount(Map<String,Object?> account) {
    role=account['role'] as String; email=account['email'] as String; fullName=account['name'] as String;
    avatar=null;
    unawaited(_loadAvatar());
    notifyListeners();
  }

  int _remainingCooldown(DateTime? last) {
    if (last == null) return 0;
    final left = resendCooldown.inSeconds - DateTime.now().difference(last).inSeconds;
    return left > 0 ? left : 0;
  }
  int get resendCooldownSeconds => _remainingCooldown(_lastResendAt);
  int get resetCooldownSeconds => _remainingCooldown(_lastResetAt);

  bool get isEnglish => language == 'en';
  bool get isAdmin => role == 'admin';
  String l(String id, String en) => isEnglish ? en : id;

  Future<void> initialize() async {
    await repo.init();
    final prefs = SharedPreferencesAsync();
    final savedLanguage = await prefs.getString('mc_language');
    language = savedLanguage == 'en' ? 'en' : 'id';
    final cloud=repo;
    if(cloud is CloudRepository) {
      _authSubscription=cloud.client.auth.onAuthStateChange.listen((event) {
        if(event.event==AuthChangeEvent.signedOut) {
          pendingPasswordReset=false;
          _clearAccount();
        } else if(event.event==AuthChangeEvent.passwordRecovery) {
          pendingPasswordReset=true;
          notifyListeners();
        }
      },onError:(Object _) { /* Network errors do not grant access. */ });
      // Custom links are verified explicitly; never restore an unrelated session on this screen.
      if(emailAction!=null){notifyListeners();return;}
      final recoveryUser=await prefs.getString('mc_recovery_user');
      if(recoveryUser!=null && cloud.client.auth.currentUser?.id==recoveryUser && cloud.client.auth.currentSession!=null){pendingPasswordReset=true;notifyListeners();return;}
      final account=await cloud.account();
      if(account!=null && !(account['role']=='user' && EmailValidation.reserved(account['email'] as String))) {
        _applyAccount(account);
      } else if(cloud.client.auth.currentSession!=null) {
        await cloud.signOutCloud();
      }
    }
    notifyListeners();
  }

  Future<String?> verifyEmailAction() async {
    final cloud=repo;
    final action=emailAction, token=_emailToken;
    if(cloud is! CloudRepository || token==null || token.isEmpty || !['verify','recovery'].contains(action)){
      return l('Tautan tidak valid. Minta email baru.','Invalid link. Request a new email.');
    }
    try{
      if(cloud.client.auth.currentSession!=null) await cloud.signOutCloud();
      final result=await cloud.client.auth.verifyOTP(tokenHash:token,
        type:action=='recovery'?OtpType.recovery:OtpType.email);
      if(result.session==null || result.user==null) throw StateError('Missing verified session');
      _emailToken=null;
      if(action=='recovery'){
        await SharedPreferencesAsync().setString('mc_recovery_user',result.user!.id);
        pendingPasswordReset=true;
      }else{
        if(result.user!.emailConfirmedAt==null) throw StateError('Email not verified');
        await cloud.signOutCloud();
        emailVerifiedSuccess=true;
      }
      emailAction=null;
      notifyListeners();
      return null;
    } on AuthException {
      return l('Tautan tidak valid atau sudah digunakan. Minta email baru.','Link is invalid or already used. Request a new email.');
    } catch (_) {
      return l('Tautan belum dapat diproses. Coba kembali.','Could not process this link. Try again.');
    }
  }

  Future<void> leaveEmailAction() async {
    _emailToken=null;
    emailAction=null;
    emailVerifiedSuccess=false;
    passwordChangedSuccess=false;
    pendingPasswordReset=false;
    final cloud=repo;
    if(cloud is CloudRepository && cloud.client.auth.currentSession!=null) await cloud.signOutCloud();
    await SharedPreferencesAsync().remove('mc_recovery_user');
    _clearAccount();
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
    if (CloudConfig.enabled) return invalid;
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
    avatar=null;
    unawaited(_loadAvatar());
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

  Future<void> _loadAvatar() async {
    final currentEmail=email;
    if(currentEmail==null)return;
    final generation=++_avatarGeneration;
    try {
      final cloud=repo;
      Uint8List? bytes;
      if(cloud is CloudRepository) {
        final uid=cloud.client.auth.currentUser?.id;
        if(uid==null)return;
        bytes=await cloud.client.storage.from('mentalcare-avatars').download('$uid/avatar.png');
      } else {
        final encoded=await SharedPreferencesAsync().getString('mc_avatar_$currentEmail');
        if(encoded!=null)bytes=base64Decode(encoded);
      }
      if(generation==_avatarGeneration&&email==currentEmail){avatar=bytes;notifyListeners();}
    } catch (_) { /* A missing picture does not prevent sign-in. */ }
  }

  Future<void> updateAvatar(Uint8List source) async {
    final currentEmail=email;
    if(currentEmail==null||source.isEmpty||source.length>15*1024*1024)throw ArgumentError('Foto tidak valid.');
    final generation=++_avatarGeneration;
    final codec=await ui.instantiateImageCodec(source,targetWidth:512,targetHeight:512,allowUpscaling:false);
    Uint8List bytes;
    try {
      final frame=await codec.getNextFrame();
      try {
        final png=await frame.image.toByteData(format:ui.ImageByteFormat.png);
        if(png==null)throw StateError('Foto tidak dapat diproses.');
        bytes=png.buffer.asUint8List(png.offsetInBytes,png.lengthInBytes);
      } finally {frame.image.dispose();}
    } finally {codec.dispose();}
    if(bytes.length>2*1024*1024)throw StateError('Ukuran foto maksimal 2 MB.');
    if(email!=currentEmail||generation!=_avatarGeneration)throw StateError('Sesi akun berubah.');
    final cloud=repo;
    if(cloud is CloudRepository) {
      final uid=cloud.client.auth.currentUser?.id;
      if(uid==null)throw StateError('Silakan masuk kembali.');
      await cloud.client.storage.from('mentalcare-avatars').uploadBinary('$uid/avatar.png',bytes,fileOptions:const FileOptions(contentType:'image/png',upsert:true,cacheControl:'0'));
    } else {
      await SharedPreferencesAsync().setString('mc_avatar_$currentEmail',base64Encode(bytes));
    }
    if(email==currentEmail&&generation==_avatarGeneration){avatar=bytes;notifyListeners();}
  }

  Future<void> updateFullName(String name) async {
    final currentEmail = email;
    if (currentEmail == null || name.trim().length < 3 || name.trim().length > 80) throw ArgumentError('Nama atau sesi akun tidak valid.');
    if (isCloud || role == 'user') await repo.updateUserName(currentEmail, name);
    if(!isCloud)await SharedPreferencesAsync().setString('mc_name_$currentEmail',name.trim());
    if(email!=currentEmail)throw StateError('Sesi akun berubah.');
    fullName = name.trim();
    notifyListeners();
  }

  Future<String?> resendVerification(String enteredEmail) async {
    final cloud = repo;
    if (cloud is! CloudRepository) return l('Fitur ini memerlukan koneksi ke layanan akun.','This feature requires a connection to the account service.');
    final normalized = EmailValidation.normalize(enteredEmail);
    if (!EmailValidation.allowedRegistration(normalized)) {
      return l('Masukkan alamat email pengguna yang valid.',
        'Enter a valid user email address.');
    }
    final wait = resendCooldownSeconds;
    if (wait > 0) {
      return l('Tunggu $wait detik sebelum mengirim ulang email verifikasi.',
        'Wait $wait seconds before resending the verification email.');
    }
    try {
      await cloud.resendVerification(normalized);
      _lastResendAt = DateTime.now();
      return null;
    } on AuthException catch (e) {
      if (e.code == 'over_email_send_rate_limit' || e.code == 'over_request_rate_limit') {
        return l('Pengiriman email dibatasi. Silakan coba kembali nanti.',
          'Email sending is rate limited. Try again later.');
      }
      return l('Gagal mengirim ulang email verifikasi. Coba kembali.',
        'Could not resend verification email. Please retry.');
    } catch (_) {
      return l('Koneksi gagal. Silakan coba kembali.', 'Connection failed. Please retry.');
    }
  }

  Future<String?> requestPasswordReset(String enteredEmail) async {
    final cloud = repo;
    if (cloud is! CloudRepository) return l('Fitur ini memerlukan koneksi ke layanan akun.','This feature requires a connection to the account service.');
    final normalized = EmailValidation.normalize(enteredEmail);
    if (!EmailValidation.allowedRegistration(normalized)) {
      return l('Masukkan alamat email pengguna yang valid.',
        'Enter a valid user email address.');
    }
    final wait = resetCooldownSeconds;
    if (wait > 0) {
      return l('Tunggu $wait detik sebelum meminta pengaturan ulang kata sandi.',
        'Wait $wait seconds before requesting another password reset.');
    }
    try {
      await cloud.requestPasswordReset(normalized);
      _lastResetAt = DateTime.now();
      return null;
    } on AuthException catch (e) {
      if (e.code == 'over_email_send_rate_limit' || e.code == 'over_request_rate_limit') {
        return l('Pengiriman email dibatasi. Silakan coba kembali nanti.',
          'Email sending is rate limited. Try again later.');
      }
      return l('Gagal mengirim email pengaturan ulang kata sandi.',
        'Could not send password reset email.');
    } catch (_) {
      return l('Koneksi gagal. Silakan coba kembali.', 'Connection failed. Please retry.');
    }
  }

  Future<String?> completePasswordReset(String newPassword) async {
    final cloud = repo;
    if (cloud is! CloudRepository) return l('Fitur ini memerlukan koneksi ke layanan akun.','This feature requires a connection to the account service.');
    if (!pendingPasswordReset || cloud.client.auth.currentSession==null) return l('Sesi pemulihan tidak valid. Minta tautan baru.','Invalid recovery session. Request a new link.');
    if (newPassword.length < 8 || newPassword.length > 128) {
      return l('Gunakan 8–128 karakter.', 'Use 8–128 characters.');
    }
    try {
      await cloud.updatePassword(newPassword);
      await SharedPreferencesAsync().remove('mc_recovery_user');
      await cloud.signOutCloud();
      pendingPasswordReset = false;
      passwordChangedSuccess=true;
      _clearAccount();
      return null;
    } on AuthException {
      return l('Tautan tidak valid atau sudah kedaluwarsa. Minta tautan baru.',
        'Link is invalid or expired. Request a new one.');
    } catch (_) {
      return l('Gagal memperbarui kata sandi. Coba kembali.',
        'Could not update password. Please retry.');
    }
  }

  Future<void> signOut() async {
    final cloud=repo;
    if(cloud is CloudRepository) await cloud.signOutCloud();
    _clearAccount();
  }

  @override void dispose() { _avatarGeneration++; _authSubscription?.cancel(); super.dispose(); }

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
