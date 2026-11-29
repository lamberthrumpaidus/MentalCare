import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color teal = Color(0xFF14B8A6);
const Color deepTeal = Color(0xFF0C9689);
const Color ink = Color(0xFF20324A);
const Color muted = Color(0xFF62758C);
const Color canvas = Color(0xFFEAF5FF);
const Color line = Color(0xFFD5E8F4);
const Color pale = Color(0xFFEAFBF5);
const Color orange = Color(0xFFE8874B);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MentalCareApp());
}

class MentalCareApp extends StatelessWidget {
  const MentalCareApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MentalCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: deepTeal, surface: Colors.white),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.6),
          titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
          titleMedium: TextStyle(fontWeight: FontWeight.w700, color: ink),
          bodyMedium: TextStyle(color: ink, height: 1.45),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
          hintStyle: const TextStyle(color: muted),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: teal, width: 1.5)),
        ),
      ),
      home: const MentalCareShell(),
    );
  }
}

class FlowScreen {
  const FlowScreen({required this.id, required this.role, required this.kind, required this.data});
  final String id;
  final String role;
  final String kind;
  final Map<String, dynamic> data;

  String local(String key, String language) => localized(data[key], language);
  List<Map<String, dynamic>> get items => (data['items'] as List? ?? const [])
      .whereType<Map>().map((x) => Map<String, dynamic>.from(x)).toList();
  List<Map<String, dynamic>> get actions => (data['actions'] as List? ?? const [])
      .whereType<Map>().map((x) => Map<String, dynamic>.from(x)).toList();
  List<String> get facts => (data['facts'] as List? ?? const []).map((x) => localized(x, 'id')).toList();
}

String localized(dynamic v, String lang) {
  if (v is List && v.isNotEmpty) return '${v[lang == 'en' && v.length > 1 ? 1 : 0]}';
  return v?.toString() ?? '';
}

class MentalCareShell extends StatefulWidget {
  const MentalCareShell({super.key});
  @override
  State<MentalCareShell> createState() => _MentalCareShellState();
}

class _MentalCareShellState extends State<MentalCareShell> {
  final Map<String, FlowScreen> _screens = {};
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _titleInput = TextEditingController();
  final TextEditingController _bodyInput = TextEditingController();
  final TextEditingController _nameInput = TextEditingController(text: 'Pengguna MentalCare');
  final TextEditingController _extraInput = TextEditingController();
  final List<Map<String, String>> _journalEntries = [];
  final List<Map<String, String>> _communityStories = [];
  final List<Map<String, String>> _counselorEntries = [];
  final List<Map<String, String>> _seminarEntries = [];

  bool _loaded = false;
  bool _loggedIn = false;
  bool _showPassword = false;
  bool _paymentSubmitted = false;
  bool _paymentApproved = false;
  bool _breathing = false;
  String _role = 'user';
  String _language = 'id';
  String _pageId = 'home';
  String _selectedCounselor = 'Konselor Maya';
  String _selectedSchedule = 'Senin · 09.00';
  String _selectedMethod = 'Transfer Bank';
  String _selectedSeminar = 'Mengelola Stres Sehari-hari';
  String _selectedMood = '';
  String _authError = '';
  int _breathStep = 0;
  Timer? _breathTimer;
  final List<String> _history = [];

  String tr(String id, String en) => _language == 'id' ? id : en;
  FlowScreen? get current => _screens['$_role:$_pageId'];
  String get accountEmail => _role == 'admin' ? 'Admin@mentalcare.co.id' : 'mentalcare@gmail.com';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final source = await rootBundle.loadString('assets/data/screens.json');
      final data = jsonDecode(source) as List<dynamic>;
      for (final raw in data) {
        final item = Map<String, dynamic>.from(raw as Map);
        final s = FlowScreen(id: '${item['id']}', role: '${item['role']}', kind: '${item['kind']}', data: item);
        _screens['${s.role}:${s.id}'] = s;
      }
      if (mounted) setState(() => _loaded = true);
    } catch (e) {
      if (mounted) setState(() { _loaded = true; _authError = 'Gagal memuat halaman: $e'; });
    }
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _email.dispose();
    _password.dispose();
    _titleInput.dispose();
    _bodyInput.dispose();
    _nameInput.dispose();
    _extraInput.dispose();
    super.dispose();
  }

  void _chooseRole(String role) {
    _breathTimer?.cancel();
    setState(() {
      _role = role;
      _loggedIn = false;
      _pageId = role == 'user' ? 'home' : 'dashboard';
      _history.clear();
      _authError = '';
      _email.clear();
      _password.clear();
      _showPassword = false;
    });
  }

  void _signIn() {
    final emailValue = _email.text.trim();
    final expected = accountEmail;
    if (emailValue.toLowerCase() != expected.toLowerCase() || _password.text.isEmpty) {
      setState(() => _authError = tr('Gunakan email sesuai peran dan isi kata sandi.', 'Use the email for your role and enter a password.'));
      return;
    }
    setState(() {
      _loggedIn = true;
      _authError = '';
      _pageId = _role == 'user' ? 'home' : 'dashboard';
      _history.clear();
    });
  }

  void _logout() {
    _breathTimer?.cancel();
    setState(() {
      _loggedIn = false;
      _breathing = false;
      _breathStep = 0;
      _history.clear();
      _email.clear();
      _password.clear();
      _authError = '';
    });
  }

  void _go(String to, {bool replace = false}) {
    if (to == '@role') { _logout(); return; }
    if (to == '@lang_id' || to == '@lang_en') {
      setState(() { _language = to == '@lang_en' ? 'en' : 'id'; _pageId = 'settings'; });
      return;
    }
    if (!_screens.containsKey('$_role:$to')) return;
    if (_pageId == to) return;
    _breathTimer?.cancel();
    setState(() {
      if (!replace) _history.add(_pageId);
      _pageId = to;
      _breathing = false;
      if (to == 'payment_uploaded' || to == 'pending') _paymentSubmitted = true;
      if (to == 'transaction_approved') _paymentApproved = true;
      if (to == 'safe_write' || to == 'journal_editor' || to.endsWith('_add')) {
        _titleInput.clear(); _bodyInput.clear(); _extraInput.clear();
      }
    });
  }

  void _back() {
    if (_history.isEmpty) {
      _go(_role == 'user' ? 'home' : 'dashboard', replace: true);
    } else {
      _breathTimer?.cancel();
      setState(() { _pageId = _history.removeLast(); _breathing = false; });
    }
  }

  void _saveForm(String from, String to) {
    final title = _titleInput.text.trim();
    final content = _bodyInput.text.trim();
    if (from == 'journal_editor' || from == 'safe_write') {
      if (title.isEmpty || content.isEmpty) {
        _notice(tr('Isi judul dan isi terlebih dahulu.', 'Enter a title and some text first.'));
        return;
      }
      if (from == 'journal_editor') {
        _journalEntries.insert(0, {'title': title, 'body': content});
      } else {
        _communityStories.insert(0, {'title': title, 'body': content});
      }
    }
    if (from == 'counselor_add') {
      if (title.isEmpty) { _notice(tr('Isi nama konselor.', 'Enter the counselor name.')); return; }
      _counselorEntries.add({'title': title, 'body': content.isEmpty ? 'Konselor aktif' : content});
    }
    if (from == 'seminar_add') {
      if (title.isEmpty) { _notice(tr('Isi judul seminar.', 'Enter a seminar title.')); return; }
      _seminarEntries.add({'title': title, 'body': content.isEmpty ? 'Seminar daring' : content});
    }
    if (from == 'edit_profile' && title.isNotEmpty) _nameInput.text = title;
    _go(to);
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  void _startBreathing() {
    _breathTimer?.cancel();
    setState(() { _breathing = true; _breathStep = 0; _pageId = 'breath_active'; });
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) => _advanceBreath());
  }

  void _advanceBreath({bool manual = false}) {
    if (!mounted || (!_breathing && !manual)) return;
    if (_breathStep >= 15) {
      _breathTimer?.cancel();
      setState(() { _breathing = false; _pageId = 'breath_done'; });
    } else {
      setState(() { _breathStep++; _pageId = 'breath_tap_${_breathStep.toString().padLeft(2, '0')}'; });
    }
  }

  void _toggleBreathing() {
    if (_breathing) {
      _breathTimer?.cancel();
      setState(() => _breathing = false);
    } else {
      setState(() => _breathing = true);
      _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) => _advanceBreath());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator(color: teal)));
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 950;
      return Scaffold(
        body: _loggedIn ? _mainView(wide) : _authView(wide),
      );
    });
  }

  Widget _authView(bool wide) {
    return Stack(children: [
      Positioned(top: -160, right: -90, child: _glow(430)),
      Positioned(bottom: -260, left: -150, child: _glow(430)),
      SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 18),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _email.text.isEmpty && !_loggedIn && _role == 'user' && wide ? 1050 : 920),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _brand(small: true),
              _langMenu(),
            ]),
            const SizedBox(height: 54),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: _authIllustration()),
                const SizedBox(width: 64),
                Expanded(child: _authCard()),
              ])
            else ...[
              _brandVisual(),
              const SizedBox(height: 22),
              _authCard(),
            ],
            const SizedBox(height: 32),
            Text('MentalCare  ·  ${tr('Ruang aman untuk bertumbuh', 'A space to grow')}', style: const TextStyle(color: muted, fontSize: 12)),
          ]),
        ),
      ))),
    ]);
  }

  Widget _glow(double size) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [teal.withValues(alpha: 0.12), Colors.transparent])));

  Widget _brand({bool small = false}) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: small ? 45 : 55, height: small ? 45 : 55,
      padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
      child: Image.asset('assets/images/logo_bunga.png', fit: BoxFit.contain)),
    const SizedBox(width: 12),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('MentalCare', style: TextStyle(color: deepTeal, fontWeight: FontWeight.w800, fontSize: small ? 19 : 23)),
      Text(tr('Dukungan untuk setiap langkah', 'Care through every step'), style: const TextStyle(fontSize: 10.5, color: muted)),
    ]),
  ]);

  Widget _brandVisual() => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Image.asset('assets/images/logo_bunga.png', width: 83, height: 83),
  );

  Widget _authIllustration() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _tag(tr('PLATFORM KESEHATAN MENTAL', 'MENTAL WELLNESS PLATFORM')),
    const SizedBox(height: 25),
    Text(tr('Tempat aman untuk\nmenemukan dukungan.', 'A safer place to\nfind support.'),
      style: const TextStyle(fontSize: 47, height: 1.13, color: ink, fontWeight: FontWeight.w800, letterSpacing: -1.6)),
    const SizedBox(height: 18),
    Text(tr('Mulai dari satu langkah kecil: kenali perasaanmu, temukan konselor, dan tumbuh bersama.',
          'Start with one small step: understand your feelings, find a counselor, and grow together.'),
      style: const TextStyle(fontSize: 16, height: 1.7, color: muted)),
    const SizedBox(height: 36),
    Row(children: [for (final x in [Icons.favorite_outline, Icons.self_improvement, Icons.verified_user_outlined])
      Padding(padding: const EdgeInsets.only(right: 13), child: CircleAvatar(backgroundColor: Colors.white, radius: 23, child: Icon(x, color: deepTeal))),
    ]),
  ]);

  Widget _authCard() => _surface(padding: const EdgeInsets.all(28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _tag(tr('SELAMAT DATANG', 'WELCOME')),
    const SizedBox(height: 13),
    Text(tr('Masuk ke MentalCare', 'Sign in to MentalCare'), style: const TextStyle(fontSize: 26, color: ink, fontWeight: FontWeight.w800)),
    const SizedBox(height: 7),
    Text(tr('Pilih jenis akun, lalu masukkan email dan kata sandi.', 'Choose your account type, then enter your email and password.'),
      style: const TextStyle(fontSize: 13, color: muted)),
    const SizedBox(height: 27),
    Text(tr('MASUK SEBAGAI', 'SIGN IN AS'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: muted, letterSpacing: 1.4)),
    const SizedBox(height: 11),
    Row(children: [
      Expanded(child: _roleChoice('user', Icons.person_outline_rounded, tr('Pengguna', 'User'))),
      const SizedBox(width: 10),
      Expanded(child: _roleChoice('admin', Icons.shield_outlined, 'Admin')),
    ]),
    const SizedBox(height: 22),
    Text(tr('Email', 'Email'), style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
    const SizedBox(height: 8),
    TextField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email],
      decoration: InputDecoration(hintText: accountEmail, prefixIcon: const Icon(Icons.mail_outline, size: 20)),
      onChanged: (_) => setState(() => _authError = '')),
    const SizedBox(height: 18),
    Text(tr('Kata sandi', 'Password'), style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
    const SizedBox(height: 8),
    TextField(controller: _password, obscureText: !_showPassword, onSubmitted: (_) => _signIn(),
      decoration: InputDecoration(hintText: '••••••••', prefixIcon: const Icon(Icons.lock_outline, size: 20),
        suffixIcon: IconButton(tooltip: tr('Lihat / sembunyikan kata sandi', 'Show / hide password'),
          onPressed: () => setState(() => _showPassword = !_showPassword),
          icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined))),
      onChanged: (_) => setState(() => _authError = '')),
    if (_authError.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12),
      child: Text(_authError, style: const TextStyle(color: Color(0xFFC34242), fontSize: 12))),
    const SizedBox(height: 24),
    SizedBox(width: double.infinity, child: FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      onPressed: _signIn, icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(tr('Masuk', 'Sign in'), style: const TextStyle(fontWeight: FontWeight.w800)))),
    const SizedBox(height: 15),
    Text(tr('Gunakan akun contoh yang tersedia untuk menjelajahi alur aplikasi.',
            'Use the provided demo accounts to explore the application flows.'),
      style: const TextStyle(color: muted, fontSize: 11, height: 1.5)),
  ]));

  Widget _roleChoice(String role, IconData icon, String label) {
    final selected = _role == role;
    return InkWell(onTap: () => _chooseRole(role), borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(color: selected ? pale : Colors.white,
          borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? teal : line, width: selected ? 1.5 : 1)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 20, color: selected ? deepTeal : muted),
          const SizedBox(width: 6), Flexible(child: Text(label, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: selected ? deepTeal : ink, fontWeight: FontWeight.w800, fontSize: 13)))])));
  }

  Widget _mainView(bool wide) {
    return Row(children: [
      if (wide) _sideNav(),
      Expanded(child: Column(children: [
        _topBar(wide),
        Expanded(child: _contentView(wide)),
        if (!wide) _bottomNav(),
      ])),
    ]);
  }

  Widget _sideNav() {
    final ids = _role == 'user'
      ? ['home', 'breath', 'services', 'safe', 'journal', 'bookings', 'profile', 'settings']
      : ['dashboard', 'counselors', 'seminars', 'transactions', 'bookings', 'users', 'reports', 'settings'];
    return Container(width: 254, decoration: const BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: line))),
      child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 26, 12, 26), child: _brand()),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _tag(_role == 'admin' ? 'ADMIN WORKSPACE' : 'YOUR SPACE')),
        const SizedBox(height: 16),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          for (final id in ids) _navTile(id),
        ])),
        Padding(padding: const EdgeInsets.all(15), child: _surface(
          color: pale, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.spa_outlined, color: deepTeal),
          const SizedBox(height: 7),
          Text(tr('Langkah kecil itu berarti.', 'Small steps matter.'), style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 3),
          Text(accountEmail, style: const TextStyle(fontSize: 10, color: muted)),
        ]))),
        Padding(padding: const EdgeInsets.fromLTRB(15, 0, 15, 22), child: OutlinedButton.icon(onPressed: _logout,
          icon: const Icon(Icons.logout_rounded), label: Text(tr('Keluar', 'Sign out')))),
      ])));
  }

  Widget _navTile(String id) {
    final title = _screens['$_role:$id']?.local('title', _language) ?? id;
    final active = _pageId == id;
    return Padding(padding: const EdgeInsets.only(bottom: 5), child: Material(
      color: active ? pale : Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(borderRadius: BorderRadius.circular(13), onTap: () => _go(id),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          child: Row(children: [Icon(_icon(id), size: 21, color: active ? deepTeal : muted),
            const SizedBox(width: 13), Expanded(child: Text(title,
              style: TextStyle(fontSize: 13, color: active ? deepTeal : ink, fontWeight: active ? FontWeight.w800 : FontWeight.w600)))])))));
  }

  Widget _topBar(bool wide) => Container(height: 77, color: Colors.white,
    padding: EdgeInsets.symmetric(horizontal: wide ? 30 : 17),
    child: Row(children: [
      if (!wide) ...[
        Image.asset('assets/images/logo_bunga.png', width: 34, height: 34),
        const SizedBox(width: 6),
        const Text('MentalCare', style: TextStyle(color: deepTeal, fontSize: 16, fontWeight: FontWeight.w800)),
      ],
      if (wide) ...[
        Text(_role == 'admin' ? 'ADMIN PANEL' : 'MENTALCARE', style: const TextStyle(fontSize: 11, color: muted, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
        const SizedBox(width: 12), const Icon(Icons.chevron_right, size: 16, color: muted), const SizedBox(width: 12),
        Flexible(child: Text(current?.local('title', _language) ?? '', overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, color: ink))),
      ],
      const Spacer(),
      _langMenu(),
      const SizedBox(width: 7),
      IconButton(tooltip: tr('Notifikasi', 'Notifications'), onPressed: () => _go('notifications'),
        icon: const Icon(Icons.notifications_none_rounded, color: ink)),
      IconButton(tooltip: tr('Profil', 'Profile'), onPressed: () => _go('profile'),
        icon: const CircleAvatar(radius: 17, backgroundColor: pale, child: Icon(Icons.person_outline, size: 19, color: deepTeal))),
    ]));

  Widget _langMenu() => PopupMenuButton<String>(
    tooltip: tr('Ganti bahasa', 'Change language'),
    onSelected: (value) => setState(() => _language = value),
    itemBuilder: (_) => [
      CheckedPopupMenuItem(value: 'id', checked: _language == 'id', child: const Text('Bahasa Indonesia')),
      CheckedPopupMenuItem(value: 'en', checked: _language == 'en', child: const Text('English')),
    ],
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.language, size: 18, color: deepTeal),
        const SizedBox(width: 7), Text(_language.toUpperCase(), style: const TextStyle(color: deepTeal, fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(width: 4), const Icon(Icons.keyboard_arrow_down, size: 17, color: deepTeal)])));

  Widget _bottomNav() {
    final ids = _role == 'user' ? ['home', 'breath', 'services', 'safe']
      : ['dashboard', 'counselors', 'seminars', 'transactions'];
    return Container(decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
      child: SafeArea(top: false, child: NavigationBar(
        height: 68, backgroundColor: Colors.white, indicatorColor: pale,
        selectedIndex: ids.contains(_pageId) ? ids.indexOf(_pageId) : 0,
        onDestinationSelected: (idx) => _go(ids[idx]),
        destinations: [for (final id in ids) NavigationDestination(
          icon: Icon(_icon(id), size: 21), label: _screens['$_role:$id']?.local('title', _language).split(' ').first ?? id)],
      )));
  }

  Widget _contentView(bool wide) {
    final s = current;
    if (s == null) return Center(child: Text(tr('Halaman tidak ditemukan.', 'Page not found.')));
    return SingleChildScrollView(
      key: ValueKey('$_role:$_pageId'),
      padding: EdgeInsets.fromLTRB(wide ? 40 : 16, 30, wide ? 40 : 16, 70),
      child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1140),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!['home', 'dashboard'].contains(s.id)) TextButton.icon(onPressed: _back,
              icon: const Icon(Icons.arrow_back_rounded, size: 17), label: Text(tr('Kembali', 'Back'))),
          Row(children: [_tag(_role == 'admin' ? 'ADMIN' : tr('PENGGUNA', 'USER')),
            const SizedBox(width: 9), _tag(tr('MENTALCARE / 2026', 'MENTALCARE / 2026'))]),
          const SizedBox(height: 16),
          Text(s.local('title', _language), style: TextStyle(color: ink,
            fontSize: wide ? 34 : 28, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
          const SizedBox(height: 9),
          Text(s.local('subtitle', _language), style: const TextStyle(fontSize: 14, height: 1.6, color: muted)),
          const SizedBox(height: 28),
          if (s.id == 'home' || s.id == 'dashboard') _welcomePanel(wide),
          if (s.id == 'breath') _breathIntro(),
          if (s.kind == 'breath_count') _breathRunning(),
          if (s.id == 'language') _languageCards(),
          if (s.kind == 'success') _successCard(s),
          if (s.id == 'mood') _moodCards(s),
          if (s.kind == 'form' && s.id != 'mood') _formContent(s),
          if (!{'breath', 'language', 'mood'}.contains(s.id) && s.kind != 'breath_count' && s.kind != 'form') _screenCards(s, wide),
          if (s.kind != 'form' && s.kind != 'breath_count' && s.id != 'breath') _screenFacts(s),
          if (s.kind != 'form' && s.kind != 'breath_count' && s.id != 'breath') _screenActions(s),
          if (s.id == 'profile') _profileCard(),
          if (s.id == 'journal') _journalList(),
          if (s.id == 'safe_thread' || s.id == 'safe') _communityList(),
          if (_role == 'admin' && s.id == 'transactions') _adminPaymentStatus(),
          if (_role == 'user' && (s.id == 'pending' || s.id == 'bookings')) _userPaymentStatus(),
        ]),
      )));
  }

  Widget _welcomePanel(bool wide) => Padding(padding: const EdgeInsets.only(bottom: 22), child: Container(
    width: double.infinity, padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), gradient: const LinearGradient(colors: [Color(0xFF0DAB9F), Color(0xFF0A8F97)])),
    child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 16, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('SELAMAT DATANG', 'WELCOME'), style: const TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(_role == 'admin' ? tr('Kelola layanan dengan mudah.', 'Manage services with ease.') : tr('Apa kabar hari ini?', 'How are you today?'),
          style: TextStyle(fontSize: wide ? 25 : 21, color: Colors.white, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        Text(_role == 'admin' ? tr('Lihat aktivitas terbaru dari dashboard.', 'Review recent activity from the dashboard.')
              : tr('Luangkan waktu sejenak untuk dirimu.', 'Take a moment for yourself.'),
          style: const TextStyle(color: Colors.white, fontSize: 13)),
      ]),
      const CircleAvatar(radius: 37, backgroundColor: Color(0x33FFFFFF), child: Icon(Icons.spa_rounded, color: Colors.white, size: 38)),
    ])));

  Widget _screenCards(FlowScreen s, bool wide) {
    final items = [...s.items];
    if (_role == 'admin' && s.id == 'counselors') {
      for (final v in _counselorEntries) items.add({'title': [v['title'], v['title']], 'desc': [v['body'], v['body']], 'to': 'counselor_detail'});
    }
    if (_role == 'admin' && s.id == 'seminars') {
      for (final v in _seminarEntries) items.add({'title': [v['title'], v['title']], 'desc': [v['body'], v['body']], 'to': 'seminar_detail'});
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (_, c) {
      final columns = wide && c.maxWidth >= 820 ? (s.kind == 'hub' ? 2 : 3) : 1;
      final cardWidth = (c.maxWidth - ((columns - 1) * 16)) / columns;
      return Wrap(spacing: 16, runSpacing: 16, children: [for (var i = 0; i < items.length; i++)
        SizedBox(width: cardWidth, child: _featureCard(s.id, items[i], i)),
      ]);
    });
  }

  Widget _featureCard(String from, Map<String, dynamic> item, int index) {
    final title = localized(item['title'], _language);
    final desc = localized(item['desc'], _language);
    final to = '${item['to'] ?? ''}';
    final meta = localized(item['meta'], _language);
    return _surface(padding: EdgeInsets.zero, child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () {
      if (from == 'schedule') _selectedSchedule = title;
      if (from == 'counselors') _selectedCounselor = title;
      if (from == 'seminars') _selectedSeminar = title;
      if (from == 'payment_method') _selectedMethod = title;
      if (to == '@role' || to.startsWith('@lang_')) { _go(to); return; }
      _go(to);
    }, child: Padding(padding: const EdgeInsets.all(21), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(width: 41, height: 41,
          decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(12)),
          child: Icon(_icon(to), color: deepTeal, size: 23)),
        const Spacer(),
        if (meta.isNotEmpty) Flexible(child: Text(meta, textAlign: TextAlign.right, style: const TextStyle(fontSize: 10, color: deepTeal, fontWeight: FontWeight.w700))),
      ]),
      const SizedBox(height: 21),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 16)),
      if (desc.isNotEmpty) ...[const SizedBox(height: 8), Text(desc, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.6, color: muted))],
      const SizedBox(height: 17),
      Row(children: [Text(tr('Lihat selengkapnya', 'Explore'), style: const TextStyle(color: deepTeal, fontSize: 12, fontWeight: FontWeight.w800)), const SizedBox(width: 6), const Icon(Icons.arrow_forward, color: deepTeal, size: 15)]),
    ]))));
  }

  Widget _screenFacts(FlowScreen s) {
    final facts = (s.data['facts'] as List? ?? const []);
    if (facts.isEmpty || s.id.startsWith('breath')) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(top: 20), child: _surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('Rincian', 'Details'), style: const TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 14),
      for (final f in facts) Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle_outline, color: teal, size: 19), const SizedBox(width: 11),
        Expanded(child: Text(localized(f, _language), style: const TextStyle(color: ink, fontSize: 13, height: 1.5))),
      ])),
      if (s.id == 'booking_review') ...[
        const Divider(color: line), Text('${tr('Konselor', 'Counselor')}: $_selectedCounselor'),
        Text('${tr('Jadwal', 'Schedule')}: $_selectedSchedule'),
      ],
      if (s.id == 'payment_transfer') ...[
        const Divider(color: line), Text('${tr('Metode terpilih', 'Selected method')}: $_selectedMethod'),
      ],
    ])));
  }

  Widget _screenActions(FlowScreen s) {
    if (s.actions.isEmpty) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(top: 22), child: Wrap(spacing: 12, runSpacing: 12, children: [for (final a in s.actions)
      a['kind'] == 'secondary'
        ? OutlinedButton.icon(
            onPressed: () => _action(s, '${a['to']}'),
            icon: const Icon(Icons.arrow_back, size: 17),
            label: Text(localized(a['label'], _language)),
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 18)))
        : FilledButton.icon(
            onPressed: () => _action(s, '${a['to']}'),
            icon: const Icon(Icons.arrow_forward, size: 17),
            label: Text(localized(a['label'], _language)),
            style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 18))),
    ]));
  }

  void _action(FlowScreen s, String to) {
    if (s.id == 'breath' && to == 'breath_active') { _startBreathing(); return; }
    _go(to);
  }

  Widget _tag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(25)),
    child: Text(label, style: const TextStyle(color: deepTeal, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.75)));

  Widget _surface({required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(22), Color color = Colors.white}) => Container(
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20), border: Border.all(color: line),
      boxShadow: [BoxShadow(color: const Color(0xFF24445A).withValues(alpha: 0.035), blurRadius: 22, offset: const Offset(0, 10))]),
    padding: padding,
    child: child,
  );

  Widget _successCard(FlowScreen s) => Padding(padding: const EdgeInsets.only(bottom: 18), child: _surface(child: Center(child:
    Column(children: [Container(width: 66, height: 66, decoration: const BoxDecoration(color: pale, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: deepTeal, size: 37)),
      const SizedBox(height: 14), Text(s.local('title', _language), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 20)),
      const SizedBox(height: 8), Text(s.local('subtitle', _language), textAlign: TextAlign.center, style: const TextStyle(color: muted))]))));

  Widget _moodCards(FlowScreen s) => Wrap(spacing: 12, runSpacing: 12, children: [for (final i in s.items)
    SizedBox(width: 230, child: _surface(child: InkWell(onTap: () {
      _selectedMood = localized(i['title'], _language);
      _go('${i['to']}');
    }, child: Row(children: [const Icon(Icons.sentiment_satisfied_alt_outlined, color: deepTeal), const SizedBox(width: 11),
      Expanded(child: Text(localized(i['title'], _language), style: const TextStyle(fontWeight: FontWeight.w800, color: ink)))]))))
  ]);

  Widget _formContent(FlowScreen s) {
    final fields = <Widget>[];
    if (s.id == 'edit_profile') {
      fields.add(_field(tr('Nama lengkap', 'Full name'), _titleInput, hint: _nameInput.text));
      fields.add(_field('Email', _extraInput, hint: accountEmail, enabled: false));
    } else if (s.id == 'journal_editor' || s.id == 'safe_write') {
      fields.add(_field(tr('Judul', 'Title'), _titleInput, hint: tr('Tulis judul...', 'Enter a title...')));
      fields.add(_field(tr('Isi', 'Content'), _bodyInput,
        hint: tr('Ceritakan pengalamanmu...', 'Share your thoughts...'), lines: 6));
    } else if (s.id == 'counselor_add') {
      fields.add(_field(tr('Nama konselor', 'Counselor name'), _titleInput, hint: tr('Nama lengkap', 'Full name')));
      fields.add(_field(tr('Bidang keahlian', 'Specialty'), _bodyInput, hint: tr('Contoh: Manajemen stres', 'Example: Stress management')));
    } else if (s.id == 'seminar_add') {
      fields.add(_field(tr('Judul seminar', 'Seminar title'), _titleInput, hint: tr('Judul acara', 'Event title')));
      fields.add(_field(tr('Deskripsi', 'Description'), _bodyInput, lines: 4, hint: tr('Informasi seminar', 'Seminar information')));
    }
    return _surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ...fields,
      for (final a in s.actions) Padding(padding: const EdgeInsets.only(top: 12), child: SizedBox(width: double.infinity,
        child: (a['kind'] == 'secondary')
          ? OutlinedButton(onPressed: () => _go('${a['to']}'), child: Text(localized(a['label'], _language)))
          : FilledButton(onPressed: () => _saveForm(s.id, '${a['to']}'),
              style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17)), child: Text(localized(a['label'], _language))))),
    ]));
  }

  Widget _field(String label, TextEditingController ctrl, {String hint = '', int lines = 1, bool enabled = true}) => Padding(
    padding: const EdgeInsets.only(bottom: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: ink, fontWeight: FontWeight.w700)), const SizedBox(height: 9),
      TextField(controller: ctrl, enabled: enabled, maxLines: lines, decoration: InputDecoration(hintText: hint)),
    ]));

  Widget _breathIntro() => _surface(child: Column(children: [
    const Icon(Icons.self_improvement, size: 74, color: deepTeal), const SizedBox(height: 11),
    const Text('00:16', style: TextStyle(fontSize: 58, color: deepTeal, fontWeight: FontWeight.w800)),
    Text(tr('4 tahap × 4 hitungan', '4 phases × 4 counts'), style: const TextStyle(color: muted)),
    const SizedBox(height: 20),
    Text(tr('Tarik → Tahan → Hembus → Jeda', 'Inhale → Hold → Exhale → Rest'), textAlign: TextAlign.center,
      style: const TextStyle(color: ink, fontWeight: FontWeight.w700)), const SizedBox(height: 23),
    FilledButton.icon(onPressed: _startBreathing, icon: const Icon(Icons.play_arrow_rounded),
      label: Text(tr('Mulai latihan', 'Start breathing'))),
  ]));

  Widget _breathRunning() {
    final phase = _breathStep ~/ 4;
    final phases = _language == 'id' ? ['Tarik napas', 'Tahan napas', 'Hembuskan perlahan', 'Istirahat']
        : ['Breathe in', 'Hold gently', 'Breathe out slowly', 'Rest'];
    final remaining = 16 - _breathStep;
    final count = 4 - (_breathStep % 4);
    return _surface(child: Center(child: Column(children: [
      _tag('${tr('TAHAP', 'PHASE')} ${phase + 1} / 4'), const SizedBox(height: 18),
      Text(phases[phase], style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 25),
      InkWell(borderRadius: BorderRadius.circular(130), onTap: () => _advanceBreath(manual: true), child: AnimatedContainer(duration: const Duration(milliseconds: 450),
        height: 208, width: 208, decoration: BoxDecoration(shape: BoxShape.circle, color: pale,
          border: Border.all(color: teal, width: 3), boxShadow: [BoxShadow(color: teal.withValues(alpha: 0.14), blurRadius: 40)]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$count', style: const TextStyle(fontSize: 78, color: deepTeal, fontWeight: FontWeight.w800, height: 1)),
          Text(tr('hitungan', 'counts'), style: const TextStyle(color: muted)),
        ]))),
      const SizedBox(height: 30),
      SizedBox(width: 260, child: LinearProgressIndicator(value: _breathStep / 16, minHeight: 7,
        borderRadius: BorderRadius.circular(10), backgroundColor: line, color: teal)),
      const SizedBox(height: 12),
      Text('${tr('Sisa', 'Remaining')}: 00:${remaining.toString().padLeft(2, '0')}', style: const TextStyle(color: muted)),
      const SizedBox(height: 24),
      Wrap(spacing: 12, alignment: WrapAlignment.center, children: [
        OutlinedButton.icon(onPressed: _toggleBreathing, icon: Icon(_breathing ? Icons.pause : Icons.play_arrow),
          label: Text(_breathing ? tr('Jeda', 'Pause') : tr('Lanjut', 'Resume'))),
        OutlinedButton.icon(onPressed: () => _advanceBreath(manual: true), icon: const Icon(Icons.touch_app_outlined),
          label: Text(tr('Tap 1 hitungan', 'Tap 1 count'))),
        TextButton(onPressed: _startBreathing, child: Text(tr('Ulangi', 'Restart'))),
      ]),
    ])));
  }

  Widget _languageCards() => _surface(child: Column(children: [
    const Icon(Icons.language_rounded, size: 42, color: deepTeal), const SizedBox(height: 14),
    for (final lang in ['id', 'en']) Padding(padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(onTap: () => setState(() { _language = lang; _pageId = 'settings'; }),
        shape: RoundedRectangleBorder(side: BorderSide(color: lang == _language ? teal : line), borderRadius: BorderRadius.circular(13)),
        tileColor: lang == _language ? pale : Colors.white,
        leading: Icon(Icons.translate, color: lang == _language ? deepTeal : muted),
        title: Text(lang == 'id' ? 'Bahasa Indonesia' : 'English', style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
        trailing: lang == _language ? const Icon(Icons.check_circle, color: deepTeal) : null)),
  ]));

  Widget _profileCard() => Padding(padding: const EdgeInsets.only(top: 20), child: _surface(child:
    Row(children: [const CircleAvatar(radius: 25, backgroundColor: pale, child: Icon(Icons.person_outline, color: deepTeal)),
      const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_role == 'admin' ? 'Admin MentalCare' : _nameInput.text, style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
        Text(accountEmail, style: const TextStyle(color: muted, fontSize: 12)),
      ]))])));

  Widget _journalList() => _entries(_journalEntries, tr('Belum ada jurnal baru.', 'No new journal entries yet.'));
  Widget _communityList() => _entries(_communityStories, tr('Bagikan cerita pertamamu.', 'Share your first story.'));
  Widget _entries(List<Map<String, String>> entries, String empty) => Padding(
    padding: const EdgeInsets.only(top: 18), child: _surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('Catatan terbaru', 'Recent entries'), style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (entries.isEmpty) Text(empty, style: const TextStyle(color: muted)),
      for (final e in entries) ListTile(title: Text(e['title'] ?? ''), subtitle: Text(e['body'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis)),
    ])));

  Widget _adminPaymentStatus() => Padding(padding: const EdgeInsets.only(top: 18), child: _surface(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(tr('Status transaksi terpilih', 'Selected transaction'), style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    Text(_paymentApproved ? tr('Pembayaran disetujui', 'Payment approved') : _paymentSubmitted
      ? tr('Menunggu keputusan Admin', 'Awaiting admin review') : tr('Belum ada bukti pembayaran baru', 'No new payment evidence'),
      style: const TextStyle(color: muted)),
  ])));

  Widget _userPaymentStatus() => Padding(padding: const EdgeInsets.only(top: 18), child: _surface(child:
    Row(children: [Icon(_paymentApproved ? Icons.verified : Icons.hourglass_empty, color: deepTeal),
      const SizedBox(width: 12), Expanded(child: Text(_paymentApproved ? tr('Pembayaran sudah dikonfirmasi Admin.', 'Payment was confirmed by Admin.')
        : _paymentSubmitted ? tr('Menunggu verifikasi pembayaran.', 'Payment is awaiting review.')
        : tr('Belum ada pembayaran yang dikirim.', 'No payment has been submitted.'), style: const TextStyle(color: ink)))])));

  IconData _icon(String id) {
    switch (id) {
      case 'home': case 'dashboard': return Icons.space_dashboard_outlined;
      case 'breath': case 'breath_active': return Icons.self_improvement_rounded;
      case 'services': return Icons.health_and_safety_outlined;
      case 'safe': case 'safe_thread': return Icons.forum_outlined;
      case 'counselors': case 'counselor_detail': return Icons.support_agent_outlined;
      case 'schedule': case 'bookings': case 'booking_review': return Icons.calendar_month_outlined;
      case 'payment_method': case 'payment_transfer': case 'transactions': return Icons.payments_outlined;
      case 'seminars': case 'seminar_detail': return Icons.school_outlined;
      case 'journal': case 'journal_editor': return Icons.menu_book_outlined;
      case 'mood': return Icons.sentiment_satisfied_alt_outlined;
      case 'profile': case 'users': return Icons.person_outline;
      case 'settings': return Icons.settings_outlined;
      case 'notifications': return Icons.notifications_none_outlined;
      case 'reports': return Icons.insights_outlined;
      case 'language': return Icons.language_outlined;
      case 'help': return Icons.help_outline;
      case 'privacy': return Icons.privacy_tip_outlined;
      default: return Icons.arrow_outward_rounded;
    }
  }
}
