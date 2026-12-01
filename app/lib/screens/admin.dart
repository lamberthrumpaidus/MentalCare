import '../widgets/proof_image.dart';
import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'profile.dart';
import 'journal.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override State<AdminShell> createState()=>_AdminShellState();
}
class _AdminShellState extends State<AdminShell> {
  int tab=0;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Scaffold(
      body:SafeArea(child:Column(children:[
        const MCHeader(),
        Expanded(child:IndexedStack(index:tab,children:[
          AdminDashboard(openTab:(i)=>setState(()=>tab=i)),
          const AdminTransactionsTab(),
          const AdminSeminarsTab(),
        ])),
      ])),
      bottomNavigationBar:NavigationBar(selectedIndex:tab,
        labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected:(v){
          if(v==3){openPage<void>(context,const ProfilePage());return;}
          setState(()=>tab=v);
        },destinations:[
          NavigationDestination(icon:const Icon(Icons.dashboard_outlined),label:'Dashboard'),
          NavigationDestination(icon:const Icon(Icons.payments_outlined),label:a.l('Transaksi','Payments')),
          NavigationDestination(icon:const Icon(Icons.event_outlined),label:'Seminar'),
          NavigationDestination(icon:const Icon(Icons.person_outline),label:a.l('Profil','Profile')),
        ]),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key,required this.openTab});
  final ValueChanged<int> openTab;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return FutureBuilder<List<List<Map<String,Object?>>>>(
      future:Future.wait([a.repo.counselors(),a.repo.seminars(),a.repo.bookings()]),
      builder:(context,snapshot){
        if(snapshot.hasError) return const EmptyView('Data belum dapat dimuat. Periksa koneksi dan buka kembali halaman.');
        if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
        final data=snapshot.data!,waiting=data[2].where((b)=>txt(b,'status')=='Menunggu verifikasi').length;
        return PaddedScroll(children:[
          PageIntro('Dashboard Admin',a.l('Kelola aktivitas MentalCare dengan mudah.',
            'Manage MentalCare services with ease.'),tag:'Admin'),
          Row(children:[
            Expanded(child:_StatCard('${data[0].length}',a.l('Konselor','Counselors'))),
            const SizedBox(width:10),
            Expanded(child:_StatCard('${data[1].length}','Seminar')),
            const SizedBox(width:10),
            Expanded(child:_StatCard('$waiting',a.l('Menunggu','Pending'))),
          ]),
          const SizedBox(height:20),
          FeatureTile(title:a.l('Kelola Konselor','Manage Counselors'),
            subtitle:a.l('Tambah dan ubah profil konselor.','Add or edit counselor profiles.'),onTap:()=>openPage<void>(context,ContentPage(title:a.l('Manajemen Konselor','Counselor Management'),body:const AdminCounselorsTab()))),
          if(a.isCloud) FeatureTile(title:a.l('Kelola Jurnal','Manage readings'),
            subtitle:a.l('Tulis, edit, dan publikasikan bahan bacaan.','Create, edit, and publish readings.'),
            onTap:()=>openPage<void>(context,const AdminReadingPage())),
          FeatureTile(title:a.l('Kelola Seminar','Manage Seminars'),
            subtitle:a.l('Perbarui acara dan jadwal.','Update events and schedules.'),onTap:()=>openTab(2)),
          FeatureTile(title:a.l('Verifikasi Transaksi','Verify Transactions'),
            subtitle:a.l('Periksa bukti pembayaran pengguna.','Review payment photos.'),onTap:()=>openTab(1)),
          FeatureTile(title:a.l('Jadwal & Pemesanan','Schedules & Bookings'),
            subtitle:a.l('Lihat seluruh jadwal dan status pemesanan.','Review bookings and their status.'),
            onTap:()=>openPage<void>(context,const AdminBookingsPage())),
          FeatureTile(title:a.l('Data Pengguna','User Accounts'),
            subtitle:a.l('Lihat akun dan riwayat pesanan.','Review accounts and bookings.'),
            onTap:()=>openPage<void>(context,const AdminUsersPage())),
          FeatureTile(title:a.l('Laporan Aktivitas','Activity Summary'),
            subtitle:a.l('Lihat rangkuman pemesanan.','View booking summary.'),
            onTap:()=>openPage<void>(context,const AdminReportsPage())),
          FeatureTile(title:a.l('Profil Admin','Admin Profile'),
            subtitle:a.l('Kelola profil dan pengaturan.','Manage profile and settings.'),onTap:()=>openPage<void>(context,const ProfilePage())),
        ]);
      },
    );
  }
}
class _StatCard extends StatelessWidget {
  const _StatCard(this.value,this.label);
  final String value,label;
  @override Widget build(BuildContext context)=>MCPanel(padding:const EdgeInsets.symmetric(vertical:15,horizontal:7),
    child:Column(children:[Text(value,style:const TextStyle(fontSize:23,color:MC.deepTeal,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:11,color:MC.muted))]));
}

class AdminCounselorsTab extends StatefulWidget {
  const AdminCounselorsTab({super.key});
  @override State<AdminCounselorsTab> createState()=>_AdminCounselorsTabState();
}
class _AdminCounselorsTabState extends State<AdminCounselorsTab> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,11,18,12),child:Column(children:[
        PageIntro(a.l('Manajemen Konselor','Counselor Management'),
          a.l('Kelola profil, tarif, dan ketersediaan konselor.','Manage counselors and session fees.'),tag:'Admin'),
        FilledButton.icon(onPressed:()async{await openPage<void>(context,const AdminCounselorForm());if(mounted)setState((){});},
          icon:const Icon(Icons.add),label:Text(a.l('Tambah Konselor','Add Counselor'))),
      ])),
      Expanded(child:LoadingList(future:a.repo.counselors(includeInactive:true),empty:'Belum ada konselor.',
        builder:(context,rows)=>ListView(padding:const EdgeInsets.symmetric(horizontal:18),children:[
          for(final r in rows)FeatureTile(title:txt(r,'name'),
            subtitle:'${txt(r,'specialty')} · ${rupiah(number(r,'price'))} · ${r['active']==false?a.l('Tidak aktif','Inactive'):a.l('Aktif','Active')}',
            onTap:()async{await openPage<void>(context,AdminCounselorForm(row:r));if(mounted)setState((){});}),
        ]))),
    ]);
  }
}
class AdminCounselorForm extends StatefulWidget {
  const AdminCounselorForm({super.key,this.row});
  final Map<String,Object?>? row;
  @override State<AdminCounselorForm> createState()=>_AdminCounselorFormState();
}
class _AdminCounselorFormState extends State<AdminCounselorForm> {
  late final name=TextEditingController(text:widget.row==null?'':txt(widget.row!,'name'));
  late final specialty=TextEditingController(text:widget.row==null?'':txt(widget.row!,'specialty'));
  late final bio=TextEditingController(text:widget.row==null?'':txt(widget.row!,'bio'));
  late final price=TextEditingController(text:widget.row==null?'150000':number(widget.row!,'price').toString());
  final keyForm=GlobalKey<FormState>();
  late bool active=widget.row?['active']!=false;
  late bool online=widget.row?['online_enabled']!=false;
  late bool inPerson=widget.row?['in_person_enabled']!=false;
  late int startHour=(widget.row?['start_hour'] as num?)?.toInt()??8;
  late int endHour=(widget.row?['end_hour'] as num?)?.toInt()??21;
  late Set<int> days=((widget.row?['available_days'] as List?)?.map((v)=>(v as num).toInt()).toSet())??{1,2,3,4,5,6,7};
  bool saving=false;
  @override void dispose(){for(final c in [name,specialty,bio,price]){c.dispose();}super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    String? mandatory(String? v)=>v==null||v.trim().isEmpty?'Wajib diisi':null;
    return ContentPage(title:a.l('Form Konselor','Counselor Form'),body:PaddedScroll(children:[
      Form(key:keyForm,child:Column(children:[
        FormText('Nama',controller:name,validator:mandatory),
        FormText('Bidang pendampingan',controller:specialty,validator:mandatory),
        FormText('Deskripsi',controller:bio,maxLines:4,validator:mandatory),
        FormText('Harga sesi (Rp)',controller:price,keyboardType:TextInputType.number,
          validator:(v){final n=int.tryParse(v??'');return n==null||n<=0?'Isi nominal yang valid':null;}),
        if(a.isCloud)...[
          SwitchListTile(title:Text(a.l('Konselor aktif','Active counselor')),value:active,onChanged:saving?null:(v)=>setState(()=>active=v)),
          Text(a.l('Hari pelayanan','Working days')),
          Wrap(spacing:6,children:[for(int d=1;d<=7;d++)FilterChip(label:Text((a.isEnglish?['Mon','Tue','Wed','Thu','Fri','Sat','Sun']:['Sen','Sel','Rab','Kam','Jum','Sab','Min'])[d-1]),selected:days.contains(d),onSelected:saving?null:(v)=>setState((){if(v){days.add(d);}else{days.remove(d);}}))]),
          DropdownButtonFormField<int>(initialValue:startHour,decoration:InputDecoration(labelText:a.l('Jam mulai (WIB)','Opening hour (WIB)')),items:[for(int h=8;h<=20;h++)DropdownMenuItem(value:h,child:Text('${h.toString().padLeft(2,'0')}.00'))],onChanged:saving?null:(v){if(v!=null)setState(()=>startHour=v);}),
          DropdownButtonFormField<int>(initialValue:endHour,decoration:InputDecoration(labelText:a.l('Jam selesai (WIB)','Closing hour (WIB)')),items:[for(int h=9;h<=21;h++)DropdownMenuItem(value:h,child:Text('${h.toString().padLeft(2,'0')}.00'))],onChanged:saving?null:(v){if(v!=null)setState(()=>endHour=v);}),
          SwitchListTile(title:Text(a.l('Konseling daring','Online counseling')),value:online,onChanged:saving?null:(v)=>setState(()=>online=v)),
          SwitchListTile(title:Text(a.l('Konseling tatap muka','In-person counseling')),value:inPerson,onChanged:saving?null:(v)=>setState(()=>inPerson=v)),
        ],
        FilledButton(onPressed:saving?null:()async{
          if(!keyForm.currentState!.validate())return;
          if(days.isEmpty||startHour>=endHour||(!online&&!inPerson)){toast(context,a.l('Periksa hari, jam, dan metode pelayanan.','Check working days, hours and consultation modes.'));return;}
          setState(()=>saving=true);
          try{
            await a.repo.saveCounselor(name.text.trim(),specialty.text.trim(),bio.text.trim(),int.parse(price.text),id:widget.row==null?null:number(widget.row!,'id'),active:active,availableDays:days.toList()..sort(),startHour:startHour,endHour:endHour,onlineEnabled:online,inPersonEnabled:inPerson);
            if(context.mounted)Navigator.pop(context);
          }catch(_){if(context.mounted)toast(context,a.l('Perubahan konselor belum berhasil disimpan.','Could not save counselor changes.'));}
          finally{if(mounted)setState(()=>saving=false);}
        },child:Text(a.l('Simpan Konselor','Save Counselor'))),
        if(widget.row!=null)...[
          const SizedBox(height:9),
          OutlinedButton(onPressed:()async{
            await a.repo.deleteCounselor(number(widget.row!,'id'));
            if(context.mounted)Navigator.pop(context);
          },child:Text(a.l('Hapus Konselor','Delete Counselor'))),
        ],
      ])),
    ]));
  }
}

class AdminSeminarsTab extends StatefulWidget {
  const AdminSeminarsTab({super.key});
  @override State<AdminSeminarsTab> createState()=>_AdminSeminarsTabState();
}
class _AdminSeminarsTabState extends State<AdminSeminarsTab> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,11,18,12),child:Column(children:[
        PageIntro(a.l('Manajemen Seminar','Seminar Management'),
          a.l('Atur seminar dan pendaftaran.','Manage seminars and registrations.'),tag:'Admin'),
        FilledButton.icon(onPressed:()async{await openPage<void>(context,const AdminSeminarForm());if(mounted)setState((){});},
          icon:const Icon(Icons.add),label:Text(a.l('Tambah Seminar','Add Seminar'))),
      ])),
      Expanded(child:LoadingList(future:a.repo.seminars(),empty:'Belum ada seminar.',
        builder:(context,rows)=>ListView(padding:const EdgeInsets.symmetric(horizontal:18),children:[
          for(final r in rows)FeatureTile(title:txt(r,'title'),
            subtitle:'${txt(r,'schedule')} · ${rupiah(number(r,'price'))}',
            onTap:()async{await openPage<void>(context,AdminSeminarForm(row:r));if(mounted)setState((){});}),
        ]))),
    ]);
  }
}
class AdminSeminarForm extends StatefulWidget {
  const AdminSeminarForm({super.key,this.row});
  final Map<String,Object?>? row;
  @override State<AdminSeminarForm> createState()=>_AdminSeminarFormState();
}
class _AdminSeminarFormState extends State<AdminSeminarForm> {
  late final title=TextEditingController(text:widget.row==null?'':txt(widget.row!,'title'));
  late final summary=TextEditingController(text:widget.row==null?'':txt(widget.row!,'summary'));
  late final schedule=TextEditingController(text:widget.row==null?'':txt(widget.row!,'schedule'));
  late final price=TextEditingController(text:widget.row==null?'50000':number(widget.row!,'price').toString());
  final keyForm=GlobalKey<FormState>();
  @override void dispose(){for(final c in [title,summary,schedule,price]){c.dispose();}super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    String? mandatory(String? v)=>v==null||v.trim().isEmpty?'Wajib diisi':null;
    return ContentPage(title:a.l('Form Seminar','Seminar Form'),body:PaddedScroll(children:[
      Form(key:keyForm,child:Column(children:[
        FormText('Judul Seminar',controller:title,validator:mandatory),
        FormText('Deskripsi',controller:summary,maxLines:3,validator:mandatory),
        FormText('Jadwal',controller:schedule,validator:mandatory),
        FormText('Harga (Rp)',controller:price,keyboardType:TextInputType.number,
          validator:(v){final n=int.tryParse(v??'');return n==null||n<0?'Nominal tidak valid':null;}),
        FilledButton(onPressed:()async{
          if(!keyForm.currentState!.validate())return;
          await a.repo.saveSeminar(title.text.trim(),summary.text.trim(),schedule.text.trim(),
            int.parse(price.text),id:widget.row==null?null:number(widget.row!,'id'));
          if(context.mounted)Navigator.pop(context);
        },child:Text(a.l('Simpan Seminar','Save Seminar'))),
        if(widget.row!=null)...[
          const SizedBox(height:9),
          OutlinedButton(onPressed:()async{
            await a.repo.deleteSeminar(number(widget.row!,'id'));
            if(context.mounted)Navigator.pop(context);
          },child:Text(a.l('Hapus Seminar','Delete Seminar'))),
        ],
      ])),
    ]));
  }
}

class AdminTransactionsTab extends StatefulWidget {
  const AdminTransactionsTab({super.key});
  @override State<AdminTransactionsTab> createState()=>_AdminTransactionsTabState();
}
class _AdminTransactionsTabState extends State<AdminTransactionsTab> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,11,18,0),
        child:PageIntro(a.l('Verifikasi Transaksi','Verify Payments'),
          a.l('Periksa foto bukti dan status pemesanan.','Review payment photos and booking status.'),tag:'Admin')),
      Expanded(child:LoadingList(future:a.repo.bookings(),empty:'Belum ada pemesanan.',
        builder:(context,rows)=>ListView(padding:const EdgeInsets.symmetric(horizontal:18),children:[
          for(final r in rows)FeatureTile(title:'TRX-${number(r,'id').toString().padLeft(3,'0')} · ${txt(r,'email')}',
            subtitle:'${txt(r,'counselor_name')} · ${rupiah(number(r,'amount'))} · ${txt(r,'status')}',
            onTap:()async{await openPage<void>(context,AdminTransactionDetail(row:r));if(mounted)setState((){});}),
        ]))),
    ]);
  }
}

class AdminTransactionDetail extends StatefulWidget {
  const AdminTransactionDetail({super.key,required this.row});
  final Map<String,Object?> row;
  @override State<AdminTransactionDetail> createState()=>_AdminTransactionDetailState();
}
class _AdminTransactionDetailState extends State<AdminTransactionDetail> {
  bool busy=false;
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),r=widget.row,proof=txt(r,'proof_path');
    return ContentPage(title:a.l('Detail Transaksi','Payment Details'),body:PaddedScroll(children:[
      PageIntro('TRX-${number(r,'id').toString().padLeft(3,'0')}',
        a.l('Tinjau data sebelum menyetujui transaksi.','Review the details before approval.')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const TagPill('Konseling'),const SizedBox(height:14),
        Text('Email: ${txt(r,'email')}'),const SizedBox(height:7),
        Text('${a.l('Konselor','Counselor')}: ${txt(r,'counselor_name')}'),
        const SizedBox(height:7),Text('${a.l('Jadwal','Schedule')}: ${txt(r,'schedule')}'),
        const SizedBox(height:7),Text('${a.l('Total','Total')}: ${rupiah(number(r,'amount'))}',
          style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:7),Text('Status: ${txt(r,'status')}'),
      ])),
      const SizedBox(height:16),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(a.l('Foto Bukti','Proof Photo'),style:Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:11),
        if(proof.isEmpty)const EmptyView('Belum ada lampiran foto.')
        else ClipRRect(borderRadius:BorderRadius.circular(14),
          child:proofImage(proof,height:240)),
      ])),
      if(txt(r,'status')=='Menunggu verifikasi'&&proof.isNotEmpty)...[
        const SizedBox(height:18),
        FilledButton(onPressed:busy?null:()=>review(context,'Disetujui'),
          child:Text(a.l('Setujui Pembayaran','Approve Payment'))),
        const SizedBox(height:9),
        OutlinedButton(onPressed:busy?null:()=>review(context,'Ditolak'),
          child:Text(a.l('Tolak Pembayaran','Reject Payment'))),
      ],
    ]));
  }
  Future<void> review(BuildContext context,String status) async {
    setState(()=>busy=true);
    final a=AppScope.of(context);
    try{
      await a.repo.reviewBooking(number(widget.row,'id'),status);
      if(context.mounted){toast(context,'Status: $status');Navigator.pop(context);}
    }catch(e){if(context.mounted)toast(context,'Gagal: $e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
}

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({super.key});
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Laporan Aktivitas','Activity Summary'),
      body:FutureBuilder<List<List<Map<String,Object?>>>>(
        future:Future.wait([a.repo.bookings(),a.repo.counselors(),a.repo.seminars()]),
        builder:(ctx,s){
          if(!s.hasData)return const Center(child:CircularProgressIndicator());
          final data=s.data!,bookings=data.first;
          final approved=bookings.where((r)=>txt(r,'status')=='Disetujui').length;
          final pending=bookings.where((r)=>txt(r,'status')=='Menunggu verifikasi').length;
          final users=bookings.map((r)=>txt(r,'email')).toSet();
          return PaddedScroll(children:[
            PageIntro(a.l('Ringkasan Operasional','Operations Summary'),
              a.isCloud?a.l('Data dari server bersama.','Data from the shared server.'):a.l('Data tersimpan pada perangkat ini.','Data is stored on this device.')),
            for(final item in [
              ('Total pemesanan',bookings.length),('Pembayaran disetujui',approved),
              ('Menunggu verifikasi',pending),('Konselor aktif',data[1].length),
              ('Seminar tersedia',data[2].length),('Akun pengguna contoh',users.length),
            ])Padding(padding:const EdgeInsets.only(bottom:10),child:MCPanel(child:Row(children:[
              Expanded(child:Text(item.$1)),Text('${item.$2}',
                style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:MC.deepTeal)),
            ]))),
          ]);
        },
      ));
  }
}

class AdminBookingsPage extends StatelessWidget {
  const AdminBookingsPage({super.key, this.email});
  final String? email;
  @override Widget build(BuildContext context) {
    final a = AppScope.of(context);
    return ContentPage(title:a.l('Jadwal & Pemesanan','Schedules & Bookings'),
      body:LoadingList(future:a.repo.bookings(email:email),
        empty:a.l('Belum ada pemesanan.','No bookings yet.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          for(final r in rows) FeatureTile(title:txt(r,'counselor_name'),
            subtitle:'${txt(r,'email')} · ${txt(r,'schedule')} · ${txt(r,'status')}',
            onTap:()=>openPage<void>(context,AdminTransactionDetail(row:r))),
        ])));
  }
}
class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});
  @override Widget build(BuildContext context) {
    final a = AppScope.of(context);
    return ContentPage(title:a.l('Data Pengguna','User Accounts'),
      body:LoadingList(future:a.repo.users(),
        empty:a.l('Belum ada akun terdaftar.','No registered accounts.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          for(final r in rows) FeatureTile(title:txt(r,'full_name'),
            subtitle:txt(r,'email'),onTap:()=>openPage<void>(context,
              AdminBookingsPage(email:txt(r,'email')))),
        ])));
  }
}
