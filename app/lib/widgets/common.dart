import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../screens/profile.dart';

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

class Flower extends StatelessWidget {
  const Flower({super.key, this.size = 47});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Logo bunga MentalCare',
    image: true,
    child: SizedBox(width:size*.72,height:size,
      child:const CustomPaint(painter:_FlowerPainter())),
  );
}

// Vector trace of the original 84 x 117 PNG, with anti-aliased curves.
// Original PNG is retained unchanged as the source of truth.
class _FlowerPainter extends CustomPainter {
  const _FlowerPainter();
  static final Path _shape = _createShape();
  static Path _createShape() {
    final shape=Path()..fillType=PathFillType.evenOdd;
    shape.moveTo(55.5,114.69999999999999);
    shape.quadraticBezierTo(50.5,115.6,41.5,115.6);
    shape.quadraticBezierTo(32.5,115.6,25.5,113.8);
    shape.quadraticBezierTo(18.5,112,17,110.7);
    shape.quadraticBezierTo(15.5,109.4,14,108.95);
    shape.quadraticBezierTo(12.5,108.5,9.55,106);
    shape.quadraticBezierTo(6.6,103.5,4.949999999999999,101);
    shape.quadraticBezierTo(3.3,98.5,3.05,96.5);
    shape.quadraticBezierTo(2.8,94.5,2.0999999999999996,93.5);
    shape.quadraticBezierTo(1.4,92.5,1.45,87.75);
    shape.quadraticBezierTo(1.5,83,7,83);
    shape.quadraticBezierTo(12.5,83,15,83.25);
    shape.quadraticBezierTo(17.5,83.5,22.4,85);
    shape.quadraticBezierTo(27.3,86.5,30.4,88.2);
    shape.quadraticBezierTo(33.5,89.9,35.5,91.95);
    shape.quadraticBezierTo(37.5,94,38.05,93.75);
    shape.quadraticBezierTo(38.6,93.5,38.55,81.15);
    shape.quadraticBezierTo(38.5,68.8,38,68.5);
    shape.quadraticBezierTo(37.5,68.2,35.05,69.85);
    shape.quadraticBezierTo(32.6,71.5,30.55,71.95);
    shape.quadraticBezierTo(28.5,72.4,23.75,71.95);
    shape.quadraticBezierTo(19,71.5,15.15,69);
    shape.quadraticBezierTo(11.3,66.5,8.850000000000001,61.5);
    shape.quadraticBezierTo(6.4,56.5,6.4,53.5);
    shape.quadraticBezierTo(6.4,50.5,7.1,49.5);
    shape.quadraticBezierTo(7.8,48.5,8.1,46.5);
    shape.quadraticBezierTo(8.4,44.5,11.5,40.5);
    shape.quadraticBezierTo(14.6,36.5,13.05,35.2);
    shape.quadraticBezierTo(11.5,33.9,9.75,31.2);
    shape.quadraticBezierTo(8,28.5,7.1,25.5);
    shape.quadraticBezierTo(6.2,22.5,6.35,20.15);
    shape.quadraticBezierTo(6.5,17.8,7.8,14.15);
    shape.quadraticBezierTo(9.1,10.5,10.3,9.1);
    shape.quadraticBezierTo(11.5,7.7,14,5.65);
    shape.quadraticBezierTo(16.5,3.6,19,2.75);
    shape.quadraticBezierTo(21.5,1.9,26.5,2.0999999999999996);
    shape.quadraticBezierTo(31.5,2.3,34.4,3.9);
    shape.quadraticBezierTo(37.3,5.5,39.4,7.65);
    shape.quadraticBezierTo(41.5,9.8,46,6.3500000000000005);
    shape.quadraticBezierTo(50.5,2.9,52,2.45);
    shape.quadraticBezierTo(53.5,2,58,2);
    shape.quadraticBezierTo(62.5,2,65,2.85);
    shape.quadraticBezierTo(67.5,3.7,70,5.65);
    shape.quadraticBezierTo(72.5,7.6,74,9.85);
    shape.quadraticBezierTo(75.5,12.1,76.45,14.8);
    shape.quadraticBezierTo(77.4,17.5,77.5,20);
    shape.quadraticBezierTo(77.6,22.5,76.6,26);
    shape.quadraticBezierTo(75.6,29.5,74.05,31.75);
    shape.quadraticBezierTo(72.5,34,70.85,35.25);
    shape.quadraticBezierTo(69.2,36.5,72.4,40.5);
    shape.quadraticBezierTo(75.6,44.5,76.55,47.65);
    shape.quadraticBezierTo(77.5,50.8,77.45,53.65);
    shape.quadraticBezierTo(77.4,56.5,76.7,59);
    shape.quadraticBezierTo(76,61.5,73.25,64.85);
    shape.quadraticBezierTo(70.5,68.2,66.5,70.1);
    shape.quadraticBezierTo(62.5,72,57.5,71.9);
    shape.quadraticBezierTo(52.5,71.8,48.95,70.15);
    shape.quadraticBezierTo(45.4,68.5,45.25,80.5);
    shape.quadraticBezierTo(45.1,92.5,45.3,93.1);
    shape.quadraticBezierTo(45.5,93.7,46,93.55000000000001);
    shape.quadraticBezierTo(46.5,93.4,48.5,91.5);
    shape.quadraticBezierTo(50.5,89.6,53.45,88.05);
    shape.quadraticBezierTo(56.4,86.5,60.95,85.05);
    shape.quadraticBezierTo(65.5,83.6,72,83.25);
    shape.quadraticBezierTo(78.5,82.9,80.7,83.2);
    shape.quadraticBezierTo(82.9,83.5,82.6,88);
    shape.quadraticBezierTo(82.3,92.5,81.44999999999999,95.5);
    shape.quadraticBezierTo(80.6,98.5,79.05,100.75);
    shape.quadraticBezierTo(77.5,103,74.4,105.75);
    shape.quadraticBezierTo(71.3,108.5,65.9,111.15);
    shape.quadraticBezierTo(60.5,113.8,55.5,114.69999999999999);
    shape.close();
    shape.moveTo(26.05,33.65);
    shape.quadraticBezierTo(28.6,33.5,28.75,32.5);
    shape.quadraticBezierTo(28.9,31.5,30.65,29);
    shape.quadraticBezierTo(32.4,26.5,35.45,24.7);
    shape.quadraticBezierTo(38.5,22.9,38.55,20.7);
    shape.quadraticBezierTo(38.6,18.5,37.7,16);
    shape.quadraticBezierTo(36.8,13.5,35.5,12);
    shape.quadraticBezierTo(34.2,10.5,30.35,9.15);
    shape.quadraticBezierTo(26.5,7.8,24,8.1);
    shape.quadraticBezierTo(21.5,8.4,19.55,9.45);
    shape.quadraticBezierTo(17.6,10.5,15.55,13.25);
    shape.quadraticBezierTo(13.5,16,13.45,20.75);
    shape.quadraticBezierTo(13.4,25.5,14.899999999999999,28);
    shape.quadraticBezierTo(16.4,30.5,17.95,31.5);
    shape.quadraticBezierTo(19.5,32.5,21.5,33.15);
    shape.quadraticBezierTo(23.5,33.8,26.05,33.65);
    shape.close();
    shape.moveTo(58.1,33.75);
    shape.quadraticBezierTo(60.7,33.5,64.1,32.05);
    shape.quadraticBezierTo(67.5,30.6,69.05,28.05);
    shape.quadraticBezierTo(70.6,25.5,70.6,21);
    shape.quadraticBezierTo(70.6,16.5,69.05,14.1);
    shape.quadraticBezierTo(67.5,11.7,65.2,10.1);
    shape.quadraticBezierTo(62.9,8.5,60.2,8.15);
    shape.quadraticBezierTo(57.5,7.8,55.5,8.15);
    shape.quadraticBezierTo(53.5,8.5,52,9.25);
    shape.quadraticBezierTo(50.5,10,48.8,11.75);
    shape.quadraticBezierTo(47.1,13.5,46.1,15.5);
    shape.quadraticBezierTo(45.1,17.5,45.05,20);
    shape.quadraticBezierTo(45,22.5,45.25,23.15);
    shape.quadraticBezierTo(45.5,23.8,48.5,25.35);
    shape.quadraticBezierTo(51.5,26.9,53.5,30.45);
    shape.quadraticBezierTo(55.5,34,58.1,33.75);
    shape.close();
    shape.moveTo(43.5,43.9);
    shape.quadraticBezierTo(46.5,43.5,48.15,41);
    shape.quadraticBezierTo(49.8,38.5,49.65,36.9);
    shape.quadraticBezierTo(49.5,35.3,48.3,33.4);
    shape.quadraticBezierTo(47.1,31.5,44.8,30.55);
    shape.quadraticBezierTo(42.5,29.6,40,30.25);
    shape.quadraticBezierTo(37.5,30.9,35.85,33.7);
    shape.quadraticBezierTo(34.2,36.5,34.900000000000006,39);
    shape.quadraticBezierTo(35.6,41.5,36.55,42.65);
    shape.quadraticBezierTo(37.5,43.8,39,44.05);
    shape.quadraticBezierTo(40.5,44.3,43.5,43.9);
    shape.close();
    shape.moveTo(25.2,66.4);
    shape.quadraticBezierTo(26.9,66.5,29.2,65.75);
    shape.quadraticBezierTo(31.5,65,34.05,63.25);
    shape.quadraticBezierTo(36.6,61.5,37.45,59);
    shape.quadraticBezierTo(38.3,56.5,38.55,54);
    shape.quadraticBezierTo(38.8,51.5,34.75,48.5);
    shape.quadraticBezierTo(30.7,45.5,29.6,43.2);
    shape.quadraticBezierTo(28.5,40.9,25,40.95);
    shape.quadraticBezierTo(21.5,41,20,41.7);
    shape.quadraticBezierTo(18.5,42.4,16.4,44.45);
    shape.quadraticBezierTo(14.3,46.5,13.600000000000001,49);
    shape.quadraticBezierTo(12.9,51.5,13,54);
    shape.quadraticBezierTo(13.1,56.5,13.8,58.25);
    shape.quadraticBezierTo(14.5,60,16.7,62.25);
    shape.quadraticBezierTo(18.9,64.5,21.2,65.4);
    shape.quadraticBezierTo(23.5,66.3,25.2,66.4);
    shape.close();
    shape.moveTo(54.35,65.3);
    shape.quadraticBezierTo(58.2,66.5,61.35,65.65);
    shape.quadraticBezierTo(64.5,64.8,66,63.75);
    shape.quadraticBezierTo(67.5,62.7,69.2,59.6);
    shape.quadraticBezierTo(70.9,56.5,70.95,54);
    shape.quadraticBezierTo(71,51.5,69.45,48);
    shape.quadraticBezierTo(67.9,44.5,66,43);
    shape.quadraticBezierTo(64.1,41.5,59.8,41.05);
    shape.quadraticBezierTo(55.5,40.6,55.05,42.05);
    shape.quadraticBezierTo(54.6,43.5,53.05,45.25);
    shape.quadraticBezierTo(51.5,47,48.5,48.85);
    shape.quadraticBezierTo(45.5,50.7,45.35,53.6);
    shape.quadraticBezierTo(45.2,56.5,46.5,59);
    shape.quadraticBezierTo(47.8,61.5,49.15,62.8);
    shape.quadraticBezierTo(50.5,64.1,54.35,65.3);
    shape.close();
    shape.moveTo(32.9,108.6);
    shape.quadraticBezierTo(38.3,108.5,37.4,105.2);
    shape.quadraticBezierTo(36.5,101.9,32.7,98.2);
    shape.quadraticBezierTo(28.9,94.5,26.7,93.65);
    shape.quadraticBezierTo(24.5,92.8,24,92.1);
    shape.quadraticBezierTo(23.5,91.4,19.5,90.55000000000001);
    shape.quadraticBezierTo(15.5,89.7,11.9,89.6);
    shape.quadraticBezierTo(8.3,89.5,8.75,92.5);
    shape.quadraticBezierTo(9.2,95.5,10.35,97.35);
    shape.quadraticBezierTo(11.5,99.2,14,101.55000000000001);
    shape.quadraticBezierTo(16.5,103.9,22,106.30000000000001);
    shape.quadraticBezierTo(27.5,108.7,32.9,108.6);
    shape.close();
    shape.moveTo(50.400000000000006,108.5);
    shape.quadraticBezierTo(55.7,108.5,61.6,106.15);
    shape.quadraticBezierTo(67.5,103.8,69.3,102.15);
    shape.quadraticBezierTo(71.1,100.5,73.3,97.1);
    shape.quadraticBezierTo(75.5,93.7,75.5,91.45);
    shape.quadraticBezierTo(75.5,89.2,68.5,90.2);
    shape.quadraticBezierTo(61.5,91.2,56,94.5);
    shape.quadraticBezierTo(50.5,97.8,49,99.85);
    shape.quadraticBezierTo(47.5,101.9,46.3,105.2);
    shape.quadraticBezierTo(45.1,108.5,50.400000000000006,108.5);
    shape.close();
    return shape;
  }
  @override
  void paint(Canvas canvas,Size size) {
    final scale=(size.width/84).clamp(0.0,size.height/117).toDouble();
    canvas.save();
    canvas.translate((size.width-84*scale)/2,(size.height-117*scale)/2);
    canvas.scale(scale);
    canvas.drawPath(_shape,Paint()..color=MC.teal..isAntiAlias=true);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant _FlowerPainter oldDelegate)=>false;
}

class MCHeader extends StatelessWidget {
  const MCHeader({super.key, this.showAccount = true});
  final bool showAccount;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 8, 18, 9),
      child: Row(children: [
        const Flower(size: 46),
        const SizedBox(width: 8),
        const Expanded(child: Text('MentalCare',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MC.deepTeal))),
        SizedBox(width: 51, height: 40, child: OutlinedButton(
          onPressed: () => state.changeLanguage(state.isEnglish ? 'id' : 'en'),
          style: OutlinedButton.styleFrom(padding: EdgeInsets.zero,
            minimumSize: const Size(48, 40), backgroundColor: Colors.white),
          child: Text(state.isEnglish ? 'ID' : 'EN',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        )),
        if (showAccount) ...[
          const SizedBox(width: 9),
          IconButton.outlined(
            tooltip: state.l('Profil', 'Profile'),
            onPressed: () => openPage<void>(context, const ProfilePage()),
            icon: state.avatar==null?const Icon(Icons.person_outline_rounded, size: 23):CircleAvatar(radius:15,foregroundImage:MemoryImage(state.avatar!)),
            style: IconButton.styleFrom(backgroundColor: Colors.white,
              foregroundColor: MC.deepTeal, side: const BorderSide(color: MC.line)),
          ),
        ],
      ]),
    );
  }
}

class MCPanel extends StatelessWidget {
  const MCPanel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: MC.line),
      borderRadius: BorderRadius.circular(19)),
    child: child,
  );
}

class TagPill extends StatelessWidget {
  const TagPill(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: MC.mint, borderRadius: BorderRadius.circular(30)),
    child: Text(label, style: const TextStyle(color: MC.deepTeal,
      fontWeight: FontWeight.w700, fontSize: 11)),
  );
}

class PageIntro extends StatelessWidget {
  const PageIntro(this.title, this.subtitle, {super.key, this.tag});
  final String title, subtitle;
  final String? tag;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (tag != null) ...[TagPill(tag!), const SizedBox(height: 18)],
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 6),
      Text(subtitle, style: const TextStyle(color: MC.muted, height: 1.5, fontSize: 13)),
      const SizedBox(height: 20),
    ],
  );
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.title, required this.subtitle,
    required this.onTap, this.icon = Icons.chevron_right_rounded, this.tag});
  final String title, subtitle;
  final VoidCallback onTap;
  final IconData icon;
  final String? tag;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(color: Colors.white, borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19), onTap: onTap,
        child: Container(padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(border: Border.all(color: MC.line),
            borderRadius: BorderRadius.circular(19)),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tag != null) ...[TagPill(tag!), const SizedBox(height: 12)],
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            )),
            const SizedBox(width: 9),
            CircleAvatar(radius: 15, backgroundColor: MC.mint,
              child: Icon(icon, color: MC.deepTeal, size: 21)),
          ]),
        ),
      ),
    ),
  );
}

class EmptyView extends StatelessWidget {
  const EmptyView(this.message, {super.key, this.icon = Icons.inbox_outlined});
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 15),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: MC.deepTeal, size: 38), const SizedBox(height: 10),
      Text(message, textAlign: TextAlign.center,
        style: const TextStyle(color: MC.muted, height: 1.5)),
    ]),
  ));
}

class ContentPage extends StatelessWidget {
  const ContentPage({super.key, required this.title, required this.body, this.action});
  final String title;
  final Widget body;
  final List<Widget>? action;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      actions: action),
    body: SafeArea(child: body),
  );
}

class PaddedScroll extends StatelessWidget {
  const PaddedScroll({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(18, 12, 18, 35), this.maxWidth = 940});
  final List<Widget> children;
  final EdgeInsets padding;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder:(context, bounds){
    final horizontal=((bounds.maxWidth-maxWidth)/2).clamp(0.0, double.infinity).toDouble();
    return ListView(padding:EdgeInsets.fromLTRB(padding.left+horizontal,padding.top,padding.right+horizontal,padding.bottom),children:children);
  });
}

class LoadingList extends StatelessWidget {
  const LoadingList({super.key, required this.future, required this.builder, this.empty = 'Belum ada data.'});
  final Future<List<Map<String, Object?>>> future;
  final Widget Function(BuildContext, List<Map<String, Object?>>) builder;
  final String empty;
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, Object?>>>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.hasError) return EmptyView('Gagal memuat data. Periksa koneksi lalu buka kembali halaman.', icon: Icons.error_outline);
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final data = snapshot.data!;
      return data.isEmpty ? EmptyView(empty) : builder(context, data);
    },
  );
}

class FormText extends StatelessWidget {
  const FormText(this.label, {super.key, this.controller, this.hint, this.maxLines = 1,
    this.keyboardType, this.validator, this.onChanged});
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 17),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      TextFormField(controller: controller, maxLines: maxLines, keyboardType: keyboardType,
        decoration: InputDecoration(hintText: hint), validator: validator, onChanged: onChanged),
    ]),
  );
}
