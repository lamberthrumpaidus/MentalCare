import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../core/email_validation.dart';
import '../state.dart';
import '../widgets/common.dart';
import '../widgets/install_button.dart';
import 'research.dart';

class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});
  @override
  Widget build(BuildContext context) {
    final a=AppScope.of(context);
    return Scaffold(body: SafeArea(child: PaddedScroll(maxWidth:476,children: [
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
      const InstallMentalCareButton(),
      Center(child: TextButton.icon(icon:const Icon(Icons.menu_book_outlined),onPressed:()=>openPage<void>(context,const ResearchLibrary()),label:Text(a.l('Baca jurnal ilmiah','Read scientific research')))),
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
  String? _error;
  @override
  void initState() {
    super.initState();
    _email.text = widget.initialEmail ?? '';
  }
  @override void dispose(){_email.dispose();_password.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(appBar:AppBar(),body:SafeArea(child:PaddedScroll(maxWidth:476,children:[
      const SizedBox(height:12),
      const Center(child: Flower(size:58)),
      const SizedBox(height:8),
      const Center(child: Text('MentalCare',style:TextStyle(color:MC.deepTeal,fontSize:26,fontWeight:FontWeight.w800))),
      const SizedBox(height:22),
      Center(child:Text(widget.role=='admin'?a.l('Portal Admin','Admin portal'):a.l('Masuk','Sign in'),
        textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineSmall)),
      const SizedBox(height:18),
      MCPanel(child:Form(key:_form,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        if(_error!=null) ...[ _AuthMessage(_error!),const SizedBox(height:14)],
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
          FocusScope.of(context).unfocus();
          setState((){_submitting=true;_error=null;});
          try {
            final error=await a.signIn(widget.role,_email.text,_password.text);
            if(!context.mounted)return;
            if(error!=null){setState(()=>_error=error);}else{Navigator.of(context).pop();}
          }catch(e){
            if(mounted)setState(()=>_error=a.l('Gagal masuk. Coba kembali.', 'Sign in failed. Try again.'));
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
              setState(()=>_error=null);
            },
            child:Text(a.l('Belum punya akun? Daftar',
              'New here? Sign up')),
          )),
          if (a.isCloud) ...[
            Center(child:TextButton(
              onPressed:_submitting?null:()=>_showEmailActionDialog(context, isReset: true),
              child:Text(a.l('Lupa kata sandi?','Forgot password?')),
            )),
            if(_error!=null) Center(child:TextButton(
              onPressed:_submitting?null:()=>_showEmailActionDialog(context, isReset: false),
              child:Text(a.l('Kirim ulang verifikasi','Resend verification')),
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
          scrollable: true,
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


/// User registration; server-side authorization controls all administrator access.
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
  String? _error;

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
      appBar: AppBar(),
      body: SafeArea(child: PaddedScroll(maxWidth:476,children: [
        const Center(child: Flower(size: 54)),
        const SizedBox(height: 8),
        const Center(child: Text('MentalCare',style:TextStyle(color:MC.deepTeal,fontSize:24,fontWeight:FontWeight.w800))),
        const SizedBox(height: 20),
        Center(child: Text(a.l('Buat akun', 'Create account'),
          style: Theme.of(context).textTheme.headlineSmall)),
        const SizedBox(height: 18),
        MCPanel(child: Form(key: _form, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if(_error!=null) ...[_AuthMessage(_error!),const SizedBox(height:14)],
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
                FocusScope.of(context).unfocus();
                setState((){_saving=true;_error=null;});
                try {
                  final error = await a.registerUser(
                    _name.text.trim(), _email.text.trim(), _password.text);
                  if (!context.mounted) return;
                  if (error != null) {
                    setState(()=>_error=error);
                  } else {
                    final email=_email.text.trim().toLowerCase();
                    _password.clear();_confirm.clear();
                    if(a.isCloud) await openPage<void>(context,_CheckEmailPage(email:email));
                    if(context.mounted) Navigator.of(context).pop(email);
                  }
                } catch (_) {
                  if (mounted) setState(()=>_error=a.l('Pendaftaran gagal. Coba kembali.','Registration failed. Please retry.'));
                } finally {
                  if (mounted) setState(() => _saving = false);
                }
              },
              icon: _saving?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.arrow_forward_rounded),
              label: Text(_saving ? a.l('Memproses...', 'Processing...')
                : a.l('Daftar', 'Sign up')),
            ),
            const SizedBox(height:8),
            Center(child:TextButton(onPressed:_saving?null:()=>Navigator.pop(context),child:Text(a.l('Sudah punya akun? Masuk','Already have an account? Sign in')))),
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
      body: SafeArea(child: PaddedScroll(maxWidth:476,children: [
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
                  if(err!=null) toast(context,err);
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


class _AuthMessage extends StatelessWidget {
  const _AuthMessage(this.message,{this.error=true});
  final String message;
  final bool error;
  @override Widget build(BuildContext context)=>Container(
    width:double.infinity,padding:const EdgeInsets.all(12),
    decoration:BoxDecoration(color:error?const Color(0xFFFFF1F0):MC.mint,borderRadius:BorderRadius.circular(12)),
    child:Text(message,style:TextStyle(fontSize:13,height:1.45,color:error?const Color(0xFF9C2929):MC.deepTeal)));
}

class _CheckEmailPage extends StatefulWidget {
  const _CheckEmailPage({required this.email});
  final String email;
  @override State<_CheckEmailPage> createState()=>_CheckEmailPageState();
}
class _CheckEmailPageState extends State<_CheckEmailPage>{
  bool busy=false,failed=false;
  String? message;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(appBar:AppBar(),body:SafeArea(child:PaddedScroll(maxWidth:476,children:[
      const SizedBox(height:20),
      const Center(child:Flower(size:54)),
      const SizedBox(height:20),
      MCPanel(child:Column(children:[
        const CircleAvatar(radius:32,backgroundColor:MC.mint,child:Icon(Icons.mark_email_unread_outlined,color:MC.deepTeal,size:30)),
        const SizedBox(height:20),
        Text(a.l('Periksa email Anda','Check your email'),style:Theme.of(context).textTheme.headlineSmall,textAlign:TextAlign.center),
        const SizedBox(height:12),
        Text(a.l('Buka tautan verifikasi untuk mengaktifkan akun.','Open the verification link to activate your account.'),textAlign:TextAlign.center),
        const SizedBox(height:10),
        SelectableText(widget.email,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w700,color:MC.deepTeal)),
        const SizedBox(height:20),
        if(message!=null)...[_AuthMessage(message!,error:failed),const SizedBox(height:12)],
        FilledButton(onPressed:()=>Navigator.pop(context),child:Text(a.l('Kembali ke Masuk','Back to sign in'))),
        const SizedBox(height:6),
        TextButton(onPressed:busy?null:()async{
          setState(()=>busy=true);
          try{
            final error=await a.resendVerification(widget.email);
            if(mounted)setState((){failed=error!=null;message=error??a.l('Periksa kembali kotak masuk atau folder spam.','Check your inbox or spam folder again.');});
          }catch(_){if(mounted)setState((){failed=true;message=a.l('Pengiriman belum berhasil. Coba kembali.','Unable to send. Try again.');});}
          finally{if(mounted)setState(()=>busy=false);}
        },child:Text(busy?a.l('Mengirim...','Sending...'):a.l('Kirim ulang email','Resend email'))),
      ])),
    ])));
  }
}


class EmailActionPage extends StatefulWidget {
  const EmailActionPage({super.key});
  @override State<EmailActionPage> createState()=>_EmailActionPageState();
}
class _EmailActionPageState extends State<EmailActionPage>{
  bool busy=false;
  String? error;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context), recovery=a.emailAction=='recovery';
    return Scaffold(body:SafeArea(child:PaddedScroll(maxWidth:476,children:[
      const SizedBox(height:36),const Center(child:Flower(size:64)),const SizedBox(height:16),
      MCPanel(child:Column(children:[
        CircleAvatar(radius:32,backgroundColor:MC.mint,child:Icon(recovery?Icons.lock_reset:Icons.mark_email_read_outlined,size:32,color:MC.deepTeal)),
        const SizedBox(height:20),
        Text(recovery?a.l('Pulihkan akun','Recover account'):a.l('Konfirmasi email','Confirm email'),style:Theme.of(context).textTheme.headlineSmall,textAlign:TextAlign.center),
        const SizedBox(height:12),
        Text(recovery?a.l('Lanjutkan untuk membuat kata sandi baru.','Continue to create a new password.'):a.l('Konfirmasikan alamat email Anda untuk mengaktifkan akun.','Confirm your email to activate your account.'),textAlign:TextAlign.center),
        const SizedBox(height:20),
        if(error!=null)...[_AuthMessage(error!),const SizedBox(height:12)],
        FilledButton(onPressed:busy?null:()async{
          setState((){busy=true;error=null;});
          final result=await a.verifyEmailAction();
          if(mounted)setState((){busy=false;error=result;});
        },child:Text(busy?a.l('Memeriksa...','Checking...'):recovery?a.l('Lanjutkan','Continue'):a.l('Verifikasi email','Verify email'))),
        TextButton(onPressed:busy?null:()async{await a.leaveEmailAction();},child:Text(a.l('Kembali','Back'))),
      ])),
    ])));
  }
}
class AuthSuccessPage extends StatelessWidget{
  const AuthSuccessPage({super.key,required this.passwordChanged});
  final bool passwordChanged;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(body:SafeArea(child:PaddedScroll(maxWidth:476,children:[
      const SizedBox(height:44),const Center(child:Flower(size:64)),const SizedBox(height:20),
      MCPanel(child:Column(children:[
        const CircleAvatar(radius:38,backgroundColor:MC.mint,child:Icon(Icons.check_circle_outline_rounded,size:42,color:MC.deepTeal)),
        const SizedBox(height:22),
        Text(passwordChanged?a.l('Kata sandi berhasil diperbarui!','Password updated!'):a.l('Hore! Email terverifikasi','Your email is verified!'),style:Theme.of(context).textTheme.headlineSmall,textAlign:TextAlign.center),
        const SizedBox(height:12),
        Text(passwordChanged?a.l('Masuk kembali menggunakan kata sandi baru.','Sign in with your new password.'):a.l('Akun MentalCare Anda sudah aktif. Silakan masuk.','Your MentalCare account is active. Please sign in.'),textAlign:TextAlign.center),
        const SizedBox(height:24),
        FilledButton(onPressed:()async{
          final navigator=Navigator.of(context);
          await a.leaveEmailAction();
          if(navigator.mounted) await navigator.push<void>(MaterialPageRoute(builder:(_)=>const LoginPage(role:'user')));
        },child:Text(a.l('Masuk ke MentalCare','Sign in to MentalCare'))),
      ])),
    ])));
  }
}
