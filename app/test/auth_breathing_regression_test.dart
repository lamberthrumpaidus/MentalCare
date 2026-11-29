import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mentalcare/core/email_validation.dart';
import 'package:mentalcare/data/repository.dart';
import 'package:mentalcare/screens/breathing.dart';
import 'package:mentalcare/state.dart';

void main() {
  test('strict syntax, reserved identities and temporary domains', () {
    for (final email in ['abc','a@b','a@@gmail.com','a..b@gmail.com',
      '.a@gmail.com','a@-gmail.com','a@gmail..com','a b@gmail.com',
      'a@example.com','a@mailinator.com','admin@mentalcare.id',
      'ADMIN@MENTALCARE.CO.ID']) {
      expect(EmailValidation.allowedRegistration(email), isFalse, reason: email);
    }
    expect(EmailValidation.allowedRegistration('Student+kelas@university.ac.id'), isTrue);
    expect(EmailValidation.normalize(' Student@GMAIL.COM '), 'student@gmail.com');
  });

  test('DNS checks only the domain and rejects null MX', () async {
    final positive = MockClient((req) async {
      expect(req.url.queryParameters['name'], 'gmail.com');
      expect(req.url.toString(), isNot(contains('privateuser')));
      return http.Response('{"Status":0,"Answer":[{"type":15,"data":"10 mail.google.com."}]}', 200);
    });
    final negative = MockClient((req) async =>
      http.Response('{"Status":0,"Answer":[{"type":15,"data":"0 ."}]}', 200));
    final missing = MockClient((req) async =>
      http.Response('{"Status":3}', 200));
    expect(await EmailValidation.hasMailDomain('privateuser@gmail.com', client:positive), isTrue);
    expect(await EmailValidation.hasMailDomain('privateuser@gmail.com', client:negative), isFalse);
    expect(await EmailValidation.hasMailDomain('privateuser@gmail.com', client:missing), isFalse);
  });

  testWidgets('pause freezes breathing and resume preserves remaining time', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AppScope(state:AppState(LocalRepository.instance),
      child:const MaterialApp(home:Scaffold(body:BreathingTab(active:true)))));
    await tester.pump();
    await tester.pump(const Duration(seconds:2));
    expect(find.text('Sisa waktu 00:14'), findsOneWidget);
    final pause = find.ancestor(of:find.text('Jeda'), matching:find.byWidgetPredicate((w)=>w is FilledButton));
    await tester.ensureVisible(pause);
    await tester.tap(pause);
    await tester.pump();
    await tester.pump(const Duration(seconds:8));
    expect(find.text('Sisa waktu 00:14'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan'));
    await tester.pump();
    await tester.pump(const Duration(seconds:2));
    expect(find.text('Tahan napas'), findsOneWidget);
    expect(find.text('Sisa waktu 00:12'), findsOneWidget);
  });
}
