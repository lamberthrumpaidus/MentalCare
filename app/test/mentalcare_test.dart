import 'package:flutter/material.dart';
import 'package:mentalcare/core/email_validation.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare/core/ui.dart';
import 'package:mentalcare/data/repository.dart';
import 'package:mentalcare/screens/auth.dart';
import 'package:mentalcare/screens/breathing.dart';
import 'package:mentalcare/data/password_hasher.dart';
import 'package:mentalcare/state.dart';

void main() {
  test('format rupiah memakai pemisah ribuan', () {
    expect(rupiah(150000), 'Rp150.000');
    expect(rupiah(50000), 'Rp50.000');
    expect(rupiah(0), 'Rp0');
  });

  test('tanggal dapat diformat', () {
    expect(shortDate('2026-11-24T19:45:00'), '24/11/2026');
  });

  test('sandi disimpan dalam bentuk hash bersalt dan diverifikasi', () async {
    final hasher = const PasswordHasher();
    final credential = await hasher.create('KataSandiPribadi!123');
    expect(credential.hash, isNot('KataSandiPribadi!123'));
    expect(credential.salt, isNotEmpty);
    expect(await hasher.verify('KataSandiPribadi!123', credential.salt, credential.hash), isTrue);
    expect(await hasher.verify('KataSandiSalah', credential.salt, credential.hash), isFalse);
  });

  testWidgets('pengguna bisa membuka halaman Buat Akun', (tester) async {
    final state = AppState(LocalRepository.instance);
    await tester.pumpWidget(AppScope(state: state,
      child: MaterialApp(home: const RoleSelectPage())));
    await tester.ensureVisible(find.text('Buat akun Pengguna'));
    await tester.tap(find.text('Buat akun Pengguna'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun Pengguna'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));
  });

  testWidgets('latihan napas otomatis bergerak tanpa tap', (tester) async {
    final state = AppState(LocalRepository.instance);
    await tester.pumpWidget(AppScope(state: state, child: MaterialApp(
      home: const Scaffold(body: BreathingTab(active: true)))));
    await tester.pump();
    expect(find.text('Tarik napas'), findsWidgets);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Tahan napas'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Hembuskan napas'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Istirahat'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('pilih role user menampilkan login email/sandi', (tester) async {
    final state = AppState(LocalRepository.instance);
    await tester.pumpWidget(AppScope(state: state,
      child: MaterialApp(home: const RoleSelectPage())));
    expect(find.text('MentalCare'), findsOneWidget);
    await tester.ensureVisible(find.text('Pengguna').first);
    await tester.tap(find.text('Pengguna').first);
    await tester.pumpAndSettle();
    expect(find.text('Masuk sebagai Pengguna'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Isi akun contoh'), findsNothing);
    for (final field in tester.widgetList<TextFormField>(find.byType(TextFormField))) {
      expect(field.controller?.text ?? '', isEmpty);
    }
  });
}

// Additional tests for newly added User registration and breathing animation.
