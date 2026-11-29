import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'breathing.dart';
import 'booking.dart';
import 'seminars.dart';
import 'journal.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});
  @override State<UserShell> createState()=>_UserShellState();
}
class _UserShellState extends State<UserShell> {
  int tab=0;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(
      body:SafeArea(child:Column(children:[
        const MCHeader(),
        Expanded(child:IndexedStack(index:tab,children:[
          UserHome(openTab:(index)=>setState(()=>tab=index)),
          BreathingTab(active: tab == 1),
          const ServicesTab(),
          const SafeSpaceTab(),
        ])),
      ])),
      bottomNavigationBar:NavigationBar(selectedIndex:tab,
        labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected:(v)=>setState(()=>tab=v),destinations:[
          NavigationDestination(icon:const Icon(Icons.home_outlined),selectedIcon:const Icon(Icons.home),label:a.l('Beranda','Home')),
          NavigationDestination(icon:const Icon(Icons.air_outlined),label:a.l('Napas','Breathe')),
          NavigationDestination(icon:const Icon(Icons.favorite_border_rounded),label:a.l('Layanan','Services')),
          NavigationDestination(icon:const Icon(Icons.forum_outlined),label:a.l('Ruang Aman','Safe Space')),
        ]),
    );
  }
}

class UserHome extends StatelessWidget {
  const UserHome({super.key,required this.openTab});
  final ValueChanged<int> openTab;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return PaddedScroll(children:[
      PageIntro(a.l('Beranda','Home'),
        a.l('Selamat datang kembali. Yuk, rawat dirimu hari ini.',
          'Welcome back. Take a moment to care for yourself today.'),
        tag:a.l('Pengguna','User')),
      FeatureTile(title:a.l('Cek perasaan hari ini','Check your mood'),
        subtitle:a.l('Catat perasaanmu dalam satu menit.','Record how you feel in one minute.'),
        tag:a.l('Mulai di sini','Start here'),
        onTap:()=>openPage<void>(context,const MoodPage())),
      FeatureTile(title:a.l('Konseling pribadi','Personal counseling'),
        subtitle:a.l('Temukan konselor dan atur jadwal sesi.','Find a counselor and book a session.'),
        onTap:()=>openPage<void>(context,const CounselorsPage())),
      FeatureTile(title:a.l('Seminar kesehatan mental','Mental wellness seminars'),
        subtitle:a.l('Ikuti kelas dan diskusi dengan narasumber.','Join a seminar or discussion.'),
        onTap:()=>openPage<void>(context,const SeminarsPage())),
      FeatureTile(title:a.l('Ruang Aman','Safe Space'),
        subtitle:a.l('Cerita dan saling mendukung secara positif.','Share stories and support one another.'),
        onTap:()=>openTab(3)),
      FilledButton(onPressed:()=>openTab(2),
        child:Text(a.l('Lihat semua layanan','Explore all services'))),
      const SizedBox(height:13),
      TextButton.icon(onPressed:()=>openPage<void>(context,const JournalPage()),
        icon:const Icon(Icons.book_outlined),label:Text(a.l('Jurnal pribadiku','My private journal'))),
    ]);
  }
}

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return PaddedScroll(children:[
      PageIntro(a.l('Layanan MentalCare','MentalCare Services'),
        a.l('Pilih dukungan sesuai kebutuhanmu.','Choose the support you need.'),
        tag:a.l('Pengguna','User')),
      FeatureTile(title:a.l('Konseling dengan konselor','Counseling sessions'),
        subtitle:a.l('Lihat konselor dan pesan jadwal.','Browse counselors and book a session.'),
        onTap:()=>openPage<void>(context,const CounselorsPage())),
      FeatureTile(title:a.l('Seminar & edukasi','Seminars & learning'),
        subtitle:a.l('Jelajahi seminar dan pendaftaran.','Explore seminars and registrations.'),
        onTap:()=>openPage<void>(context,const SeminarsPage())),
      FeatureTile(title:a.l('Riwayat pemesanan','My bookings'),
        subtitle:a.l('Pantau pembayaran dan verifikasi.','Track payments and verification.'),
        onTap:()=>openPage<void>(context,const MyBookingsPage())),
      FeatureTile(title:a.l('Jurnal perasaan','Mood journal'),
        subtitle:a.isCloud?a.l('Catatan pribadi pada akunmu.','Private notes in your account.'):a.l('Catatan pribadimu tersimpan di HP.','Your private notes are saved on your device.'),
        onTap:()=>openPage<void>(context,const JournalPage())),
    ]);
  }
}

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});
  @override State<MoodPage> createState()=>_MoodPageState();
}
class _MoodPageState extends State<MoodPage> {
  String? mood;
  bool saving=false;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context), email=a.email!;
    final choices=[
      ('Senang','Happy',Icons.sentiment_very_satisfied_outlined),
      ('Biasa saja','Okay',Icons.sentiment_neutral_outlined),
      ('Sedih','Sad',Icons.sentiment_dissatisfied_outlined),
      ('Cemas','Anxious',Icons.psychology_alt_outlined),
    ];
    return ContentPage(title:a.l('Perasaan Hari Ini','Today’s Mood'),body:PaddedScroll(children:[
      PageIntro(a.l('Apa kabarmu hari ini?','How are you feeling today?'),
        a.l('Tidak ada jawaban yang salah. Pilih yang paling sesuai.',
          'There is no wrong answer. Choose what fits best.')),
      MCPanel(child:Column(children:[
        for(final c in choices) Padding(padding:const EdgeInsets.only(bottom:8),
          child:RadioListTile<String>(value:c.$1,groupValue:mood,
            onChanged:(v)=>setState(()=>mood=v),
            title:Text(a.l(c.$1,c.$2)),secondary:Icon(c.$3,color:MC.deepTeal))),
        const SizedBox(height:9),
        FilledButton(onPressed:mood==null||saving?null:()async{
          setState(()=>saving=true);
          try{
            await a.repo.saveMood(email,mood!);
            if(context.mounted){toast(context,a.l('Perasaanmu tersimpan.','Mood saved.'));setState(()=>mood=null);}
          }catch(e){if(context.mounted)toast(context,'Gagal menyimpan: $e');}
          finally{if(mounted)setState(()=>saving=false);}
        },child:Text(a.l('Simpan perasaan','Save mood'))),
      ])),
      const SizedBox(height:23),
      Text(a.l('Riwayat suasana hati','Mood history'),style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:12),
      LoadingList(future:a.repo.moods(email),
        empty:a.l('Belum ada catatan suasana hati.','No mood entries yet.'),
        builder:(context,rows)=>Column(children:rows.take(12).map((row)=>Padding(
          padding:const EdgeInsets.only(bottom:8),
          child:MCPanel(child:Row(children:[
            const Icon(Icons.favorite_border,color:MC.deepTeal),const SizedBox(width:13),
            Expanded(child:Text(txt(row,'label'))),
            Text(shortDate(txt(row,'created_at')),style:Theme.of(context).textTheme.bodySmall),
          ])),
        )).toList())),
    ]));
  }
}

class SafeSpaceTab extends StatefulWidget {
  const SafeSpaceTab({super.key});
  @override State<SafeSpaceTab> createState()=>_SafeSpaceTabState();
}
class _SafeSpaceTabState extends State<SafeSpaceTab> {
  final story=TextEditingController();
  @override void dispose(){story.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ListView(padding:const EdgeInsets.fromLTRB(18,12,18,32),children:[
      PageIntro(a.l('Ruang Aman','Safe Space'),
        a.l('Berbagi cerita dan saling menghargai.','Share and respect each other.'),
        tag:a.l('Pengguna','User')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(a.l('Ceritakan harimu','Share your day'),style:Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:11),
        TextField(controller:story,minLines:3,maxLines:5,maxLength:700,
          decoration:InputDecoration(hintText:a.l('Tulis ceritamu di sini...','Write your story here...'))),
        const SizedBox(height:8),
        FilledButton(onPressed:()async{
          final value=story.text.trim();
          if(value.length<5){toast(context,a.l('Tulis setidaknya 5 karakter.','Write at least 5 characters.'));return;}
          await a.repo.saveStory(a.email!,value);
          if(mounted){story.clear();setState((){});toast(context,a.isCloud?a.l('Cerita dipublikasikan tanpa identitas akun.','Story posted without account identity.'):a.l('Cerita terpublikasi di perangkat ini.','Story posted on this device.'));}
        },child:Text(a.l('Publikasikan cerita','Post story'))),
        const SizedBox(height:6),
        Text(a.l('Jaga privasi. Hindari membagikan identitas atau informasi sensitif.',
          'Respect privacy. Avoid sharing identifying or sensitive information.'),
          style:Theme.of(context).textTheme.bodySmall),
      ])),
      const SizedBox(height:18),
      LoadingList(future:a.repo.stories(),empty:a.l('Belum ada cerita.','No stories yet.'),
        builder:(ctx,rows)=>Column(children:rows.map((r)=>Padding(
          padding:const EdgeInsets.only(bottom:11),
          child:MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Row(children:[Icon(Icons.forum_outlined,color:MC.deepTeal,size:19),SizedBox(width:8),
              Text('Komunitas MentalCare',style:TextStyle(fontWeight:FontWeight.w700))]),
            const SizedBox(height:12),Text(txt(r,'body')),
            const SizedBox(height:10),Text(shortDate(txt(r,'created_at')),
              style:Theme.of(context).textTheme.bodySmall),
          ])),
        )).toList())),
    ]);
  }
}
