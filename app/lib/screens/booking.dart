import 'package:flutter/foundation.dart';
import '../widgets/proof_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/ui.dart';
import '../data/photo_service.dart';
import '../data/repository.dart';
import '../state.dart';
import '../widgets/common.dart';

bool get _desktopNative => !kIsWeb && (defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux);

class CounselorsPage extends StatefulWidget {
  const CounselorsPage({super.key});
  @override State<CounselorsPage> createState()=>_CounselorsPageState();
}
class _CounselorsPageState extends State<CounselorsPage> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Pilih Konselor','Choose a Counselor'),
      body:LoadingList(future:a.repo.counselors(),
        empty:a.l('Belum ada konselor.','No counselors available.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          PageIntro(a.l('Konseling pribadi','Personal counseling'),
            a.l('Pilih konselor dan waktu yang sesuai.','Choose your counselor and time.')),
          for(final row in rows) FeatureTile(title:txt(row,'name'),
            subtitle:'${txt(row,'specialty')} · ${rupiah(number(row,'price'))}',
            onTap:()=>openPage<void>(context,CounselorDetailPage(counselor:row))),
        ])),
    );
  }
}

class CounselorDetailPage extends StatefulWidget {
  const CounselorDetailPage({super.key,required this.counselor});
  final Map<String,Object?> counselor;
  @override State<CounselorDetailPage> createState()=>_CounselorDetailPageState();
}
class _CounselorDetailPageState extends State<CounselorDetailPage> {
  String? selected;
  bool saving=false;
  String method='Transfer Bank';
  late String consultationMode=widget.counselor['online_enabled']==false?'Tatap muka':'Online';
  Set<String> reserved={};
  bool loadingSlots=true;
  bool slotsFailed=false;
  bool requestedSlots=false;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(!requestedSlots){requestedSlots=true;loadSlots();}
  }
  Future<void> loadSlots() async {
    final repo=AppScope.of(context).repo;
    try{
      final Set<String> booked;
      if(repo is CloudRepository){
        final result=await repo.client.rpc('mc_reserved_slots',params:{'p_counselor_id':widget.counselor['id']});
        booked=(result as List).map((v)=>v.toString()).toSet();
      }else{
        final rows=await repo.bookings();
        booked=rows.where((v)=>v['counselor_id']==widget.counselor['id']&&!['Ditolak','Dibatalkan'].contains(v['status'])).map((v)=>v['schedule'].toString().split(' • ').take(2).join(' • ')).toSet();
      }
      if(mounted)setState((){reserved=booked;loadingSlots=false;slotsFailed=false;if(reserved.contains(selected))selected=null;});
    }catch(_){if(mounted)setState((){loadingSlots=false;slotsFailed=true;});}
  }
  List<String> slots(){
    final now=DateTime.now().toUtc().add(const Duration(hours:7));
    final counselor=widget.counselor;
    final days=(counselor['available_days'] as List?)?.map((v)=>(v as num).toInt()).toSet()??{1,2,3,4,5,6,7};
    final start=(counselor['start_hour'] as num?)?.toInt()??8;
    final end=(counselor['end_hour'] as num?)?.toInt()??21;
    return [
      for(int i=0;i<14;i++)
        if(days.contains(DateTime.utc(now.year,now.month,now.day+i).weekday))
        for(int hour=start;hour<end;hour++)
          if(DateTime.utc(now.year,now.month,now.day+i,hour).isAfter(DateTime.utc(now.year,now.month,now.day,now.hour,now.minute)))
            '${DateTime.utc(now.year,now.month,now.day+i).day.toString().padLeft(2,'0')}/${DateTime.utc(now.year,now.month,now.day+i).month.toString().padLeft(2,'0')}/${DateTime.utc(now.year,now.month,now.day+i).year} • ${hour.toString().padLeft(2,'0')}.00'
    ].where((slot)=>!reserved.contains(slot)).toList();
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),c=widget.counselor;
    final available=slots();
    final validSelection=selected!=null&&available.contains(selected);
    return ContentPage(title:txt(c,'name'),body:PaddedScroll(children:[
      PageIntro(txt(c,'name'),txt(c,'specialty')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Row(children:[Icon(Icons.support_agent_rounded,color:MC.deepTeal),SizedBox(width:8),
          Text('Konseling',style:TextStyle(fontWeight:FontWeight.w700))]),
        const SizedBox(height:11),Text(txt(c,'bio')),
        const SizedBox(height:13),
        Text('${rupiah(number(c,'price'))} / sesi',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:4),
        Text(a.l('Durasi 60 menit. Jadwal tersedia untuk 14 hari ke depan (WIB).',
          '60-minute sessions. Availability covers the next 14 days (WIB).'),
          style:Theme.of(context).textTheme.bodySmall),
      ])),
      const SizedBox(height:18),
      Text(a.l('Pilih Jadwal','Choose Schedule'),style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:10),
      MCPanel(child:Column(children:[
        DropdownButtonFormField<String>(initialValue:consultationMode,decoration:InputDecoration(labelText:a.l('Metode konsultasi','Consultation mode')),items:[if(c['online_enabled']!=false)'Online',if(c['in_person_enabled']!=false)'Tatap muka'].map((v)=>DropdownMenuItem(value:v,child:Text(v=='Online'?a.l('Daring','Online'):a.l('Tatap muka','In person')))).toList(),onChanged:(v){if(v!=null)setState(()=>consultationMode=v);}),
        const SizedBox(height:12),
        if(loadingSlots)const CircularProgressIndicator()
        else if(slotsFailed)TextButton(onPressed:(){setState(()=>loadingSlots=true);loadSlots();},child:Text(a.l('Jadwal belum dapat dimuat. Muat ulang.','Availability unavailable. Retry.')))
        else if(available.isEmpty)Text(a.l('Tidak ada jadwal tersedia.','No available appointments.'))
        else DropdownButtonFormField<String>(key:ValueKey(available.join('|')),isExpanded:true,initialValue:validSelection?selected:null,decoration:InputDecoration(labelText:a.l('Tanggal dan waktu (WIB)','Date and time (WIB)')),items:available.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>selected=v)),
      ])),
      const SizedBox(height:16),
      if(validSelection&&!loadingSlots&&!slotsFailed) MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(a.l('Ringkasan Pemesanan','Booking Summary'),style:Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:8),Text(txt(c,'name')),Text(selected!),Text(consultationMode=='Online'?a.l('Daring','Online'):a.l('Tatap muka','In person')),Text(rupiah(number(c,'price'))),
        const Divider(),Text(a.l('Metode Pembayaran','Payment Method'),style:Theme.of(context).textTheme.titleMedium),
        for(final value in ['Transfer Bank','QRIS']) RadioListTile<String>(title:Text(value),value:value,groupValue:method,onChanged:(v){if(v!=null)setState(()=>method=v);}),
        Text(a.l('Jangan melakukan transfer dana nyata.','Do not transfer real money.'),style:Theme.of(context).textTheme.bodySmall),
      ])),
      const SizedBox(height:12),
      FilledButton(onPressed:!validSelection||loadingSlots||slotsFailed||saving?null:()async{
        setState(()=>saving=true);
        try{
          final id=await a.repo.createBooking(a.email!,c,'$selected • $consultationMode',method:method);
          if(context.mounted){
            await openPage<void>(context,BookingPaymentPage(bookingId:id));
            if(context.mounted)Navigator.of(context).pop();
          }
        }catch(_){if(context.mounted){toast(context,a.l('Pemesanan belum berhasil. Periksa ketersediaan jadwal dan coba kembali.','Booking could not be saved. Check availability and retry.'));setState(()=>loadingSlots=true);await loadSlots();}}
        finally{if(mounted)setState(()=>saving=false);}
      },child:Text(a.l('Lanjut ke Pembayaran','Continue to Payment'))),
    ]));
  }
}

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});
  @override State<MyBookingsPage> createState()=>_MyBookingsPageState();
}
class _MyBookingsPageState extends State<MyBookingsPage> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Pemesanan Saya','My Bookings'),
      body:LoadingList(future:a.repo.bookings(email:a.email!),
        empty:a.l('Belum ada pemesanan konseling.','No bookings yet.'),
        builder:(context,rows)=>ListView(padding:const EdgeInsets.all(18),children:[
          PageIntro(a.l('Riwayat pemesanan','Booking history'),
            a.l('Pantau status pemesanan dan bukti pembayaran Anda.','Track your bookings and payments.')),
          for(final row in rows) FeatureTile(title:txt(row,'counselor_name'),
            subtitle:'${txt(row,'schedule')} · ${txt(row,'status')} · ${rupiah(number(row,'amount'))}',
            onTap:()async{await openPage<void>(context,BookingPaymentPage(bookingId:number(row,'id')));
              if(mounted)setState((){});}),
        ])),
    );
  }
}

class BookingPaymentPage extends StatefulWidget {
  const BookingPaymentPage({super.key,required this.bookingId});
  final int bookingId;
  @override State<BookingPaymentPage> createState()=>_BookingPaymentPageState();
}
class _BookingPaymentPageState extends State<BookingPaymentPage> {
  String? selectedPath;
  bool saving=false;
  Map<String,Object?>? booking;
  bool loading=true;
  bool requested=false;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(!requested){requested=true;load();}
  }
  Future<void> load() async {
    final a=AppScope.of(context);
    try {
      final item=await a.repo.booking(widget.bookingId,email:a.email!);
      if(mounted)setState((){booking=item;loading=false;});
    } catch (_) {
      if(mounted){setState(()=>loading=false);toast(context,a.l('Gagal memuat pemesanan. Coba lagi.','Could not load booking. Try again.'));}
    }
  }
  Future<void> takePhoto(ImageSource source) async {
    try{
      final path=await PhotoService.pickAndPersist(source);
      if(path!=null&&mounted)setState(()=>selectedPath=path);
    }catch(e){if(mounted)toast(context,'Tidak dapat membuka gambar: $e');}
  }
  Future<void> choosePhoto() async {
    final a=AppScope.of(context);
    await showModalBottomSheet<void>(context:context,builder:(ctx)=>SafeArea(
      child:Wrap(children:[
        if (!_desktopNative)
          ListTile(leading:const Icon(Icons.camera_alt_outlined),
            title:Text(a.l('Ambil dengan kamera','Take a photo')),
            onTap:(){Navigator.pop(ctx);takePhoto(ImageSource.camera);}),
        ListTile(leading:Icon(_desktopNative
              ? Icons.folder_open_rounded : Icons.photo_library_outlined),
          title:Text(_desktopNative
              ? a.l('Pilih foto dari PC','Choose photo from computer')
              : a.l('Pilih dari galeri','Choose from gallery')),
          onTap:(){Navigator.pop(ctx);takePhoto(ImageSource.gallery);}),
      ]),
    ));
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    if(loading)return ContentPage(title:'Pembayaran',body:const Center(child:CircularProgressIndicator()));
    final b=booking;
    if(b==null)return ContentPage(title:'Pembayaran',body:Center(child:TextButton(onPressed:(){setState(()=>loading=true);load();},child:Text(a.l('Muat ulang pemesanan','Reload booking')))));
    final status=txt(b,'status');
    final proof=selectedPath??txt(b,'proof_path');
    final canUpload=status=='Belum dibayar'||status=='Ditolak';
    return ContentPage(title:a.l('Pembayaran Konseling','Counseling Payment'),
      body:PaddedScroll(children:[
        PageIntro(a.l('Pembayaran Konseling','Counseling Payment'),
          a.l('Periksa rincian dan lampirkan foto bukti pembayaran.',
            'Review your booking and attach a payment photo.')),
        MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          
          Text(a.l('Jangan mentransfer dana atau mengunggah bukti pembayaran asli.','Do not transfer money or upload real payment receipts.'),style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:10),
          Text(txt(b,'counselor_name'),style:Theme.of(context).textTheme.titleLarge),
          const SizedBox(height:9),
          Text('${a.l('Jadwal','Schedule')}: ${txt(b,'schedule')}'),
          const SizedBox(height:9),
          Text('${a.l('Total','Total')}: ${rupiah(number(b,'amount'))}',
            style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
          const SizedBox(height:9),
          Text('${a.l('Metode','Method')}: ${txt(b,'payment_method')}'),
          const SizedBox(height:9),
          Text('${a.l('Status','Status')}: $status',
            style:const TextStyle(color:MC.deepTeal,fontWeight:FontWeight.w700)),
        ])),
        const SizedBox(height:15),
        MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(a.l('Bukti Pembayaran','Payment Proof'),
            style:Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:8),
          Text(_desktopNative
            ? a.l('Pilih berkas foto bukti pembayaran dari komputer.',
                'Choose a payment proof image from your computer.')
            : a.l('Gunakan kamera atau galeri ponsel untuk melampirkan foto.',
                'Use your device camera or gallery to attach an image.'),
            style:Theme.of(context).textTheme.bodySmall),
          const SizedBox(height:12),
          if(proof.isNotEmpty) ClipRRect(borderRadius:BorderRadius.circular(13),
            child:proofImage(proof,height:190))
          else Container(height:120,width:double.infinity,
            alignment:Alignment.center,
            decoration:BoxDecoration(color:MC.background,borderRadius:BorderRadius.circular(12)),
            child:const Icon(Icons.add_a_photo_outlined,color:MC.deepTeal,size:38)),
          const SizedBox(height:15),
          if(canUpload) ...[
            OutlinedButton.icon(onPressed:choosePhoto,icon:const Icon(Icons.camera_alt_outlined),
              label:Text(_desktopNative
              ? a.l('Pilih Foto dari PC','Choose Photo from PC')
              : a.l('Ambil / Pilih Foto','Take / Choose Photo'))),
            const SizedBox(height:6),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) TextButton.icon(onPressed:()async{
              try{
                final recovered=await PhotoService.recoverLostPhoto();
                if(recovered!=null&&mounted){setState(()=>selectedPath=recovered);}
                else if(mounted){toast(context,a.l('Tidak ada foto yang perlu dipulihkan.',
                  'No image to recover.'));}
              }catch(e){if(mounted)toast(context,'Gagal memulihkan foto: $e');}
            },icon:const Icon(Icons.restore_outlined),
              label:Text(a.l('Pulihkan foto kamera terakhir','Recover last camera image'))),
            const SizedBox(height:10),
            FilledButton(onPressed:saving||selectedPath==null?null:()async{
              setState(()=>saving=true);
              try{
                await a.repo.uploadProof(widget.bookingId,a.email!,selectedPath!);
                if(mounted)setState(()=>selectedPath=null);
                await load();
                if(context.mounted)toast(context,a.l('Bukti tersimpan. Menunggu verifikasi Admin.',
                  'Proof saved. Waiting for admin review.'));
              }catch(e){if(context.mounted)toast(context,'Gagal mengirim foto: $e');}
              finally{if(mounted)setState(()=>saving=false);}
            },child:Text(a.l('Kirim Bukti Pembayaran','Submit Payment Proof'))),
          ],
          if(a.isCloud && status=='Menunggu verifikasi') TextButton.icon(onPressed:load,icon:const Icon(Icons.refresh),label:Text(a.l('Perbarui status','Refresh status'))),
          if(status=='Menunggu verifikasi')Text(a.l('Foto sudah masuk antrean pemeriksaan Admin.',
            'Your photo is awaiting admin review.'),style:const TextStyle(color:MC.deepTeal)),
          if(status=='Disetujui')Text(a.l('Pembayaran sudah disetujui Admin.',
            'Your payment has been approved.'),style:const TextStyle(color:MC.deepTeal)),
        ])),
      ]));
  }
}
