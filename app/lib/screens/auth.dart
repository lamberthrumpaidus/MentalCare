import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../core/email_validation.dart';
import '../state.dart';
import '../widgets/common.dart';

class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});
  @override
  Widget build(BuildContext context) {
    final a=AppScope.of(context);
    return Scaffold(body: SafeArea(child: PaddedScroll(maxWidth:560,children: [
      const SizedBox(height: 48),
      const Center(child: Flower(size: 128)),
      const SizedBox(height: 3),
      const Center(child: Text('MentalCare',
        style: TextStyle(fontSize: 31, color: MC.deepTeal, fontWeight: FontWeight.w800))),
      const SizedBox(height: 8),
      Center(child: Text(a.l('Tempat aman untuk kesehatan mental mahasiswa.', 'A safe space for student mental wellbeing.'),
        textAlign: TextAlign.center, style: const TextStyle(color:MC.muted))),
      const SizedBox(height: 34),
      MCPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(a.l('Pilih jenis akun','Choose account type'),
          style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 18),
        FeatureTile(title: a.l('Pengguna','User'),
          subtitle: a.l('Konseling, jurnal, seminar, dan Ruang Aman.',
            'Counseling, journal, seminars and Safe Space.'),
          onTap: () => openPage<void>(context, const LoginPage(role: 'user'))),
        FeatureTile(title:'Admin',
          subtitle:a.l('Kelola konselor, seminar, dan transaksi.',
            'Manage counselors, seminars and transactions.'),
          onTap: () => openPage<void>(context, const LoginPage(role:'admin'))),
      ])),
      const SizedBox(height: 12),
      Center(child: TextButton.icon(
        icon: const Icon(Icons.person_add_alt_1_outlined),
        onPressed: () async {
          final newEmail = await openPage<String>(context, const RegisterPage());
          if (!context.mounted || newEmail == null) return;
          await openPage<void>(context, LoginPage(role: 'user', initialEmail: newEmail));
        },
        label: Text(a.l('Buat akun Pengguna', 'Create User account')),
      )),
      Center(child: Text(a.l('Prototipe akademik. Gunakan data fiktif, bukan informasi pribadi atau transaksi nyata.', 'Academic prototype. Use fictional data, not private information or real transactions.'),textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodySmall)),
      Center(child: TextButton.icon(
        onPressed: () => a.changeLanguage(a.isEnglish?'id':'en'),
        icon: const Icon(Icons.language_rounded),
        label: Text(a.isEnglish?'Bahasa Indonesia':'English'),
      )),
    ])));
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.role, this.initialEmail});
  final String role;
  final String? initialEmail;
  @override
  State<LoginPage> createState()=>_LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final _form=GlobalKey<FormState>();
  final _email=TextEditingController();
  final _password=TextEditingController();
  bool _reveal=false;
  bool _submitting=false;
  @override
  void initState() {
    super.initState();
    _email.text = widget.initialEmail ?? '';
  }
  @override void dispose(){_email.dispose();_password.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(appBar:AppBar(),body:SafeArea(child:PaddedScroll(maxWidth:560,children:[
      const Center(child: Flower(size:85)),
      const SizedBox(height:5),
      const Center(child: Text('MentalCare',style:TextStyle(color:MC.deepTeal,fontSize:26,fontWeight:FontWeight.w800))),
      const SizedBox(height:32),
      Center(child:Text(a.l('Masuk sebagai ${widget.role=='admin'?'Admin':'Pengguna'}',
        'Sign in as ${widget.role=='admin'?'Admin':'User'}'),
        style:Theme.of(context).textTheme.headlineSmall)),
      const SizedBox(height:23),
      MCPanel(child:Form(key:_form,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        TagPill(widget.role=='admin'?'Admin':a.l('Pengguna','User')),
        const SizedBox(height:18),
        FormText('Email',controller:_email,hint:a.l('Masukkan alamat email','Enter email address'),keyboardType:TextInputType.emailAddress,
          validator:(v)=>!EmailValidation.validSyntax(v??'')?a.l('Masukkan email yang valid.','Enter a valid email address.'):null),
        Text(a.l('Kata sandi','Password'),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w700)),
        const SizedBox(height:8),
        TextFormField(controller:_password,obscureText:!_reveal,autocorrect:false,enableSuggestions:false,
          validator:(v)=>v==null||v.isEmpty?a.l('Masukkan kata sandi','Enter password'):null,
          decoration:InputDecoration(hintText:a.l('Masukkan kata sandi','Enter password'),
            suffixIcon:IconButton(tooltip:_reveal?'Sembunyikan':'Lihat',
              icon:Icon(_reveal?Icons.visibility_off_outlined:Icons.visibility_outlined),
              onPressed:()=>setState(()=>_reveal=!_reveal)))),
        const SizedBox(height:22),
        FilledButton(onPressed:_submitting?null:()async{
          if(!_form.currentState!.validate())return;
          setState(()=>_submitting=true);
          try {
            final error=await a.signIn(widget.role,_email.text,_password.text);
            if(!context.mounted)return;
            if(error!=null){toast(context,error);}else{Navigator.of(context).pop();}
          }catch(e){
            if(context.mounted)toast(context,a.l('Gagal masuk. Coba kembali.', 'Sign in failed. Try again.'));
          }finally{if(mounted)setState(()=>_submitting=false);}
        },child:Text(_submitting?a.l('Memeriksa...', 'Checking...'):a.l('Masuk','Sign In'))),
        if (widget.role == 'user') ...[
          const SizedBox(height:12),
          Center(child:TextButton(
            onPressed:_submitting?null:()async{
              final newEmail=await openPage<String>(context,const RegisterPage());
              if(newEmail==null||!mounted)return;
              _email.text=newEmail;
              _password.clear();
              setState(()=>_reveal=false);
              toast(context,a.isCloud ? a.l('Periksa kotak masuk dan verifikasi email sebelum masuk.',
                'Check your inbox and confirm your email before signing in.') : a.l('Akun berhasil dibuat. Silakan masuk.','Account created. Please sign in.'));
            },
            child:Text(a.l('Belum punya akun? Buat Akun',
              'New here? Create an account')),
          )),
          if (a.isCloud) ...[
            Center(child:TextButton(
              onPressed:_submitting?null:()=>_showEmailActionDialog(context, isReset: true),
              child:Text(a.l('Lupa kata sandi?','Forgot password?')),
            )),
            Center(child:TextButton(
              onPressed:_submitting?null:()=>_showEmailActionDialog(context, isReset: false),
              child:Text(a.l('Kirim ulang email verifikasi','Resend verification email')),
            )),
          ],
        ],
      ]))),

    ])));
  }

  Future<void> _showEmailActionDialog(BuildContext context, {required bool isReset}) async {
    final a = AppScope.of(context);
    final controller = TextEditingController(text: _email.text.trim());
    final formKey = GlobalKey<FormState>();
    bool sending = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isReset
            ? a.l('Atur Ulang Kata Sandi', 'Reset Password')
            : a.l('Kirim Ulang Verifikasi', 'Resend Verification')),
          content: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(isReset
                ? a.l('Masukkan email akun Anda untuk menerima tautan pengaturan ulang kata sandi.',
                    'Enter your account email to receive a password reset link.')
                : a.l('Masukkan email yang didaftarkan untuk menerima ulang tautan verifikasi.',
                    'Enter your registered email to resend the verification link.')),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: a.l('Alamat email aktif', 'Active email address')),
                validator: (v) => !EmailValidation.allowedRegistration(v ?? '')
                  ? a.l('Masukkan email pengguna yang valid.', 'Enter a valid user email.')
                  : null,
              ),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(ctx),
              child: Text(a.l('Batal', 'Cancel')),
            ),
            FilledButton(
              onPressed: sending ? null : () async {
                if (!formKey.currentState!.validate()) return;
                setDialogState(() => sending = true);
                final err = isReset
                  ? await a.requestPasswordReset(controller.text)
                  : await a.resendVerification(controller.text);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!context.mounted) return;
                toast(context, err ?? (isReset
                  ? a.l('Jika email terdaftar, tautan pengaturan ulang kata sandi telah dikirim.',
                      'If the email is registered, a password reset link has been sent.')
                  : a.l('Jika email belum terverifikasi, tautan verifikasi baru telah dikirim.',
                      'If unverified, a new verification link has been sent.')));
              },
              child: Text(sending ? a.l('Mengirim...', 'Sending...') : a.l('Kirim', 'Send')),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }
}


/// Form pendaftaran lokal khusus Pengguna; tidak menambahkan hak akses Admin.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value, bool english) {
    if (!EmailValidation.allowedRegistration(value ?? '')) {
      return english ? 'Enter a valid personal or institutional email.'
        : 'Gunakan email pribadi atau institusi yang valid.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final a = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.l('Buat Akun Pengguna', 'Create User Account'))),
      body: SafeArea(child: PaddedScroll(maxWidth:560,children: [
        const Center(child: Flower(size: 86)),
        const SizedBox(height: 10),
        Center(child: Text(a.l('Mulai bersama MentalCare', 'Start with MentalCare'),
          style: Theme.of(context).textTheme.headlineSmall)),
        const SizedBox(height: 8),
        Center(child: Text(a.l('Isi data berikut untuk membuat akun pribadi.',
          'Enter your details to create a personal account.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: MC.muted))),
        const SizedBox(height: 24),
        MCPanel(child: Form(key: _form, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TagPill(a.l('Pengguna', 'User')),
            const SizedBox(height: 16),
            FormText(a.l('Nama lengkap', 'Full name'), controller: _name,
              hint: a.l('Nama kamu', 'Your full name'),
              validator: (v) {
                final text = (v ?? '').trim();
                if (text.length < 3) return a.l('Nama minimal 3 karakter.',
                  'Name must be at least 3 characters.');
                if (text.length > 80) return a.l('Nama maksimal 80 karakter.',
                  'Name can be at most 80 characters.');
                return null;
              }),
            FormText('Email', controller: _email, keyboardType: TextInputType.emailAddress,
              hint: a.l('Alamat email aktif','Active email address'), validator: (v) => _validateEmail(v, a.isEnglish)),
            Text(a.l('Kata sandi', 'Password'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            TextFormField(controller: _password, obscureText: !_showPassword,
              autocorrect: false, enableSuggestions: false,
              textInputAction: TextInputAction.next,
              validator: (v) => (v ?? '').length < 8 || (v ?? '').length > 128
                ? a.l('Gunakan 8–128 karakter.', 'Use 8–128 characters.') : null,
              decoration: InputDecoration(
                hintText: a.l('Minimal 8 karakter', 'At least 8 characters'),
                suffixIcon: IconButton(
                  tooltip: a.l('Lihat atau sembunyikan sandi', 'Show or hide password'),
                  icon: Icon(_showPassword ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
              )),
            const SizedBox(height: 18),
            Text(a.l('Konfirmasi kata sandi', 'Confirm password'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            TextFormField(controller: _confirm, obscureText: !_showConfirm,
              autocorrect: false, enableSuggestions: false,
              validator: (v) => v != _password.text
                ? a.l('Konfirmasi sandi belum sama.', 'Passwords do not match.') : null,
              decoration: InputDecoration(
                hintText: a.l('Ulangi kata sandi', 'Repeat your password'),
                suffixIcon: IconButton(
                  tooltip: a.l('Lihat atau sembunyikan konfirmasi', 'Show or hide confirmation'),
                  icon: Icon(_showConfirm ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showConfirm = !_showConfirm),
                ),
              )),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : () async {
                if (!_form.currentState!.validate()) return;
                setState(() => _saving = true);
                try {
                  final error = await a.registerUser(
                    _name.text.trim(), _email.text.trim(), _password.text);
                  if (!context.mounted) return;
                  if (error != null) {
                    toast(context, error);
                  } else {
                    if(a.isCloud) await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
                      title:Text(a.l('Verifikasi email','Verify email')),
                      content:Text(a.l('Jika alamat dapat didaftarkan, tautan konfirmasi akan dikirim. Buka tautan tersebut sebelum masuk.','If the address can be registered, a confirmation link will be sent. Open it before signing in.')),
                      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(a.l('Mengerti','OK')))]));
                    if(context.mounted) Navigator.of(context).pop(_email.text.trim().toLowerCase());
                  }
                } catch (_) {
                  if (context.mounted) toast(context, a.l(
                    'Akun gagal disimpan. Silakan coba lagi.',
                    'Account could not be saved. Please retry.'));
                } finally {
                  if (mounted) setState(() => _saving = false);
                }
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(_saving ? a.l('Menyimpan...', 'Saving...')
                : a.l('Buat Akun', 'Create Account')),
            ),
            const SizedBox(height: 12),
            Center(child: Text(a.l(
              'Akun Admin tidak dapat dibuat melalui halaman ini.',
              'Admin accounts cannot be created on this page.'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall)),
          ],
        ))),
      ])),
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});
  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.l('Atur Ulang Kata Sandi', 'Reset Password'))),
      body: SafeArea(child: PaddedScroll(maxWidth:560,children: [
        const Center(child: Flower(size: 85)),
        const SizedBox(height: 12),
        Center(child: Text(a.l('Buat Kata Sandi Baru', 'Create New Password'),
          style: Theme.of(context).textTheme.headlineSmall)),
        const SizedBox(height: 20),
        MCPanel(child: Form(key: _form, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.l('Kata sandi baru', 'New password'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _password,
              obscureText: !_showPassword,
              autocorrect: false,
              enableSuggestions: false,
              validator: (v) => (v ?? '').length < 8 || (v ?? '').length > 128
                ? a.l('Gunakan 8–128 karakter.', 'Use 8–128 characters.') : null,
              decoration: InputDecoration(
                hintText: a.l('Minimal 8 karakter', 'At least 8 characters'),
                suffixIcon: IconButton(
                  icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(a.l('Konfirmasi kata sandi baru', 'Confirm new password'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirm,
              obscureText: !_showConfirm,
              autocorrect: false,
              enableSuggestions: false,
              validator: (v) => v != _password.text
                ? a.l('Konfirmasi sandi belum sama.', 'Passwords do not match.') : null,
              decoration: InputDecoration(
                hintText: a.l('Ulangi kata sandi baru', 'Repeat new password'),
                suffixIcon: IconButton(
                  icon: Icon(_showConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showConfirm = !_showConfirm),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : () async {
                if (!_form.currentState!.validate()) return;
                setState(() => _saving = true);
                try {
                  final err = await a.completePasswordReset(_password.text);
                  if (!context.mounted) return;
                  toast(context, err ?? a.l(
                    'Kata sandi berhasil diperbarui. Silakan masuk kembali.',
                    'Password updated. Please sign in again.'));
                } finally {
                  if (mounted) setState(() => _saving = false);
                }
              },
              child: Text(_saving ? a.l('Menyimpan...', 'Saving...') : a.l('Simpan Kata Sandi', 'Save Password')),
            ),
          ],
        ))),
      ])),
    );
  }
}
