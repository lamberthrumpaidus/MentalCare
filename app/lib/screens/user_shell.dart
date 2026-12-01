import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'breathing.dart';
import 'booking.dart';
import 'seminars.dart';
import 'journal.dart';
import 'research.dart';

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
        a.l('Selamat datang, '+(a.fullName??'')+'. Luangkan waktu untuk menjaga kesehatan mental Anda.', 'Welcome, '+(a.fullName??'')+'. Take care of yourself today.'),
        tag:a.l('Pengguna','User')),
      FeatureTile(title:a.l('Pemantauan suasana hati','Check your mood'),
        subtitle:a.l('Catat perasaan Anda dalam satu menit.','Record how you feel in one minute.'),
        tag:a.l('Pemantauan harian','Start here'),
        onTap:()=>openPage<void>(context,const MoodPage())),
      FeatureTile(title:a.l('Konseling pribadi','Personal counseling'),
        subtitle:a.l('Temukan konselor dan atur jadwal sesi.','Find a counselor and book a session.'),
        onTap:()=>openPage<void>(context,const CounselorsPage())),
      FeatureTile(title:a.l('Seminar kesehatan mental','Mental wellness seminars'),
        subtitle:a.l('Ikuti kelas dan diskusi dengan narasumber.','Join a seminar or discussion.'),
        onTap:()=>openPage<void>(context,const SeminarsPage())),
      FeatureTile(title:a.l('Ruang Aman','Safe Space'),
        subtitle:a.l('Berbagi pengalaman dan memberikan dukungan secara positif.','Share stories and support one another.'),
        onTap:()=>openTab(3)),
      FeatureTile(title:a.l('Perpustakaan jurnal ilmiah','Scientific research library'),subtitle:a.l('Baca penelitian Open Access tentang kesehatan mental mahasiswa.','Read open-access research on student mental health.'),onTap:()=>openPage<void>(context,const ResearchLibrary())),
      FilledButton(onPressed:()=>openTab(2),
        child:Text(a.l('Lihat semua layanan','Explore all services'))),
      const SizedBox(height:13),
      TextButton.icon(onPressed:()=>openPage<void>(context,const JournalPage()),
        icon:const Icon(Icons.book_outlined),label:Text(a.l('Jurnal kesehatan mental','Mental health readings'))),
    ]);
  }
}

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return PaddedScroll(children:[
      PageIntro(a.l('Layanan MentalCare','MentalCare Services'),
        a.l('Pilih layanan sesuai kebutuhan Anda.','Choose the support you need.'),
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
      FeatureTile(title:a.l('Jurnal kesehatan mental','Mental health readings'),
        subtitle:a.l('Baca artikel edukatif dan simpan bacaan favorit.','Read educational articles and save favorites.'),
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
  int? editing;
  int historyDays=7;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context), email=a.email!;
    final choices=[
      ('Senang','Happy',Icons.sentiment_very_satisfied_outlined),
      ('Tenang','Calm',Icons.self_improvement_outlined),
      ('Biasa saja','Okay',Icons.sentiment_neutral_outlined),
      ('Sedih','Sad',Icons.sentiment_dissatisfied_outlined),
      ('Cemas','Anxious',Icons.psychology_alt_outlined),
      ('Marah','Angry',Icons.sentiment_very_dissatisfied_outlined),
      ('Lelah','Tired',Icons.bedtime_outlined),
    ];
    return ContentPage(title:a.l('Perasaan Hari Ini','Today’s Mood'),body:PaddedScroll(children:[
      PageIntro(a.l('Bagaimana kondisi emosional Anda hari ini?','How are you feeling today?'),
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
            final id=editing;
            if(id==null){await a.repo.saveMood(email,mood!);}else{await a.repo.updateMood(email,id,mood!);}
            if(context.mounted){toast(context,a.l('Catatan suasana hati berhasil disimpan.','Mood saved.'));setState((){mood=null;editing=null;});}
          }catch(_){if(context.mounted)toast(context,a.l('Gagal menyimpan perasaan. Coba kembali.','Could not save mood. Try again.'));}
          finally{if(mounted)setState(()=>saving=false);}
        },child:Text(editing==null?a.l('Simpan perasaan','Save mood'):a.l('Simpan perubahan','Save changes'))),
        if(editing!=null)TextButton(onPressed:saving?null:()=>setState((){editing=null;mood=null;}),child:Text(a.l('Batalkan edit','Cancel editing'))),
      ])),
      const SizedBox(height:23),
      Text(a.l('Riwayat suasana hati','Mood history'),style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:12),
      Wrap(spacing:8,children:[
        for(final days in [7,30,0])ChoiceChip(label:Text(days==0?a.l('Semua','All'):days.toString()+' '+a.l('hari','days')),selected:historyDays==days,onSelected:(_)=>setState(()=>historyDays=days)),
      ]),
      const SizedBox(height:8),
      LoadingList(future:a.repo.moods(email),
        empty:a.l('Belum ada catatan suasana hati.','No mood entries yet.'),
        builder:(context,rows){
          final now=DateTime.now();
          final cutoff=DateTime(now.year,now.month,now.day).subtract(Duration(days:historyDays>0?historyDays-1:0));
          final visible=rows.where((r){final date=DateTime.tryParse(txt(r,'created_at'))?.toLocal();return historyDays==0||(date!=null&&!date.isBefore(cutoff));}).toList();
          if(visible.isEmpty)return EmptyView(a.l('Belum ada catatan pada periode ini.','No entries during this period.'));
          final counts=<String,int>{};
          for(final r in visible){final label=txt(r,'label');counts[label]=(counts[label]??0)+1;}
          String localized(String label){for(final c in choices){if(c.$1==label)return a.l(c.$1,c.$2);}return label;}
          return Column(children:[
            MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(a.l('Ringkasan pencatatan','Mood summary'),style:Theme.of(context).textTheme.titleMedium),
              Text(visible.length.toString()+' '+a.l('catatan','entries'),style:Theme.of(context).textTheme.bodySmall),
              const SizedBox(height:12),
              for(final e in counts.entries)Padding(padding:const EdgeInsets.only(bottom:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Row(children:[Expanded(child:Text(localized(e.key))),Text(e.value.toString())]),
                const SizedBox(height:5),
                LinearProgressIndicator(value:e.value/visible.length,minHeight:7,borderRadius:BorderRadius.circular(6),color:MC.teal,backgroundColor:MC.background),
              ])),
              Text(a.l('Ringkasan jumlah catatan, bukan penilaian kesehatan mental.','Entry counts, not a mental health assessment.'),style:Theme.of(context).textTheme.bodySmall),
            ])),
            const SizedBox(height:12),
            for(final r in visible)Padding(padding:const EdgeInsets.only(bottom:8),child:MCPanel(child:Row(children:[
              const Icon(Icons.favorite_border,color:MC.deepTeal),const SizedBox(width:10),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(localized(txt(r,'label'))),Text(shortDate(txt(r,'created_at')),style:Theme.of(context).textTheme.bodySmall),
              ])),
              PopupMenuButton<String>(enabled:!saving,tooltip:a.l('Kelola catatan','Manage entry'),onSelected:(value)async{
                if(value=='edit'){
                  setState((){editing=number(r,'id');mood=txt(r,'label');});
                  toast(context,a.l('Ubah pilihan perasaan pada formulir di atas.','Edit your mood using the form above.'));
                  return;
                }
                final confirm=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(a.l('Hapus catatan ini?','Delete this entry?')),actions:[
                  TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(a.l('Batal','Cancel'))),
                  TextButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(a.l('Hapus','Delete'))),
                ]));
                if(confirm!=true||!mounted)return;
                setState(()=>saving=true);
                try{await a.repo.deleteMood(email,number(r,'id'));if(mounted)setState((){if(editing==number(r,'id')){editing=null;mood=null;}});}
                catch(_){if(mounted)toast(context,a.l('Gagal menghapus catatan.','Could not delete entry.'));}
                finally{if(mounted)setState(()=>saving=false);}
              },itemBuilder:(ctx)=>[
                PopupMenuItem(value:'edit',child:Text(a.l('Edit','Edit'))),
                PopupMenuItem(value:'delete',child:Text(a.l('Hapus','Delete'))),
              ]),
            ]))),
          ]);
        }),

    ]));
  }
}

class SafeSpaceTab extends StatefulWidget {
  const SafeSpaceTab({super.key});
  @override State<SafeSpaceTab> createState()=>_SafeSpaceTabState();
}
class _SafeSpaceTabState extends State<SafeSpaceTab> {
  final story=TextEditingController();
  bool posting=false;
  @override void dispose(){story.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return PaddedScroll(children:[
      PageIntro(a.l('Ruang Aman','Safe Space'),
        a.l('Berbagi cerita dan saling menghargai.','Share and respect each other.'),
        tag:a.l('Pengguna','User')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(a.l('Ceritakan harimu','Share your day'),style:Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:11),
        TextField(controller:story,minLines:3,maxLines:5,maxLength:700,
          decoration:InputDecoration(hintText:a.l('Tulis ceritamu di sini...','Write your story here...'))),
        const SizedBox(height:8),
        FilledButton(onPressed:posting?null:()async{
          final value=story.text.trim();
          if(value.length<5){toast(context,a.l('Tulis setidaknya 5 karakter.','Write at least 5 characters.'));return;}
          setState(()=>posting=true);
          try{await a.repo.saveStory(a.email!,value);
            if(mounted){story.clear();toast(context,a.isCloud?a.l('Cerita dipublikasikan tanpa identitas akun.','Story posted without account identity.'):a.l('Cerita terpublikasi di perangkat ini.','Story posted on this device.'));}
          }catch(_){if(mounted)toast(context,a.l('Cerita belum berhasil dikirim. Coba kembali.','Story could not be posted. Try again.'));}
          finally{if(mounted)setState(()=>posting=false);}
        },child:Text(posting?a.l('Mengirim…','Posting…'):a.l('Publikasikan cerita','Post story'))),
        const SizedBox(height:6),
        Text(a.l('Jaga privasi dan saling menghargai. Jangan bagikan identitas atau data sensitif. Ruang Aman bukan layanan darurat.',
          'Respect privacy and others. Do not share identifying or sensitive information. Safe Space is not an emergency service.'),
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
