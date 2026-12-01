import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/ui.dart';
import '../data/reading_repository.dart';
import '../state.dart';
import '../widgets/common.dart';
import 'research.dart';

String localizedReading(Map<String,Object?> r,String key,AppState a){
  final en=txt(r,key+'_en');
  return a.isEnglish&&en.isNotEmpty?en:txt(r,key);
}
class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage>{
  String query='',category='',filter='all';
  late ReadingRepository repo;
  List<Map<String,Object?>>? rows;
  Map<int,Map<String,Object?>> activity={};
  bool failed=false,busy=false,started=false;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(!started){started=true;repo=ReadingRepository(AppScope.of(context).email!);load();}
  }
  Future<void> load() async {
    if(mounted)setState(()=>failed=false);
    try{
      final data=await repo.articles(), info=await repo.activity();
      if(mounted)setState((){rows=data;activity=info;});
    }catch(_){if(mounted)setState(()=>failed=true);}
  }
  Future<void> toggle(int id)async{
    if(busy)return;
    setState(()=>busy=true);
    try{await repo.favorite(id,activity[id]?['favorite']!=true);await load();}
    catch(_){if(mounted)toast(context,AppScope.of(context).l('Gagal menyimpan favorit.','Could not save favorite.'));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context), data=rows??[];
    final categories=data.map((r)=>txt(r,'category')).toSet().toList()..sort();
    final visible=data.where((r){
      final info=activity[number(r,'id')];
      final text=[r['title'],r['title_en'],r['body'],r['body_en'],r['category']].join(' ').toLowerCase();
      return text.contains(query.trim().toLowerCase())&&(category.isEmpty||category==r['category'])&&
      (filter!='favorites'||info?['favorite']==true)&&(filter!='history'||info?['last_read_at']!=null);
    }).toList();
    return ContentPage(title:a.l('Jurnal','Reading library'),body:PaddedScroll(children:[
      PageIntro(a.l('Jurnal kesehatan mental','Mental health library'),a.l('Bacaan edukatif dengan sumber yang dapat ditelusuri.','Educational readings with traceable sources.')),
      FeatureTile(title:a.l('Jurnal ilmiah Open Access','Open-access research'),subtitle:a.l('Baca publikasi penelitian asli di dalam aplikasi.','Read original research publications in the app.'),tag:'Open Access',onTap:()=>openPage<void>(context,const ResearchLibrary())),
      const SizedBox(height:12),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:a.l('Cari bacaan','Search readings'))),
      const SizedBox(height:12),
      Wrap(spacing:8,runSpacing:6,children:[
        for(final item in [('all',a.l('Semua','All')),('favorites',a.l('Favorit','Favorites')),('history',a.l('Riwayat','History'))])
          ChoiceChip(label:Text(item.$2),selected:filter==item.$1,onSelected:(_)=>setState(()=>filter=item.$1)),
      ]),
      Wrap(spacing:8,runSpacing:6,children:[
        ChoiceChip(label:Text(a.l('Semua kategori','All categories')),selected:category.isEmpty,onSelected:(_)=>setState(()=>category='')),
        for(final c in categories)ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c)),
      ]),
      const SizedBox(height:16),
      if(failed)MCPanel(child:Column(children:[
        Text(a.l('Bacaan belum dapat dimuat.','Could not load readings.')),
        TextButton(onPressed:load,child:Text(a.l('Coba lagi','Retry'))),
      ]))else if(rows==null)const Center(child:CircularProgressIndicator())
      else if(visible.isEmpty)EmptyView(a.l('Tidak ada bacaan yang sesuai.','No matching readings.'))
      else for(final r in visible)Padding(padding:const EdgeInsets.only(bottom:12),child:MCPanel(child:Row(children:[
        const Icon(Icons.menu_book_outlined,color:MC.deepTeal),const SizedBox(width:12),
        Expanded(child:InkWell(onTap:()async{await openPage<void>(context,ReadingDetail(row:r,repo:repo));if(mounted)await load();},
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(localizedReading(r,'title',a),style:Theme.of(context).textTheme.titleMedium),
            const SizedBox(height:6),Text(txt(r,'category')+' · '+txt(r,'source'),style:Theme.of(context).textTheme.bodySmall),
            const SizedBox(height:6),Text(a.l('Baca selengkapnya','Read more'),style:const TextStyle(color:MC.deepTeal)),
          ]))),
        IconButton(tooltip:a.l('Favorit','Favorite'),onPressed:busy?null:()=>toggle(number(r,'id')),icon:Icon(activity[number(r,'id')]?['favorite']==true?Icons.bookmark:Icons.bookmark_border,color:MC.deepTeal)),
      ]))),
      Text(a.l('Konten edukatif, bukan diagnosis atau pengganti konsultasi profesional.','Educational content, not diagnosis or a substitute for professional care.'),style:Theme.of(context).textTheme.bodySmall),
    ]));
  }
}
class ReadingDetail extends StatefulWidget{
  const ReadingDetail({super.key,required this.row,required this.repo});
  final Map<String,Object?> row;
  final ReadingRepository repo;
  @override State<ReadingDetail> createState()=>_ReadingDetailState();
}
class _ReadingDetailState extends State<ReadingDetail>{
  double size=16;
  bool failed=false;
  @override void initState(){super.initState();mark();}
  Future<void> mark()async{
    try{await widget.repo.markRead(number(widget.row,'id'));if(mounted)setState(()=>failed=false);}
    catch(_){if(mounted)setState(()=>failed=true);}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),r=widget.row,url=txt(widget.row,'source_url');
    return ContentPage(title:a.l('Bacaan','Reading'),body:PaddedScroll(children:[
      PageIntro(localizedReading(r,'title',a),txt(r,'source'),tag:txt(r,'category')),
      MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Wrap(spacing:8,children:[TextButton(onPressed:size>14?()=>setState(()=>size-=2):null,child:const Text('A−')),TextButton(onPressed:size<24?()=>setState(()=>size+=2):null,child:const Text('A+'))]),
        SelectableText(localizedReading(r,'body',a),style:TextStyle(fontSize:size,height:1.65,color:MC.ink)),
        const SizedBox(height:20),Text(a.l('Sumber','Source'),style:Theme.of(context).textTheme.titleMedium),
        SelectableText(url),const SizedBox(height:12),
        FilledButton(onPressed:()async{
          final uri=Uri.tryParse(url);
          if(uri==null||uri.scheme!='https'||uri.host.isEmpty)return;
          try{if(!await launchUrl(uri,webOnlyWindowName:'_blank'))throw StateError('Link unavailable');}
          catch(_){if(context.mounted)toast(context,a.l('Tautan belum dapat dibuka. Salin untuk membuka manual.','Link unavailable. Copy it to open manually.'));}
        },child:Text(a.l('Buka sumber asli','Open original source'))),
        TextButton(onPressed:()async{await Clipboard.setData(ClipboardData(text:url));if(context.mounted)toast(context,a.l('Tautan disalin.','Link copied.'));},child:Text(a.l('Salin tautan','Copy link'))),
        if(failed)TextButton(onPressed:mark,child:Text(a.l('Simpan ulang riwayat','Retry saving history'))),
      ])),
    ]));
  }
}
class AdminReadingPage extends StatefulWidget{
  const AdminReadingPage({super.key});
  @override State<AdminReadingPage> createState()=>_AdminReadingPageState();
}
class _AdminReadingPageState extends State<AdminReadingPage>{
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    if(!a.isAdmin||!a.isCloud)return ContentPage(title:a.l('Kelola Jurnal','Manage readings'),body:EmptyView(a.l('Memerlukan akun Admin online.','Online administrator access is required.')));
    final repo=ReadingRepository(a.email!);
    Future<void> edit([Map<String,Object?>? r])async{await openPage<void>(context,ReadingEditor(repo:repo,row:r));if(mounted)setState((){});}
    return ContentPage(title:a.l('Kelola Jurnal','Manage readings'),
      action:[IconButton(tooltip:a.l('Tambah bacaan','Add reading'),onPressed:()=>edit(),icon:const Icon(Icons.add))],
      body:PaddedScroll(children:[
        PageIntro(a.l('Pengelolaan bacaan','Manage library'),a.l('Simpan draf atau terbitkan bacaan bersumber jelas.','Save drafts or publish sourced readings.')),
        LoadingList(future:repo.articles(admin:true),builder:(ctx,rows)=>Column(children:[
          for(final r in rows)FeatureTile(title:txt(r,'title'),subtitle:r['published']==true?a.l('Terbit','Published'):a.l('Draf','Draft'),onTap:()=>edit(r)),
        ])),
      ]));
  }
}
class ReadingEditor extends StatefulWidget{
  const ReadingEditor({super.key,required this.repo,this.row});
  final ReadingRepository repo;
  final Map<String,Object?>? row;
  @override State<ReadingEditor> createState()=>_ReadingEditorState();
}
class _ReadingEditorState extends State<ReadingEditor>{
  final form=GlobalKey<FormState>();
  late final controllers={for(final k in ['title','title_en','category','body','body_en','source','source_url'])k:TextEditingController(text:txt(widget.row??{},k))};
  late bool published=widget.row?['published']==true;
  bool saving=false;
  @override void dispose(){for(final c in controllers.values){c.dispose();}super.dispose();}
  @override Widget build(BuildContext context){
    final a=AppScope.of(context);
    final fields={'title':a.l('Judul','Title'),'title_en':a.l('Judul Inggris (opsional)','English title (optional)'),'category':a.l('Kategori','Category'),'body':a.l('Isi edukatif','Educational text'),'body_en':a.l('Isi Inggris (opsional)','English text (optional)'),'source':a.l('Nama sumber','Source name'),'source_url':a.l('Tautan HTTPS sumber','HTTPS source URL')};
    return ContentPage(title:a.l('Editor bacaan','Reading editor'),body:PaddedScroll(children:[
      MCPanel(child:Form(key:form,child:Column(children:[
        for(final e in fields.entries)FormText(e.value,controller:controllers[e.key],maxLines:e.key.startsWith('body')?6:1,validator:(v){
          final t=(v??'').trim();
          if(e.key.endsWith('_en'))return null;
          if(e.key=='source_url'){final u=Uri.tryParse(t);return u==null||u.scheme!='https'||u.host.isEmpty?a.l('Gunakan tautan HTTPS valid.','Use a valid HTTPS URL.'):null;}
          if(t.length<(e.key=='body'?20:e.key=='title'?3:2))return a.l('Lengkapi kolom ini.','Complete this field.');
          return null;
        }),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(a.l('Publikasikan','Publish')),value:published,onChanged:saving?null:(v)=>setState(()=>published=v)),
        FilledButton(onPressed:saving?null:()async{
          if(!form.currentState!.validate())return;
          setState(()=>saving=true);
          try{await widget.repo.save({for(final e in controllers.entries)e.key:e.value.text.trim(),'published':published},id:widget.row==null?null:number(widget.row!,'id'));if(context.mounted)Navigator.pop(context);}
          catch(_){if(context.mounted)toast(context,a.l('Gagal menyimpan bacaan. Periksa isian dan koneksi.','Could not save. Check fields and connection.'));}
          finally{if(mounted)setState(()=>saving=false);}
        },child:Text(saving?a.l('Menyimpan…','Saving…'):a.l('Simpan','Save'))),
      ]))),
    ]));
  }
}
