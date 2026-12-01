import 'database_platform_native.dart'
  if (dart.library.js_interop) 'database_platform_web.dart';
import 'package:sqflite/sqflite.dart';
import 'password_hasher.dart';
import '../core/email_validation.dart';
import '../core/counseling_schedule.dart';
import 'dart:convert';
import 'dart:math';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'cloud_config.dart';

part 'cloud_repository.dart';

class LocalRepository {
  LocalRepository._();
  static final instance = LocalRepository._();
  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    _db = await openDatabase(
      await mentalCareDatabasePath(),
      version: 3,
      onCreate: (db, version) async {
        await _createUsersTable(db);
        await db.execute('''CREATE TABLE moods (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT NOT NULL, label TEXT NOT NULL, created_at TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE journals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT NOT NULL, title TEXT NOT NULL, body TEXT NOT NULL, created_at TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE counselors (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL, specialty TEXT NOT NULL, bio TEXT NOT NULL, price INTEGER NOT NULL
        )''');
        await db.execute('''CREATE TABLE seminars (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL, summary TEXT NOT NULL, schedule TEXT NOT NULL, price INTEGER NOT NULL
        )''');
        await db.execute('''CREATE TABLE bookings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT NOT NULL, counselor_id INTEGER NOT NULL, counselor_name TEXT NOT NULL,
          schedule TEXT NOT NULL, amount INTEGER NOT NULL, status TEXT NOT NULL,
          proof_path TEXT, payment_method TEXT NOT NULL DEFAULT 'Transfer Bank', created_at TEXT NOT NULL
        )''');
        await db.execute('''CREATE TABLE seminar_signups (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT NOT NULL, seminar_id INTEGER NOT NULL, seminar_title TEXT NOT NULL,
          created_at TEXT NOT NULL, UNIQUE(email, seminar_id)
        )''');
        await db.execute('''CREATE TABLE stories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT NOT NULL, body TEXT NOT NULL, created_at TEXT NOT NULL
        )''');
        final cons = [
          ['Konselor Maya', 'Manajemen stres dan kecemasan',
            'Pendampingan pengelolaan stres dan keseimbangan aktivitas kuliah.'],
          ['Konselor Raka', 'Relasi dan komunikasi',
            'Dukungan komunikasi sehat, pertemanan, dan penyesuaian sosial.'],
          ['Konselor Nisa', 'Dukungan emosional',
            'Ruang konseling untuk mengenali dan mengelola perasaan.'],
        ];
        for (final row in cons) {
          await db.insert('counselors', {
            'name': row[0], 'specialty': row[1], 'bio': row[2], 'price': 150000,
          });
        }
        final seminars = [
          ['Mengelola Stres Sehari-hari', 'Strategi sederhana untuk tekanan akademik.', 'Sabtu, 10.00'],
          ['Komunikasi dan Hubungan Sehat', 'Membangun relasi yang saling menghargai.', 'Minggu, 13.00'],
          ['Mengenal Emosi Diri', 'Belajar mengenali suasana hati dan kebutuhan diri.', 'Jumat, 16.00'],
        ];
        for (final row in seminars) {
          await db.insert('seminars', {
            'title': row[0], 'summary': row[1], 'schedule': row[2], 'price': 50000,
          });
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createUsersTable(db);
        if (oldVersion < 3) await db.execute("ALTER TABLE bookings ADD COLUMN payment_method TEXT NOT NULL DEFAULT 'Transfer Bank'");
      },
    );
  }

  static Future<void> _createUsersTable(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS user_accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      full_name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE COLLATE NOCASE,
      password_salt TEXT NOT NULL,
      password_hash TEXT NOT NULL,
      created_at TEXT NOT NULL
    )''');
  }

  /// Pendaftaran hanya untuk Pengguna. Admin bukan akun yang bisa didaftarkan.
  Future<void> registerUser(String fullName, String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidation.allowedRegistration(normalizedEmail)) {
      throw ArgumentError('Alamat email tidak valid atau dicadangkan');
    }
    if (fullName.trim().length < 3 || fullName.trim().length > 80 ||
        password.length < 8 || password.length > 128) {
      throw ArgumentError('Data akun tidak valid');
    }
    final existing = await db.query('user_accounts',
      columns: ['id'], where: 'email = ?', whereArgs: [normalizedEmail], limit: 1);
    if (existing.isNotEmpty) throw const AccountAlreadyExistsException();
    final credential = await const PasswordHasher().create(password);
    try {
      await db.insert('user_accounts', {
        'full_name': fullName.trim(),
        'email': normalizedEmail,
        'password_salt': credential.salt,
        'password_hash': credential.hash,
        'created_at': DateTime.now().toIso8601String(),
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const AccountAlreadyExistsException();
      rethrow;
    }
  }

  /// Hanya memeriksa user lokal terdaftar. Tidak pernah menerima akun Admin.
  Future<Map<String, Object?>?> authenticateUser(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidation.validSyntax(normalizedEmail) || EmailValidation.reserved(normalizedEmail)) return null;
    final result = await db.query('user_accounts',
      columns: ['full_name', 'email', 'password_salt', 'password_hash'],
      where: 'email = ?', whereArgs: [normalizedEmail], limit: 1);
    if (result.isEmpty) return null;
    final row = result.first;
    final verified = await const PasswordHasher().verify(
      password, row['password_salt'] as String, row['password_hash'] as String);
    if (!verified) return null;
    return {'name': row['full_name'], 'email': row['email']};
  }

  Database get db {
    final database = _db;
    if (database == null) throw StateError('Database belum diinisialisasi');
    return database;
  }

  Future<List<Map<String, Object?>>> users() => db.query('user_accounts',
    columns: ['id', 'full_name', 'email', 'created_at'], orderBy: 'id DESC');

  Future<void> updateUserName(String email, String name) async {
    await db.update('user_accounts', {'full_name': name.trim()},
      where: 'email = ?', whereArgs: [email]);
  }

  Future<List<Map<String, Object?>>> moods(String email) => db.query('moods',
    where: 'email = ?', whereArgs: [email], orderBy: 'id DESC');
  Future<void> saveMood(String email, String label) async {
    await db.insert('moods', {'email':email, 'label':label, 'created_at':DateTime.now().toIso8601String()});
  }

  Future<void> updateMood(String email,int id,String label) async {
    await db.update('moods',{'label':label},where:'id = ? AND email = ?',whereArgs:[id,email]);
  }
  Future<void> deleteMood(String email,int id) async {
    await db.delete('moods',where:'id = ? AND email = ?',whereArgs:[id,email]);
  }

  Future<List<Map<String, Object?>>> journals(String email) => db.query('journals',
    where: 'email = ?', whereArgs: [email], orderBy: 'id DESC');
  Future<void> saveJournal(String email, String title, String body, {int? id}) async {
    if (id != null) {
      await db.update('journals', {'title': title, 'body': body},
        where:'id = ? AND email = ?', whereArgs:[id, email]);
    } else {
      await db.insert('journals', {'email':email, 'title':title, 'body':body,
        'created_at':DateTime.now().toIso8601String()});
    }
  }
  Future<void> deleteJournal(String email, int id) async {
    await db.delete('journals', where:'id = ? AND email = ?', whereArgs:[id, email]);
  }

  Future<List<Map<String, Object?>>> counselors({bool includeInactive=false}) => db.query('counselors', orderBy:'id');
  Future<void> saveCounselor(String name,String specialty,String bio,int price,{int? id,bool active=true,List<int> availableDays=const [1,2,3,4,5,6,7],int startHour=8,int endHour=21,bool onlineEnabled=true,bool inPersonEnabled=true}) async {
    final values = {'name':name, 'specialty':specialty, 'bio':bio, 'price':price};
    if (id == null) { await db.insert('counselors',values); }
    else { await db.update('counselors',values, where:'id = ?', whereArgs:[id]); }
  }
  Future<void> deleteCounselor(int id) async {
    await db.delete('counselors', where:'id = ?', whereArgs:[id]);
  }

  Future<List<Map<String, Object?>>> seminars() => db.query('seminars', orderBy:'id');
  Future<void> saveSeminar(String title, String summary, String schedule, int price, {int? id}) async {
    final values = {'title':title, 'summary':summary, 'schedule':schedule, 'price':price};
    if (id == null) {await db.insert('seminars',values);}
    else {await db.update('seminars', values, where:'id = ?', whereArgs:[id]);}
  }
  Future<void> deleteSeminar(int id) async {
    await db.delete('seminars', where:'id = ?', whereArgs:[id]);
  }
  Future<List<Map<String, Object?>>> seminarSignups(String email) => db.query('seminar_signups',
    where:'email = ?',whereArgs:[email],orderBy:'id DESC');
  Future<bool> registerSeminar(String email, Map<String, Object?> seminar) async {
    final existing = await db.query('seminar_signups',
      where: 'email = ? AND seminar_id = ?',
      whereArgs: [email, seminar['id']], limit: 1);
    if (existing.isNotEmpty) return false;
    await db.insert('seminar_signups', {
      'email':email, 'seminar_id':seminar['id'], 'seminar_title':seminar['title'],
      'created_at':DateTime.now().toIso8601String(),
    });
    return true;
  }

  Future<List<Map<String, Object?>>> bookings({String? email}) => db.query('bookings',
    where: email == null ? null : 'email = ?',
    whereArgs: email == null ? null : [email], orderBy:'id DESC');
  Future<int> createBooking(String email, Map<String, Object?> counselor, String schedule, {String method = 'Transfer Bank'}) async {
    return db.transaction((tx) async {
      final slot=schedule.split(' • ').take(2).join(' • ');
      if(!counselingSlots(DateTime.now()).contains(slot))throw ArgumentError('Jadwal tidak tersedia.');
      if(!['Transfer Bank','QRIS'].contains(method))throw ArgumentError('Metode pembayaran tidak valid.');
      final existing=await tx.query('bookings',where:"counselor_id = ? AND substr(schedule,1,18) = ? AND status != ?",whereArgs:[counselor['id'],slot,'Dibatalkan'],limit:1);
      if(existing.isNotEmpty)throw StateError('Jadwal sudah terisi.');
      return tx.insert('bookings', {
      'email':email,
      'counselor_id':counselor['id'], 'counselor_name':counselor['name'],
      'schedule':schedule, 'amount':counselor['price'], 'payment_method':method,
      'status':'Belum dibayar', 'proof_path':null,
      'created_at':DateTime.now().toIso8601String(),
      });
    });
  }
  Future<Map<String, Object?>?> booking(int id, {String? email}) async {
    final r=await db.query('bookings',where: email==null?'id = ?':'id = ? AND email = ?',
      whereArgs:email==null?[id]:[id,email],limit:1);
    return r.isEmpty?null:r.first;
  }
  Future<void> uploadProof(int bookingId, String email, String photoPath) async {
    if (photoPath.trim().isEmpty) throw ArgumentError('Bukti foto wajib tersedia');
    final changed = await db.update('bookings', {'status':'Menunggu verifikasi','proof_path':photoPath},
      where: 'id = ? AND email = ? AND status IN (?, ?)',whereArgs:[bookingId,email,'Belum dibayar','Ditolak']);
    if(changed != 1) throw StateError('Pemesanan tidak dapat diperbarui');
  }
  Future<void> reviewBooking(int bookingId, String newStatus) async {
    if (!['Disetujui','Ditolak'].contains(newStatus)) throw ArgumentError('Status tidak valid');
    final changed = await db.update('bookings', {'status':newStatus},
      where: "id = ? AND status = ? AND proof_path IS NOT NULL AND proof_path != ''", whereArgs:[bookingId,'Menunggu verifikasi']);
    if(changed != 1) throw StateError('Transaksi tidak menunggu verifikasi atau bukti belum tersedia');
  }

  Future<List<Map<String, Object?>>> stories() => db.query('stories', orderBy:'id DESC');
  Future<void> saveStory(String email, String body) async {
    await db.insert('stories', {
      'email':email,'body':body,'created_at':DateTime.now().toIso8601String(),
    });
  }

  Future<void> close() async {await _db?.close(); _db=null;}
}

class AccountAlreadyExistsException implements Exception {
  const AccountAlreadyExistsException();
  @override
  String toString() => 'Email sudah terdaftar';
}
