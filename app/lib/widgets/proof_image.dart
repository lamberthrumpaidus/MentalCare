import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/cloud_config.dart';
import 'proof_image_native.dart'
  if (dart.library.js_interop) 'proof_image_web.dart' as local;

Widget proofImage(String proof,{required double height}) {
  if (CloudConfig.enabled && RegExp(r'^[a-f0-9-]{36}/\d+/[a-f0-9]+\.(jpg|png|webp)$').hasMatch(proof)) {
    return _PrivateProof(path:proof,height:height,key:ValueKey(proof));
  }
  return local.proofImage(proof,height:height);
}
class _PrivateProof extends StatefulWidget {
  const _PrivateProof({super.key,required this.path,required this.height});
  final String path;
  final double height;
  @override State<_PrivateProof> createState()=>_PrivateProofState();
}
class _PrivateProofState extends State<_PrivateProof> {
  late Future<Uint8List> _image;
  @override void initState(){super.initState();_load();}
  @override void didUpdateWidget(covariant _PrivateProof oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.path!=widget.path)_load();
  }
  void _load(){_image=Supabase.instance.client.storage.from('mentalcare-proofs').download(widget.path);}
  @override Widget build(BuildContext context)=>FutureBuilder<Uint8List>(
    future:_image,builder:(context,snapshot){
      if(snapshot.hasError) return SizedBox(height:widget.height,child:Center(child:TextButton(
        onPressed:()=>setState(_load),child:const Text('Foto belum dapat dibuka. Coba lagi.'))));
      if(!snapshot.hasData) return SizedBox(height:widget.height,child:const Center(child:CircularProgressIndicator()));
      return Image.memory(snapshot.data!,height:widget.height,width:double.infinity,fit:BoxFit.contain,
        errorBuilder:(context,error,stack)=>const Text('Foto tidak dapat dibuka.'));
    });
}
