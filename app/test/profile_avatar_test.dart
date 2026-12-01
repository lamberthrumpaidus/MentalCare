import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare/widgets/profile_avatar.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('square crop preserves aspect ratio and bounds',(){
    expect(squareCrop(1200,800,0.5),const ui.Rect.fromLTWH(200,0,800,800));
    expect(squareCrop(800,1200,1),const ui.Rect.fromLTWH(0,400,800,800));
    expect(squareCrop(800,800,0),const ui.Rect.fromLTWH(0,0,800,800));
    expect(squareCrop(1200,800,-1),const ui.Rect.fromLTWH(0,0,800,800));
    expect(squareCrop(1200,800,2),const ui.Rect.fromLTWH(400,0,800,800));
    expect(()=>squareCrop(0,800,.5),throwsArgumentError);
  });
  testWidgets('rendered avatar is a bounded square PNG',(tester)async{
    await tester.runAsync(() async {
    final recorder=ui.PictureRecorder();
    final canvas=ui.Canvas(recorder);
    canvas.drawColor(const ui.Color(0xFF14B8A6),ui.BlendMode.src);
    final picture=recorder.endRecording();
    final image=await picture.toImage(1000,600);
    try{
      final bytes=await renderAvatar(image,.5);
      expect(bytes.length,lessThanOrEqualTo(2097152));
      expect(bytes.take(8),[137,80,78,71,13,10,26,10]);
      final codec=await ui.instantiateImageCodec(bytes);
      final frame=await codec.getNextFrame();
      expect(frame.image.width,512);
      expect(frame.image.height,512);
      frame.image.dispose();
      codec.dispose();
    }finally{image.dispose();picture.dispose();}
    });
  });
}
