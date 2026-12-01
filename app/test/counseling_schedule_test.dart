import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare/core/counseling_schedule.dart';
import 'package:mentalcare/data/repository.dart';
import 'package:mentalcare/screens/breathing.dart';
import 'package:mentalcare/screens/profile.dart';
import 'package:mentalcare/screens/user_shell.dart';
import 'package:mentalcare/state.dart';

void main(){
  testWidgets('profile is preview-only, edit has one photo action, and home has no duplicate journal button',(tester) async {
    tester.view.devicePixelRatio=1;
    tester.view.physicalSize=const Size(900,1600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state=AppState(LocalRepository.instance)..email='test@example.com'..fullName='Test User'..role='user';
    await tester.pumpWidget(AppScope(state:state,child:const MaterialApp(home:ProfilePage())));
    expect(find.byType(ProfilePhotoEditor),findsNothing);
    expect(find.text('Ubah foto profil'),findsNothing);
    expect(find.byKey(const ValueKey('profile-photo-preview')),findsOneWidget);
    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePhotoEditor),findsOneWidget);
    expect(find.text('Ubah foto profil'),findsOneWidget);
    final photoButton=find.ancestor(of:find.text('Ubah foto profil'),matching:find.byWidgetPredicate((w)=>w is OutlinedButton));
    expect(photoButton,findsOneWidget);
    expect(tester.widget<OutlinedButton>(photoButton).onPressed,isNotNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-photo-preview')),findsOneWidget);
    expect(find.byType(ProfilePhotoEditor),findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(AppScope(state:state,child:MaterialApp(home:Scaffold(body:UserHome(openTab:(_){})))));
    await tester.pumpAndSettle();
    expect(find.text('Perpustakaan jurnal ilmiah'),findsOneWidget);
    expect(find.text('Jurnal kesehatan mental'),findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
  test('rolling WIB window excludes past and includes exactly fourteen calendar dates',(){
    final slots=counselingSlots(DateTime.utc(2026,12,1,2,30));
    expect(slots.first,'01/12/2026 • 10.00');
    expect(slots.last,'14/12/2026 • 20.00');
    expect(slots.map((s)=>s.substring(0,10)).toSet().length,14);
    expect(slots, isNot(contains('01/12/2026 • 09.00')));
  });
  test('working days, hours and reserved slots are respected',(){
    final slots=counselingSlots(DateTime.utc(2026,12,1,0),days:{DateTime.tuesday},startHour:9,endHour:11,reserved:{'01/12/2026 • 09.00'});
    expect(slots,['01/12/2026 • 10.00','08/12/2026 • 09.00','08/12/2026 • 10.00']);
  });
  test('hour rollover after closing includes next date only',(){
    final slots=counselingSlots(DateTime.utc(2026,12,1,14,30));
    expect(slots.first,'02/12/2026 • 08.00');
    expect(slots.last,'14/12/2026 • 20.00');
  });
  testWidgets('breathing waits for Start and accepts phase selection', (tester) async {
    tester.view.devicePixelRatio=1;
    tester.view.physicalSize=const Size(900,1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state=AppState(LocalRepository.instance);
    await tester.pumpWidget(AppScope(state:state,child:const MaterialApp(home:Scaffold(body:BreathingTab(active:true)))));
    await tester.pump(const Duration(seconds:5));
    expect(find.text('Mulai'),findsOneWidget);
    expect(find.text('04'),findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await tester.pump();
    await tester.pump(const Duration(seconds:1));
    expect(find.text('Jeda'),findsWidgets);
    await tester.tap(find.text('Tahan'));
    await tester.pump();
    expect(find.text('Tahan napas'),findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
