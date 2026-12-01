// Create by LamberthRumpaidus
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/ui.dart';
import '../state.dart';

class AvatarStorage {
  AvatarStorage(this.client,this.userId);
  final SupabaseClient client;
  final String userId;
  String get path=>'$userId/avatar.png';
  void checkSession(){
    if(client.auth.currentUser?.id!=userId||client.auth.currentSession==null)throw StateError('Session changed');
  }
  Future<Uint8List?> read() async{
    checkSession();
    final files=await client.storage.from('mentalcare-avatars').list(path:userId);
    checkSession();
    if(!files.any((f)=>f.name=='avatar.png'))return null;
    final bytes=await client.storage.from('mentalcare-avatars').download(path);
    checkSession();
    return bytes;
  }
  Future<void> save(Uint8List bytes) async{
    checkSession();
    if(bytes.isEmpty||bytes.length>2097152)throw ArgumentError('Invalid avatar size');
    await client.storage.from('mentalcare-avatars').uploadBinary(path,bytes,
      fileOptions:const FileOptions(contentType:'image/png',upsert:true,cacheControl:'0'));
    checkSession();
  }
  Future<void> remove() async{
    checkSession();
    await client.storage.from('mentalcare-avatars').remove([path]);
    checkSession();
  }
  static AvatarStorage? current(AppState a){
    if(!a.isCloud||a.email==null)return null;
    final client=Supabase.instance.client,user=client.auth.currentUser;
    if(user==null||user.emailConfirmedAt==null||user.email?.toLowerCase()!=a.email?.toLowerCase())return null;
    return AvatarStorage(client,user.id);
  }
}

/// The slider selects which part of the longer image dimension is retained.
Rect squareCrop(int width,int height,double alignment){
  if(width<=0||height<=0)throw ArgumentError('Invalid image dimensions');
  final side=width<height?width.toDouble():height.toDouble();
  final fraction=alignment.clamp(0.0,1.0);
  return Rect.fromLTWH((width-side)*fraction,(height-side)*fraction,side,side);
}
Future<Uint8List> renderAvatar(ui.Image image,double alignment)async{
  final recorder=ui.PictureRecorder();
  final canvas=Canvas(recorder);
  const size=512.0;
  canvas.drawImageRect(image,squareCrop(image.width,image.height,alignment),
    const Rect.fromLTWH(0,0,size,size),Paint()..filterQuality=FilterQuality.high);
  final picture=recorder.endRecording();
  try{
    final result=await picture.toImage(512,512);
    try{
      final data=await result.toByteData(format:ui.ImageByteFormat.png);
      if(data==null)throw StateError('Encoding failed');
      return data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
    }finally{result.dispose();}
  }finally{picture.dispose();}
}

class AccountAvatar extends StatelessWidget{
  const AccountAvatar({super.key,required this.bytes,this.radius=28});
  final Uint8List? bytes;
  final double radius;
  @override Widget build(BuildContext context)=>CircleAvatar(radius:radius,backgroundColor:MC.mint,
    child:bytes==null?Icon(Icons.person_outline_rounded,color:MC.deepTeal,size:radius):
      ClipOval(child:Image.memory(bytes!,width:radius*2,height:radius*2,fit:BoxFit.cover,
        errorBuilder:(_,__,___)=>Icon(Icons.person_outline_rounded,color:MC.deepTeal,size:radius))));
}

class ProfileAvatarPanel extends StatefulWidget{
  const ProfileAvatarPanel({super.key});
  @override State<ProfileAvatarPanel> createState()=>_ProfileAvatarPanelState();
}
class _ProfileAvatarPanelState extends State<ProfileAvatarPanel>{
  AvatarStorage? storage;
  Uint8List? bytes;
  bool loading=false,busy=false,failed=false;
  String? owner;
  int generation=0;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    final next=AvatarStorage.current(AppScope.of(context));
    if(next?.userId!=owner){
      owner=next?.userId;storage=next;bytes=null;busy=false;failed=false;
      generation++;load();
    }
  }
  bool valid(int token)=>mounted&&token==generation;
  Future<void> load()async{
    final s=storage,token=++generation;
    if(s==null){loading=false;return;}
    setState((){loading=true;failed=false;});
    try{
      final result=await s.read();
      if(valid(token))setState(()=>bytes=result);
    }catch(_){if(valid(token))setState(()=>failed=true);}
    finally{if(valid(token))setState(()=>loading=false);}
  }
  Future<void> choose()async{
    final s=storage;
    if(s==null||busy||loading)return;
    final token=generation,a=AppScope.of(context);
    setState(()=>busy=true);
    ui.Codec? codec;
    ui.Image? image;
    try{
      final file=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:2048,maxHeight:2048,imageQuality:90);
      if(file==null||!valid(token))return;
      if(await file.length()>12*1024*1024)throw ArgumentError('Image too large');
      final data=await file.readAsBytes();
      if(data.isEmpty||data.length>12*1024*1024)throw ArgumentError('Invalid image');
      codec=await ui.instantiateImageCodec(data);
      final frame=await codec.getNextFrame();
      image=frame.image;
      if(!valid(token))return;
      final source=image;
      double alignment=.5;
      final cropped=await showDialog<Uint8List>(context:context,builder:(ctx)=>StatefulBuilder(
        builder:(ctx,refresh)=>AlertDialog(scrollable:true,title:Text(a.l('Sesuaikan foto','Adjust photo')),
          content:Column(mainAxisSize:MainAxisSize.min,children:[
            SizedBox(width:240,height:240,child:CustomPaint(painter:_CropPreview(source,alignment))),
            if(source.width!=source.height)Slider(value:alignment,onChanged:(v)=>refresh(()=>alignment=v)),
            Text(a.l('Geser untuk memilih area foto.','Slide to select the crop area.')),
          ]),actions:[
            TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(a.l('Batal','Cancel'))),
            FilledButton(onPressed:()=>Navigator.pop(ctx,Uint8List(0)),child:Text(a.l('Gunakan foto','Use photo'))),
          ])));
      if(cropped==null||!valid(token))return;
      final output=await renderAvatar(source,alignment);
      if(!valid(token))return;
      await s.save(output);
      if(valid(token)){setState((){bytes=output;failed=false;});notify(a.l('Foto profil tersimpan.','Profile photo saved.'));}
    }catch(_){if(valid(token))notify(a.l('Foto gagal diproses atau disimpan. Pilih gambar lain atau coba lagi.','Could not process or save the photo. Try another image or retry.'));}
    finally{image?.dispose();codec?.dispose();if(valid(token))setState(()=>busy=false);}
  }
  void notify(String message)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  Future<void> remove()async{
    final s=storage,token=generation,a=AppScope.of(context);
    if(s==null||busy||loading)return;
    setState(()=>busy=true);
    try{
      final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(a.l('Hapus foto profil?','Remove profile photo?')),content:Text(a.l('Foto akan dihapus dari penyimpanan akun.','The photo will be removed from account storage.')),actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(a.l('Batal','Cancel'))),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(a.l('Hapus','Remove'))),
      ]));
      if(yes!=true||!valid(token))return;
      await s.remove();
      if(valid(token)){setState(()=>bytes=null);notify(a.l('Foto dihapus.','Photo removed.'));}
    }catch(_){if(valid(token))notify(a.l('Foto belum berhasil dihapus.','Could not remove photo.'));}
    finally{if(valid(token))setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return Column(children:[
      AccountAvatar(bytes:bytes,radius:48),
      const SizedBox(height:12),
      Text(a.fullName??a.l('Pengguna MentalCare','MentalCare User'),style:Theme.of(context).textTheme.titleLarge,textAlign:TextAlign.center),
      const SizedBox(height:4),
      Text(a.email??'',style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center),
      const SizedBox(height:8),
      if(storage==null)Text(a.l('Foto profil tersedia untuk akun online terverifikasi.','Profile photos require a verified online account.'),textAlign:TextAlign.center)
      else if(loading||busy)const Padding(padding:EdgeInsets.all(12),child:CircularProgressIndicator())
      else if(failed)TextButton(onPressed:load,child:Text(a.l('Gagal memuat foto. Coba lagi','Could not load photo. Retry')))
      else ...[
        FilledButton.icon(onPressed:choose,icon:const Icon(Icons.photo_library_outlined),label:Text(bytes==null?a.l('Tambah foto profil','Add profile photo'):a.l('Ganti foto profil','Change profile photo'))),
        if(bytes!=null)TextButton(onPressed:remove,child:Text(a.l('Hapus foto','Remove photo'))),
        Text(a.l('Foto bersifat privat dan hanya ditampilkan pada akunmu.','Your photo is private and visible only to your account.'),textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodySmall),
      ],
    ]);
  }
}

class _CropPreview extends CustomPainter{
  const _CropPreview(this.image,this.alignment);
  final ui.Image image;
  final double alignment;
  @override void paint(Canvas canvas,Size size){
    canvas.drawImageRect(image,squareCrop(image.width,image.height,alignment),Offset.zero&size,Paint()..filterQuality=FilterQuality.medium);
  }
  @override bool shouldRepaint(covariant _CropPreview old)=>old.image!=image||old.alignment!=alignment;
}

class HeaderAccountAvatar extends StatefulWidget{
  const HeaderAccountAvatar({super.key,required this.openProfile});
  final Future<void> Function() openProfile;
  @override State<HeaderAccountAvatar> createState()=>_HeaderAccountAvatarState();
}
class _HeaderAccountAvatarState extends State<HeaderAccountAvatar>{
  Future<Uint8List?>? photo;
  String? owner;
  void reload(){
    final storage=AvatarStorage.current(AppScope.of(context));
    owner=storage?.userId;
    photo=storage?.read();
  }
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(AvatarStorage.current(AppScope.of(context))?.userId!=owner)reload();
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return IconButton.outlined(tooltip:a.l('Profil','Profile'),onPressed:()async{
      await widget.openProfile();
      if(mounted)setState(reload);
    },icon:FutureBuilder<Uint8List?>(key:ValueKey(owner),future:photo,builder:(context,snapshot)=>AccountAvatar(bytes:snapshot.hasError?null:snapshot.data,radius:15)),
      style:IconButton.styleFrom(backgroundColor:Colors.white,foregroundColor:MC.deepTeal,side:const BorderSide(color:MC.line)));
  }
}
