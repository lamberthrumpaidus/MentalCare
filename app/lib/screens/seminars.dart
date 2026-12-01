import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';

class SeminarsPage extends StatefulWidget {
  const SeminarsPage({super.key});
  @override State<SeminarsPage> createState()=>_SeminarsPageState();
}
class _SeminarsPageState extends State<SeminarsPage> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Seminar MentalCare','MentalCare Seminars'),
      body:LoadingList(future:a.repo.seminars(),
        empty:a.l('Belum ada seminar.','No seminars available.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          PageIntro(a.l('Seminar & Edukasi','Seminars & Education'),
            a.l('Temukan kegiatan untuk memperluas wawasan.',
              'Explore events that support your wellbeing.')),
          for(final row in rows) FeatureTile(title:txt(row,'title'),
            subtitle:'${txt(row,'schedule')} · ${rupiah(number(row,'price'))}',
            onTap:()async{await openPage<void>(context,SeminarDetailPage(seminar:row));if(mounted)setState((){});}),
        ])),
    );
  }
}

class SeminarDetailPage extends StatefulWidget {
  const SeminarDetailPage({super.key,required this.seminar});
  final Map<String,Object?> seminar;
  @override State<SeminarDetailPage> createState()=>_SeminarDetailPageState();
}
class _SeminarDetailPageState extends State<SeminarDetailPage> {
  bool busy=false;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),s=widget.seminar;
    return ContentPage(title:a.l('Detail Seminar','Seminar Details'),body:PaddedScroll(children:[
      PageIntro(txt(s,'title'),txt(s,'summary')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        TagPill(a.l('Informasi kegiatan','Event information')),const SizedBox(height:16),
        Text(a.l('Pendaftaran ini tidak memerlukan pembayaran nyata. Kegiatan tidak diselenggarakan secara langsung.','No real payment is required. This event is not held live.'),style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:12),
        Text('${a.l('Jadwal','Schedule')}: ${txt(s,'schedule')}'),
        const SizedBox(height:10),
        Text('${a.l('Biaya','Fee')}: ${rupiah(number(s,'price'))}',
          style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:10),
        Text(a.isCloud?a.l('Pendaftaran disimpan pada akun bersama.','Registration is saved to your shared account.'):a.l('Pendaftaran dicatat pada perangkat untuk keperluan rancangan aplikasi.',
          'Registration is stored on the device for the application prototype.'),
          style:Theme.of(context).textTheme.bodySmall),
        const SizedBox(height:17),
        FilledButton(onPressed:busy?null:()async{
          setState(()=>busy=true);
          try{
            final inserted=await a.repo.registerSeminar(a.email!,s);
            if(context.mounted){toast(context,inserted?a.l('Pendaftaran seminar tersimpan.', 'Seminar registration saved.'):
              a.l('Anda telah terdaftar pada seminar ini.','You already registered for this seminar.'));
              await openPage<void>(context,const MySeminarsPage());
              if(context.mounted)Navigator.pop(context);}
          }catch(e){if(context.mounted)toast(context,'Gagal mendaftar: $e');}
          finally{if(mounted)setState(()=>busy=false);}
        },child:Text(a.l('Daftar Seminar','Register for Seminar'))),
      ])),
    ]));
  }
}

class MySeminarsPage extends StatefulWidget {
  const MySeminarsPage({super.key});
  @override State<MySeminarsPage> createState()=>_MySeminarsPageState();
}
class _MySeminarsPageState extends State<MySeminarsPage> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Seminar Saya','My Seminars'),
      body:LoadingList(future:a.repo.seminarSignups(a.email!),
        empty:a.l('Belum ada pendaftaran seminar.','You have not registered for any seminars.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          PageIntro(a.l('Pendaftaran Seminar','Seminar Registrations'),
            a.isCloud?a.l('Pendaftaran yang tersimpan pada akunmu.','Registrations saved to your account.'):a.l('Pendaftaran yang tersimpan pada perangkat ini.',
              'Registrations saved on this device.')),
          for(final r in rows) Padding(padding:const EdgeInsets.only(bottom:12),
            child:MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              TagPill(a.l('Tiket Seminar Aktif','Seminar Ticket Ready')),const SizedBox(height:11),
              Text(txt(r,'seminar_title'),style:Theme.of(context).textTheme.titleMedium),
              const SizedBox(height:9),Text('Email: ${txt(r,'email')}'),
              Text(shortDate(txt(r,'created_at')),style:Theme.of(context).textTheme.bodySmall),
              const SizedBox(height:8),Text('MC-S-${number(r,'id').toString().padLeft(5,'0')}',style:Theme.of(context).textTheme.titleMedium),
              Text(a.l('Tiket ini tidak berlaku untuk kegiatan di luar aplikasi.','This ticket is not valid for events outside the application.'),style:Theme.of(context).textTheme.bodySmall),
            ]))),
        ])),
    );
  }
}
