import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare/data/reading_seed.dart';
import 'package:mentalcare/widgets/common.dart';

void main() {
  test('library seed has unique IDs and traceable HTTPS sources', () {
    expect(readingSeed, isNotEmpty);
    expect(readingSeed.map((r)=>r['id']).toSet().length,readingSeed.length);
    for(final r in readingSeed){
      expect(r['published'],true);
      expect((r['title'] as String).trim(),isNotEmpty);
      expect((r['body'] as String).trim().length,greaterThan(20));
      final url=Uri.parse(r['source_url'] as String);
      expect(url.scheme,'https');
      expect(url.host,isNotEmpty);
      expect((r['source'] as String).trim(),isNotEmpty);
    }
  });

  for(final width in [320.0,390.0,768.0,1440.0]){
    testWidgets('logo and native scrolling fit viewport '+width.toString(),(tester)async{
      tester.view.devicePixelRatio=1;
      tester.view.physicalSize=Size(width,600);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        scrollBehavior:const MaterialScrollBehavior().copyWith(scrollbars:false),
        home:Scaffold(body:PaddedScroll(children:[
          const Center(child:Flower(size:128)),
          for(int i=0;i<12;i++)SizedBox(height:90,child:Text('Bacaan '+i.toString())),
          const Text('Akhir bacaan',key:ValueKey('bottom-reading')),
        ])),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
      expect(find.byType(Flower),findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('bottom-reading')),300);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bottom-reading')),findsOneWidget);
      expect(tester.takeException(),isNull);
    });
  }
}
