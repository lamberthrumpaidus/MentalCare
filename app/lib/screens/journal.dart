import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage> {
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Jurnal Pribadi','Private Journal'),
      action:[IconButton(icon:const Icon(Icons.add),tooltip:'Tambah catatan',
        onPressed:()async {await openPage<void>(context,const JournalEditor());if(mounted)setState((){});})],
      body:LoadingList(future:a.repo.journals(a.email!),
        empty:a.l('Belum ada catatan. Tekan + untuk menulis.','No entries. Tap + to write.'),
        builder:(context,rows)=>ListView.builder(
          padding:const EdgeInsets.all(18),itemCount:rows.length,itemBuilder:(context,index){
            final row=rows[index];
            return Padding(padding:const EdgeInsets.only(bottom:12),child:FeatureTile(
              title:txt(row,'title'),subtitle:'${shortDate(txt(row,'created_at'))} · ${txt(row,'body')}',
              onTap:()async{await openPage<void>(context,JournalEditor(row:row));if(mounted)setState((){});}));
          })),
    );
  }
}

class JournalEditor extends StatefulWidget {
  const JournalEditor({super.key,this.row});
  final Map<String,Object?>? row;
  @override State<JournalEditor> createState()=>_JournalEditorState();
}
class _JournalEditorState extends State<JournalEditor> {
  late final title=TextEditingController(text:widget.row==null?'':txt(widget.row!,'title'));
  late final body=TextEditingController(text:widget.row==null?'':txt(widget.row!,'body'));
  final form=GlobalKey<FormState>();
  bool saving=false;
  @override void dispose(){title.dispose();body.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    return ContentPage(title:a.l('Tulis Jurnal','Write Journal'),body:PaddedScroll(children:[
      PageIntro(a.l('Catatan pribadi','Private note'),
        a.l('Tuliskan perasaanmu dengan nyaman.','Write down your thoughts at your own pace.')),
      MCPanel(child:Form(key:form,child:Column(children:[
        FormText(a.l('Judul','Title'),controller:title,hint:'Judul catatan',
          validator:(v)=>v==null||v.trim().isEmpty?'Judul wajib diisi':null),
        FormText(a.l('Isi jurnal','Journal entry'),controller:body,maxLines:7,
          validator:(v)=>v==null||v.trim().isEmpty?'Isi catatan terlebih dahulu':null),
        FilledButton(onPressed:saving?null:()async{
          if(!form.currentState!.validate())return;
          setState(()=>saving=true);
          try{
            await a.repo.saveJournal(a.email!,title.text.trim(),body.text.trim(),
              id:widget.row==null?null:number(widget.row!,'id'));
            if(context.mounted)Navigator.pop(context);
          }catch(e){if(context.mounted)toast(context,'Gagal menyimpan: $e');}
          finally{if(mounted)setState(()=>saving=false);}
        },child:Text(a.l('Simpan jurnal','Save journal'))),
        if(widget.row!=null) ...[
          const SizedBox(height:8),
          OutlinedButton(onPressed:()async{
            final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
              title:Text(a.l('Hapus catatan?','Delete this entry?')),
              actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),
                FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Hapus'))]));
            if(yes==true){await a.repo.deleteJournal(a.email!,number(widget.row!,'id'));
              if(context.mounted)Navigator.pop(context);}
          },child:Text(a.l('Hapus jurnal','Delete journal'))),
        ],
      ]))),
    ]));
  }
}
