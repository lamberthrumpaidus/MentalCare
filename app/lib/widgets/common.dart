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
  Widget build(BuildContext context) => Image.asset(
    'assets/images/logo_bunga.png', width: size * .72, height: size, fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    semanticLabel: 'Logo bunga MentalCare',
  );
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
            icon: const Icon(Icons.person_outline_rounded, size: 23),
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
