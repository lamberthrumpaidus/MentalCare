// Create by LamberthRumpaidus
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../state.dart';
import '../core/install_stub.dart' if (dart.library.js_interop) '../core/install_web.dart';

class InstallMentalCareButton extends StatelessWidget{
  const InstallMentalCareButton({super.key});
  @override Widget build(BuildContext context){
    if(!kIsWeb)return const SizedBox.shrink();
    final a=AppScope.of(context);
    return TextButton.icon(icon:const Icon(Icons.install_mobile_outlined),label:Text(a.l('Instal MentalCare','Install MentalCare')),onPressed:(){
      final result=requestMentalCareInstall();
      if(result=='prompt')return;
      showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
        title:Text(a.l('Instal MentalCare','Install MentalCare')),
        content:Text(result=='installed'?a.l('MentalCare sudah dibuka dalam mode aplikasi.','MentalCare is already open in app mode.'):
          a.l('Android (Chrome): buka menu ⋮ → Instal aplikasi atau Tambahkan ke layar utama.\n\niPhone (Safari): buka Bagikan → Tambahkan ke Layar Utama, aktifkan Buka sebagai App jika tersedia, lalu pilih Tambah.\n\nGunakan browser utama, bukan browser di dalam aplikasi lain.','Android (Chrome): menu ⋮ → Install app or Add to Home screen.\n\niPhone (Safari): Share → Add to Home Screen; enable Open as Web App if shown, then tap Add.\n\nUse the main browser rather than an in-app browser.')),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(a.l('Tutup','Close')))],
      ));
    });
  }
}
