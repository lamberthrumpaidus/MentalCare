import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare_web/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MentalCare membuka pilihan peran login', (tester) async {
    await tester.pumpWidget(const MentalCareApp());
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke MentalCare'), findsOneWidget);
    expect(find.text('Pengguna'), findsOneWidget);
    expect(find.text('Admin'), findsWidgets);
  });

  testWidgets('Login Pengguna menuju beranda', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MentalCareApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'mentalcare@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'contohSandi123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Apa kabar hari ini?'), findsOneWidget);
  });
}
