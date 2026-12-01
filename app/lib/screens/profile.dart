import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'booking.dart';
import 'journal.dart';
import 'seminars.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),isAdmin=a.isAdmin;
    return ContentPage(title:a.l('Profil Akun','Account Profile'),body:PaddedScroll(children:[
      PageIntro(isAdmin?a.l('Profil Admin','Admin Profile'):a.l('Profil Saya','My Profile'),
        a.l('Kelola akun dan preferensi Anda.','Manage account and preferences.')),
      MCPanel(child:Column(children:[
        CircleAvatar(key:const ValueKey('profile-photo-preview'),radius:48,backgroundColor:MC.mint,foregroundImage:a.avatar==null?null:MemoryImage(a.avatar!),child:a.avatar==null?const Icon(Icons.person_outline_rounded,size:42,color:MC.deepTeal):null),
        const SizedBox(height:14),
        Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(a.fullName ?? (isAdmin ? 'Admin' : a.l('Pengguna MentalCare', 'MentalCare User')),
            style:Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:5),Text(a.email??'',style:const TextStyle(color:MC.muted)),
        ])),
      ]),
      ])),
      const SizedBox(height:19),
      FeatureTile(title:a.l('Edit Profil','Edit Profile'), subtitle:a.l('Perbarui nama dan foto profil.','Update your name and profile photo.'),
        onTap:()=>openPage<void>(context,const EditProfilePage())),
      FeatureTile(title:a.l('Notifikasi','Notifications'), subtitle:a.l('Pembaruan status layanan.','Service status updates.'),
        onTap:()=>openPage<void>(context,const NotificationsPage())),
      if(!isAdmin)...[
        FeatureTile(title:a.l('Jurnal kesehatan mental','Mental health readings'),
          subtitle:a.l('Baca artikel, favorit, dan riwayat bacaan.','Read articles and manage favorites and reading history.'),
          onTap:()=>openPage<void>(context,const JournalPage())),
        FeatureTile(title:a.l('Riwayat pemesanan','Booking history'),
          subtitle:a.l('Lihat status pembayaran konseling.','View counseling payment status.'),
          onTap:()=>openPage<void>(context,const MyBookingsPage())),
        FeatureTile(title:a.l('Seminar Saya','My seminars'),
          subtitle:a.l('Lihat kegiatan yang sudah didaftarkan.','View registered events.'),
          onTap:()=>openPage<void>(context,const MySeminarsPage())),
        FeatureTile(title:a.l('Privasi & Ruang Aman','Privacy & Safe Space'),
          subtitle:a.l('Ketahui perlindungan dan batasan data.','Understand data protections and limitations.'),
          onTap:()=>openPage<void>(context,const PrivacyPage())),
        FeatureTile(title:a.l('Pusat bantuan','Help center'),
          subtitle:a.l('Informasi cara menggunakan MentalCare.','How to use MentalCare.'),
          onTap:()=>openPage<void>(context,const HelpPage())),
      ],
      FeatureTile(title:a.l('Pengaturan bahasa','Language settings'),
        subtitle:a.l('Bahasa Indonesia atau English.','Indonesian or English.'),
        icon:Icons.language_outlined,onTap:()=>openPage<void>(context,const LanguagePage())),
      const SizedBox(height:9),
      OutlinedButton.icon(icon:const Icon(Icons.logout),
        onPressed:()async{try{await a.signOut();if(context.mounted)Navigator.of(context).pop();}catch(_){if(context.mounted)toast(context,a.l('Gagal keluar. Coba kembali.','Could not sign out. Try again.'));}},
        label:Text(a.l('Keluar akun','Log out'))),
      const SizedBox(height:12),
      Text(a.isCloud?a.l('Data akun disinkronkan melalui server.','Account data is synchronized through the server.'):a.l('Data aplikasi tersimpan pada perangkat ini. Hindari menyimpan informasi sensitif.',
        'App data is stored on this device. Avoid storing sensitive information.'),
        style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center),
    ]));
  }
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Bahasa Aplikasi','App Language'),body:PaddedScroll(children:[
      PageIntro(a.l('Pilih Bahasa','Choose Language'),
        a.l('Pilih bahasa sesuai preferensi Anda.','Choose the language you prefer.')),
      MCPanel(child:Column(children:[
        const CircleAvatar(radius:35,backgroundColor:MC.mint,
          child:Icon(Icons.language_rounded,size:37,color:MC.deepTeal)),
        const SizedBox(height:18),
        RadioListTile<String>(title:const Text('Bahasa Indonesia'),subtitle:const Text('Indonesia · ID'),
          value:'id',groupValue:a.language,onChanged:(v){if(v!=null)a.changeLanguage(v);}),
        const Divider(),
        RadioListTile<String>(title:const Text('English'),subtitle:const Text('English · EN'),
          value:'en',groupValue:a.language,onChanged:(v){if(v!=null)a.changeLanguage(v);}),
      ])),
      const SizedBox(height:16),
      FilledButton(onPressed:()=>Navigator.pop(context),
        child:Text(a.l('Selesai','Done'))),
    ]));
  }
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Pusat Bantuan','Help Center'),body:PaddedScroll(children:[
      PageIntro(a.l('Ada yang bisa dibantu?','How can we help?'),
        a.l('Panduan singkat menggunakan MentalCare.','Quick guide to MentalCare.')),
      MCPanel(child:Column(children:[
        ExpansionTile(title:Text(a.l('Bagaimana memesan konseling?','How do I book counseling?')),
          children:[Padding(padding:const EdgeInsets.all(14),child:Text(a.l(
            'Buka Layanan → Konseling → pilih konselor dan jadwal → lanjutkan pembayaran.',
            'Open Services → Counseling → choose a counselor and time → proceed to payment.')))]),
        ExpansionTile(title:Text(a.l('Bagaimana mengirim bukti pembayaran?','How do I submit payment proof?')),
          children:[Padding(padding:const EdgeInsets.all(14),child:Text(a.l(
            'Buka detail pemesanan, gunakan Ambil/Pilih Foto, lalu tekan Kirim Bukti Pembayaran.',
            'Open booking details, choose Take/Choose Photo, then Submit Payment Proof.')))]),
        ExpansionTile(title:Text(a.l('Di mana data saya disimpan?','Where is my data stored?')),
          children:[Padding(padding:const EdgeInsets.all(14),child:Text(a.l(
            a.isCloud?'Data layanan dan akun disimpan pada server dengan pembatasan akses.':'Data tersimpan secara lokal di perangkat aplikasi.',
            a.isCloud?'Account and service data is stored through Supabase. Use fictional prototype data.':'Data is stored locally on this device.')))]),
      ])),
    ]));
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override State<EditProfilePage> createState()=>_EditProfilePageState();
}
class _EditProfilePageState extends State<EditProfilePage> {
  final name = TextEditingController();
  bool initialized = false;
  bool busy = false;
  @override void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) { name.text = AppScope.of(context).fullName ?? ''; initialized = true; }
  }
  @override void dispose() { name.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final a = AppScope.of(context);
    return ContentPage(title:a.l('Edit Profil','Edit Profile'),body:PaddedScroll(children:[
      MCPanel(child:Column(children:[
        const ProfilePhotoEditor(),
        const SizedBox(height:16),
        TextField(controller:name,decoration:InputDecoration(labelText:a.l('Nama lengkap','Full name'))),
        const SizedBox(height:12),Text(a.email??''),const SizedBox(height:16),
        FilledButton(onPressed:busy?null:()async{
          if(name.text.trim().length<3||name.text.trim().length>80){toast(context,a.l('Nama lengkap harus terdiri dari 3–80 karakter.','Full name must contain 3–80 characters.'));return;}
          setState(()=>busy=true);
          try {await a.updateFullName(name.text); if(context.mounted){toast(context,a.l('Profil berhasil diperbarui.','Profile updated.'));Navigator.pop(context);}}
          catch(e){if(context.mounted)toast(context,a.l('Gagal menyimpan profil.','Could not save profile.'));}
          finally{if(mounted)setState(()=>busy=false);}
        },child:Text(a.l('Simpan','Save'))),
      ])),
    ]));
  }
}
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override Widget build(BuildContext context) {
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Notifikasi','Notifications'),body:FutureBuilder<List<List<Map<String,Object?>>>>(
      future:Future.wait([a.repo.bookings(email:a.isAdmin?null:a.email),
        if(!a.isAdmin) a.repo.seminarSignups(a.email!)]),
      builder:(ctx,s){
        if(s.hasError)return EmptyView(a.l('Gagal memuat notifikasi.','Could not load notifications.'));
        if(!s.hasData)return const Center(child:CircularProgressIndicator());
        final rows=s.data!;
        return PaddedScroll(children:[
          for(final r in rows[0]) ListTile(title:Text(txt(r,'counselor_name')),
            subtitle:Text('${txt(r,'schedule')} · ${txt(r,'status')}'),
            onTap:a.isAdmin?null:()=>openPage<void>(context,BookingPaymentPage(bookingId:number(r,'id')))),
          if(!a.isAdmin) for(final r in rows[1]) FeatureTile(title:txt(r,'seminar_title'),
            subtitle:a.l('Tiket seminar terdaftar.','Seminar registration confirmed.'),
            onTap:()=>openPage<void>(context,const MySeminarsPage())),
          if(rows.every((r)=>r.isEmpty)) EmptyView(a.l('Belum ada notifikasi.','No notifications yet.')),
        ]);
      }));
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Privasi & Ruang Aman','Privacy & Safe Space'),body:PaddedScroll(children:[
      PageIntro(a.l('Privasi data','Data privacy'),a.l('Pahami pengelolaan dan perlindungan data akun Anda.','Understand how your account data is handled and protected.')),
      MCPanel(child:Text(a.isCloud?a.l('Riwayat bacaan, favorit, dan catatan suasana hati dibatasi berdasarkan akun. Admin mengelola konten bacaan, bukan catatan pribadi. Hindari memasukkan informasi sensitif atau bukti pembayaran asli.','Reading history, favorites and mood are restricted to the account. Admin manages reading content, not private entries. Avoid submitting sensitive information or real payment receipts.'):a.l('Riwayat bacaan, favorit, dan suasana hati ditampilkan berdasarkan akun. Namun penyimpanan lokal bukan batas keamanan produksi; pengguna perangkat dapat mengakses data browser atau berkas lokal. Jangan masukkan catatan sensitif, bukti pembayaran asli, atau identitas nyata.',
      'Mood, reading history and favorites are scoped to the account. Local storage is not a production security boundary; device users may access browser or local files. Do not enter sensitive notes, real payment evidence or real identities.'))),
    ]));
  }
}


class ProfilePhotoEditor extends StatefulWidget {
  const ProfilePhotoEditor({super.key});
  @override State<ProfilePhotoEditor> createState()=>_ProfilePhotoEditorState();
}
class _ProfilePhotoEditorState extends State<ProfilePhotoEditor> {
  bool busy=false;
  Future<void> pickAvatar() async {
    final a=AppScope.of(context);
    setState(()=>busy=true);
    try {
      final photo=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:1024,maxHeight:1024,imageQuality:90);
      if(photo==null||!mounted)return;
      await a.updateAvatar(await photo.readAsBytes());
      if(mounted)toast(context,a.l('Foto profil berhasil diperbarui.','Profile photo updated.'));
    } catch (_) {
      if(mounted)toast(context,a.l('Foto belum berhasil disimpan. Pilih gambar lain atau periksa koneksi.','Could not save photo. Choose another image or check your connection.'));
    } finally {if(mounted)setState(()=>busy=false);}
  }

  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Column(children:[
      Semantics(button:true,label:a.l('Ubah foto profil','Change profile photo'),child:InkWell(onTap:busy?null:pickAvatar,borderRadius:BorderRadius.circular(48),child:Stack(alignment:Alignment.bottomRight,children:[
        CircleAvatar(radius:48,backgroundColor:MC.mint,foregroundImage:a.avatar==null?null:MemoryImage(a.avatar!),child:a.avatar==null?const Icon(Icons.person_outline_rounded,size:42,color:MC.deepTeal):null),
        const CircleAvatar(radius:15,backgroundColor:MC.deepTeal,child:Icon(Icons.camera_alt_outlined,color:Colors.white,size:17)),
      ]))),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:busy?null:pickAvatar,icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.photo_library_outlined),label:Text(busy?a.l('Menyimpan foto…','Saving photo…'):a.l('Ubah foto profil','Change profile photo'))),
    ]);
  }
}
