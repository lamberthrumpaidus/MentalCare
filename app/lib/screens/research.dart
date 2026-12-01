// Create by LamberthRumpaidus
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:xml/xml.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';

typedef Paper = ({String id, String title, String titleId, String journal, String year, String topicId, String topicEn, String authors});
const topics = <(String,String,String)>[
  ('Stres akademik','Academic stress','academic stress'),
  ('Kecemasan','Anxiety','anxiety'),
  ('Depresi','Depression','depression'),
  ('Tidur','Sleep','sleep'),
  ('Mindfulness','Mindfulness','mindfulness'),
  ('Dukungan sosial','Social support','social support'),
  ('Aktivitas fisik','Physical activity','physical activity'),
  ('Kesejahteraan mental','Mental wellbeing','mental wellbeing'),
  ('Kelelahan akademik','Academic burnout','burnout'),
  ('Ketahanan psikologis','Psychological resilience','resilience'),
];
Paper paperFromJson(Map<String,dynamic> r)=>(
  id:r['id'] as String,title:r['title'] as String,titleId:r['titleId'] as String? ?? '',
  journal:r['journal'] as String,year:r['year'] as String? ?? '',
  topicId:r['topicId'] as String,topicEn:r['topicEn'] as String,authors:r['authors'] as String? ?? '',
);
Future<List<Paper>> loadResearchCatalog() async {
  try {
    final decoded=jsonDecode(await rootBundle.loadString('assets/research/catalog.json')) as List;
    final unique=<String,Paper>{};
    for(final item in decoded){
      final p=paperFromJson(Map<String,dynamic>.from(item as Map));
      if(RegExp(r'^PMC[0-9]+$').hasMatch(p.id)&&p.titleId.trim().isNotEmpty)unique[p.id]=p;
    }
    if(unique.length>=120)return unique.values.toList()..sort((a,b)=>b.year.compareTo(a.year));
  }catch(_){}
  throw StateError('Verified bilingual collection is unavailable');
}

class ResearchLibrary extends StatefulWidget {
  const ResearchLibrary({super.key});
  @override State<ResearchLibrary> createState()=>_ResearchLibraryState();
}
class _ResearchLibraryState extends State<ResearchLibrary> {
  String query='',category='',year='';
  int limit=20;
  bool showOriginal=false;
  late Future<List<Paper>> catalog;
  @override void initState(){super.initState();catalog=loadResearchCatalog();}
  @override Widget build(BuildContext context) {
    final a=AppScope.of(context);
    final q=query.trim().toLowerCase();
    return ContentPage(title:a.l('Jurnal Ilmiah','Scientific journals'),body:FutureBuilder<List<Paper>>(
      future:catalog,builder:(context,snapshot){
        final all=snapshot.data??<Paper>[];
        final years=all.map((p)=>p.year).where((y)=>y.isNotEmpty).toSet().toList()..sort((a,b)=>b.compareTo(a));
        final papers=all.where((p)=>(category.isEmpty||p.topicId==category)&&(year.isEmpty||p.year==year)&&[p.title,p.titleId,p.journal,p.year,p.id,p.topicId,p.topicEn,p.authors].join(' ').toLowerCase().contains(q)).toList();
        return PaddedScroll(children:[
          PageIntro(a.l('Perpustakaan ilmiah','Research library'),a.l('Telusuri penelitian kesehatan mental mahasiswa berdasarkan topik, penulis, dan tahun publikasi.','Explore research on student mental health by topic, author, and year.')),
          TextField(onChanged:(v)=>setState((){query=v;limit=20;}),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:a.l('Cari judul, penulis, topik','Search title, author or topic'))),
          const SizedBox(height:12),
          Wrap(spacing:8,runSpacing:6,children:[
            ChoiceChip(label:Text(a.l('Semua topik','All topics')),selected:category.isEmpty,onSelected:(_)=>setState((){category='';limit=20;})),
            for(final t in topics)ChoiceChip(label:Text(a.l(t.$1,t.$2)),selected:category==t.$1,onSelected:(_)=>setState((){category=t.$1;limit=20;})),
          ]),
          const SizedBox(height:12),
          DropdownButtonFormField<String>(initialValue:year,isExpanded:true,decoration:InputDecoration(labelText:a.l('Tahun publikasi','Publication year')),items:[
            DropdownMenuItem(value:'',child:Text(a.l('Semua tahun','All years'))),
            for(final y in years)DropdownMenuItem(value:y,child:Text(y)),
          ],onChanged:(v)=>setState((){year=v??'';limit=20;})),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(a.l('Tampilkan judul asli','Show original titles')),value:showOriginal,onChanged:(v)=>setState(()=>showOriginal=v)),
          if(snapshot.connectionState!=ConnectionState.done)const Center(child:CircularProgressIndicator())
          else if(snapshot.hasError)MCPanel(child:Column(children:[Text(a.l('Perpustakaan belum siap. Coba kembali nanti.','The library is not ready. Please try again later.')),TextButton(onPressed:()=>setState((){year='';catalog=loadResearchCatalog();}),child:Text(a.l('Coba lagi','Retry')))]))
          else if(papers.isEmpty)EmptyView(a.l('Tidak ada publikasi yang sesuai.','No matching publications.'))
          else ...[
            for(final p in papers.take(limit))Padding(padding:const EdgeInsets.only(bottom:12),child:FeatureTile(
              title:showOriginal?p.title:p.titleId,
              subtitle:'${p.journal} · ${p.year}\n${p.authors}',
              tag:'Open Access',onTap:()=>openPage<void>(context,ResearchReader(paper:p)))),
            if(papers.length>limit)OutlinedButton(onPressed:()=>setState(()=>limit+=20),child:Text(a.l('Muat lebih banyak','Load more'))),
          ],
          Text(a.l('Terjemahan mesin bukan terjemahan resmi penerbit. Penelitian tidak menggantikan konsultasi tenaga kesehatan.','Machine translations are not official publisher translations. Research does not replace professional care.'),style:Theme.of(context).textTheme.bodySmall),
        ]);
      }));
  }
}

class ResearchDocument {
  const ResearchDocument(this.authors,this.doi,this.license,this.blocks);
  final String authors,doi,license;
  final List<({bool heading,String text})> blocks;
  static String clean(String s)=>s.replaceAll(RegExp(r'\s+'),' ').trim();
  static ResearchDocument parse(String xml) {
    final doc=XmlDocument.parse(xml);
    final article=doc.rootElement;
    if(article.findAllElements('related-article').any((e)=>e.attributes.any((a)=>a.value.toLowerCase().contains('retract')||a.value.toLowerCase().contains('expression-of-concern'))))throw const FormatException('Publication warning');
    final meta=doc.findAllElements('article-meta').first;
    final licenseNodes=meta.findAllElements('license');
    // Only CC BY (not NC, ND or other variants); require an explicit license URI.
    final by=RegExp(r'^https?://(?:www\.)?creativecommons\.org/licenses/by/[0-9.]+/?$',caseSensitive:false);
    String license='';
    for(final node in licenseNodes) {
      for(final el in [node,...node.descendants.whereType<XmlElement>()]) {
        for(final attr in el.attributes) {
          if(attr.name.local=='href'&&by.hasMatch(attr.value.trim()))license=attr.value.trim();
        }
      }
    }
    if(license.isEmpty)throw const FormatException('CC BY license could not be confirmed');
    final authors=<String>[];
    for(final author in meta.findAllElements('contrib')) {
      if(author.getAttribute('contrib-type')!='author')continue;
      final name=author.findElements('name').firstOrNull;
      if(name!=null) {
        final given=name.getElement('given-names')?.innerText??'';
        final surname=name.getElement('surname')?.innerText??'';
        final full=clean('$given $surname');
        if(full.isNotEmpty)authors.add(full);
      }
    }
    final doi=meta.findAllElements('article-id').where((e)=>e.getAttribute('pub-id-type')=='doi').firstOrNull?.innerText??'';
    final blocks=<({bool heading,String text})>[];
    void add(String s,{bool heading=false}) {final t=clean(s);if(t.isNotEmpty)blocks.add((heading:heading,text:t));}
    void walk(XmlElement el) {
      final name=el.name.local;
      if(name=='title'||name=='label') {add(el.innerText,heading:true);return;}
      if(name=='p'||name=='mixed-citation'||name=='element-citation') {add(el.innerText);return;}
      if(name=='tr') {add(el.childElements.map((e)=>clean(e.innerText)).join(' | '));return;}
      if(['graphic','inline-graphic','media','supplementary-material','alternatives'].contains(name))return;
      for(final child in el.childElements) {walk(child);}
    }
    final abstract=meta.getElement('abstract');
    if(abstract!=null){add('Abstract',heading:true);walk(abstract);}
    final body=doc.findAllElements('body').firstOrNull;
    if(body==null)throw const FormatException('Article body missing');
    final before=blocks.length;
    walk(body);
    if(blocks.length==before)throw const FormatException('Article body empty');
    final back=doc.findAllElements('back').firstOrNull;
    if(back!=null)walk(back);
    return ResearchDocument(authors.join(', '),clean(doi),license,List.unmodifiable(blocks));
  }
}

Future<ResearchDocument> fetchResearch(Paper paper) async {
  // Prefer bundled, public research. A missing snapshot falls back to the official repository.
  try {
    return ResearchDocument.parse(await rootBundle.loadString('assets/research/${paper.id}.xml'));
  } catch (_) {
    final response=await http.get(Uri.https('www.ebi.ac.uk','/europepmc/webservices/rest/${paper.id}/fullTextXML')).timeout(const Duration(seconds:20));
    if(response.statusCode!=200||response.bodyBytes.length>12000000)throw StateError('Article unavailable');
    return ResearchDocument.parse(utf8.decode(response.bodyBytes));
  }
}

typedef ReadingBlock = ({bool heading,String text});
typedef ReadingPage = ({int start,int end,String title});

/// Divide the source into contiguous ranges. No text is discarded or summarized.
List<ReadingPage> readingPages(List<ReadingBlock> blocks,{int pageSize=24}){
  if(pageSize<1)throw ArgumentError.value(pageSize);
  final pages=<ReadingPage>[];
  var start=0;
  var title=blocks.isNotEmpty&&blocks.first.heading?blocks.first.text:'';
  for(var i=1;i<blocks.length;i++){
    final section=blocks[i].heading&&i-start>=4;
    if(section||i-start>=pageSize){
      pages.add((start:start,end:i,title:title));
      start=i;
      if(blocks[i].heading)title=blocks[i].text;
    }else if(title.isEmpty&&blocks[i].heading){title=blocks[i].text;}
  }
  if(start<blocks.length)pages.add((start:start,end:blocks.length,title:title));
  return pages;
}


/// Resolve numeric section labels against their adjacent source headings.
/// Reading ranges and original article blocks are unchanged.
List<String> readingNavigationTitles(List<ReadingPage> pages,List<ReadingBlock> source,List<ReadingBlock> displayed,{required bool original}){
  if(source.length!=displayed.length)throw ArgumentError('Mismatched source blocks');
  final number=RegExp(r'^\s*\d+(?:[.,]\s*\d+)*[.)]?\s*
  const IndonesianText(this.title,this.blocks);
  final String title;
  final List<ReadingBlock> blocks;
  static Future<IndonesianText?> load(Paper p)async {
    try{
      final json=jsonDecode(await rootBundle.loadString('assets/research/${p.id}.id.json')) as Map;
      final title=json['title'] as String;
      final blocks=(json['blocks'] as List).map<ReadingBlock>((b)=>(heading:b['heading']==true,text:b['text'] as String)).toList();
      if(title.trim().isEmpty||blocks.isEmpty||blocks.any((b)=>b.text.trim().isEmpty))return null;
      return IndonesianText(title,blocks);
    }catch(_){return null;}
  }
}
class ResearchReader extends StatefulWidget {
  const ResearchReader({super.key,required this.paper});
  final Paper paper;
  @override State<ResearchReader> createState()=>_ResearchReaderState();
}
class _ResearchReaderState extends State<ResearchReader> {
  late Future<ResearchDocument> document;
  late Future<IndonesianText?> translated;
  final scroll=ScrollController();
  bool originalText=false;
  double fontSize=16;
  int page=0;
  String get preferenceKey=>'mc_public_research_position_${widget.paper.id}';
  @override void initState(){super.initState();document=fetchResearch(widget.paper);translated=IndonesianText.load(widget.paper);restorePosition();}
  Future<void> restorePosition()async{
    try{
      final p=await SharedPreferencesAsync().getInt(preferenceKey);
      if(mounted&&page==0&&p!=null&&p>=0)setState(()=>page=p);
    }catch(_){}
  }
  void go(int next){
    setState(()=>page=next);
    if(scroll.hasClients)scroll.jumpTo(0);
    savePosition(next);
  }
  Future<void> savePosition(int value)async{
    try{await SharedPreferencesAsync().setInt(preferenceKey,value);}catch(_){}
  }
  @override void dispose(){scroll.dispose();super.dispose();}
  Future<void> original(BuildContext context)async {
    final a=AppScope.of(context);
    try{
      if(!await launchUrl(Uri.https('pmc.ncbi.nlm.nih.gov','/articles/${widget.paper.id}/'),webOnlyWindowName:'_blank'))throw StateError('Unavailable');
    }catch(_){if(context.mounted)toast(context,a.l('Sumber belum dapat dibuka.','Could not open source.'));}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),p=widget.paper;
    return ContentPage(title:a.l('Pembaca jurnal','Journal reader'),body:FutureBuilder<ResearchDocument>(
      future:document,builder:(context,snapshot){
        final d=snapshot.data;
        return FutureBuilder<IndonesianText?>(future:translated,builder:(context,translation){
          final idText=translation.data;
          final matched=d!=null&&idText!=null&&d.blocks.length==idText.blocks.length&&List.generate(d.blocks.length,(i)=>d.blocks[i].heading==idText.blocks[i].heading).every((v)=>v);
          final ready=snapshot.connectionState==ConnectionState.done&&d!=null&&!snapshot.hasError&&translation.connectionState==ConnectionState.done&&matched&&d.blocks.isNotEmpty;
          final blocks=ready?(originalText?d!.blocks:idText!.blocks):<ReadingBlock>[];
          // Always derive pagination from the same source flags in either language.
          final pages=readingPages(blocks);
          final sectionTitles=ready?readingNavigationTitles(pages,d!.blocks,blocks,original:originalText):<String>[];
          final current=pages.isEmpty?0:page.clamp(0,pages.length-1).toInt();
          return Column(children:[
            Expanded(child:Scrollbar(controller:scroll,child:SingleChildScrollView(controller:scroll,padding:const EdgeInsets.fromLTRB(18,16,18,28),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              PageIntro(originalText?p.title:p.titleId,'${p.journal} · ${p.year} · ${p.id}',tag:'Open Access'),
              SegmentedButton<bool>(segments:[
                ButtonSegment(value:false,label:Text(a.l('Indonesia','Indonesian'))),
                ButtonSegment(value:true,label:Text(a.l('Bahasa asli','Original'))),
              ],selected:{originalText},onSelectionChanged:(v)=>setState(()=>originalText=v.first)),
              const SizedBox(height:12),
              if(snapshot.connectionState!=ConnectionState.done||translation.connectionState!=ConnectionState.done)
                const Center(child:Padding(padding:EdgeInsets.all(24),child:CircularProgressIndicator()))
              else if(!ready) MCPanel(child:Column(children:[
                Text(a.l('Naskah atau terjemahan belum lengkap. Publikasi tidak dapat ditampilkan sebagai naskah lengkap.','The source or translation is incomplete.')),
                TextButton(onPressed:()=>setState((){document=fetchResearch(p);translated=IndonesianText.load(p);}),child:Text(a.l('Coba lagi','Retry'))),
              ]))
              else ...[
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  if(d!.authors.isNotEmpty)SelectableText(d!.authors),
                  if(d!.doi.isNotEmpty)SelectableText('DOI: ${d!.doi}'),
                  SelectableText(d!.license),
                  const SizedBox(height:8),
                  Text(originalText?a.l('Teks sumber diformat ulang untuk layar kecil.','Source text reformatted for small screens.'):'Terjemahan otomatis, bukan versi resmi penerbit atau hasil tinjauan klinis. Periksa istilah klinis dan angka pada sumber asli.',style:Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height:8),
                  Wrap(spacing:8,children:[
                    TextButton(onPressed:fontSize>14?()=>setState(()=>fontSize-=2):null,child:const Text('A−')),
                    TextButton(onPressed:fontSize<26?()=>setState(()=>fontSize+=2):null,child:const Text('A+')),
                    TextButton(onPressed:()=>original(context),child:Text(a.l('Sumber, gambar dan PDF','Source, figures and PDF'))),
                  ]),
                ])),
                const SizedBox(height:14),
                OutlinedButton(
                  onPressed:()async{
                    final chosen=await showModalBottomSheet<int>(context:context,isScrollControlled:true,showDragHandle:true,builder:(sheetContext)=>SafeArea(child:FractionallySizedBox(heightFactor:.78,child:Column(children:[
                      Padding(padding:const EdgeInsets.fromLTRB(20,4,20,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Text(a.l('Daftar isi jurnal','Journal contents'),style:Theme.of(sheetContext).textTheme.titleLarge),
                        const SizedBox(height:4),
                        Text(a.l('Pilih bagian yang ingin Anda baca.','Choose a section to read.'),style:Theme.of(sheetContext).textTheme.bodySmall),
                      ])),
                      const Divider(height:1),
                      Expanded(child:ListView.builder(itemCount:pages.length,itemBuilder:(ctx,i)=>ListTile(
                        selected:i==current,
                        selectedTileColor:MC.mint,
                        leading:Text('${i+1}',style:Theme.of(ctx).textTheme.titleSmall),
                        title:Text(sectionTitles[i],softWrap:true),
                        subtitle:Text(a.l('Bagian ${i+1} dari ${pages.length}','Section ${i+1} of ${pages.length}')),
                        trailing:i==current?const Icon(Icons.check_circle_outline):const Icon(Icons.chevron_right),
                        onTap:()=>Navigator.pop(sheetContext,i),
                      ))),
                    ]))));
                    if(mounted&&chosen!=null)go(chosen);
                  },
                  child:Row(children:[
                    const Icon(Icons.list_alt_rounded),
                    const SizedBox(width:12),
                    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Text(a.l('Daftar isi jurnal','Journal contents'),style:Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height:4),
                      Text(sectionTitles[current],softWrap:true,textAlign:TextAlign.start),
                    ])),
                    const Icon(Icons.expand_more),
                  ]),
                ),
                const SizedBox(height:14),
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  for(final block in blocks.sublist(pages[current].start,pages[current].end))
                    Padding(padding:EdgeInsets.only(top:block.heading?22:9,bottom:9),child:SelectableText(block.text,style:TextStyle(fontSize:block.heading?fontSize+3:fontSize,fontWeight:block.heading?FontWeight.w700:FontWeight.w400,height:1.75,color:MC.ink))),
                ])),
                if(current==pages.length-1)Padding(padding:const EdgeInsets.only(top:12),child:Text(a.l('Akhir naskah. Lihat publikasi asli untuk gambar, tata letak dan lampiran.','End of text. See the original publication for figures, layout and supplements.'),style:Theme.of(context).textTheme.bodySmall)),
              ],
              if(!ready)TextButton(onPressed:()=>original(context),child:Text(a.l('Lihat publikasi resmi','View official publication'))),
            ])))))),
            if(ready&&pages.isNotEmpty)SafeArea(top:false,child:Container(color:MC.white,padding:const EdgeInsets.fromLTRB(12,8,12,8),child:Column(mainAxisSize:MainAxisSize.min,children:[
              LinearProgressIndicator(value:(current+1)/pages.length,color:MC.deepTeal,backgroundColor:MC.line),
              Row(children:[
                IconButton(tooltip:a.l('Sebelumnya','Previous'),onPressed:current>0?()=>go(current-1):null,icon:const Icon(Icons.chevron_left)),
                Expanded(child:Text(a.l('Bagian ${current+1} dari ${pages.length}','Section ${current+1} of ${pages.length}'),textAlign:TextAlign.center)),
                IconButton(tooltip:a.l('Berikutnya','Next'),onPressed:current+1<pages.length?()=>go(current+1):null,icon:const Icon(Icons.chevron_right)),
              ]),
            ]))),
          ]);
        });
      }));
  }
}
);
  final caption=RegExp(r'^(?:fig(?:ure)?\.?|table|gambar|tabel)\s*[A-Z]?\d+\b',caseSensitive:false);
  const conventional=<String,String>{
    'abstract':'Abstrak','introduction':'Pendahuluan','background':'Latar belakang',
    'methods':'Metode','methodology':'Metodologi','materials and methods':'Bahan dan metode',
    'results':'Hasil','discussion':'Pembahasan','conclusion':'Kesimpulan','conclusions':'Kesimpulan',
    'results and discussion':'Hasil dan pembahasan','references':'Daftar pustaka',
    'acknowledgments':'Ucapan terima kasih','acknowledgements':'Ucapan terima kasih',
    'limitations':'Keterbatasan penelitian','participants':'Peserta penelitian',
    'participants and procedure':'Peserta dan prosedur','participants and procedures':'Peserta dan prosedur',
    'measures':'Instrumen pengukuran','measurements':'Pengukuran','statistical analysis':'Analisis statistik',
    'data analysis':'Analisis data','data availability statement':'Pernyataan ketersediaan data',
    'ethics statement':'Pernyataan etika','author contributions':'Kontribusi penulis',
    'conflict of interest':'Konflik kepentingan','funding':'Pendanaan',
  };
  String clean(String text)=>ResearchDocument.clean(text);
  bool numeric(int i)=>source[i].heading&&number.hasMatch(clean(source[i].text));
  bool meaningful(int i)=>source[i].heading&&clean(source[i].text).isNotEmpty&&!numeric(i)&&!caption.hasMatch(clean(source[i].text));
  String title(int i){
    final raw=clean(source[i].text);
    final translated=clean(displayed[i].text);
    if(original)return raw;
    return conventional[raw.toLowerCase()]??(translated.isEmpty||number.hasMatch(translated)?raw:translated);
  }
  String prefix(int i)=>clean(source[i].text).replaceAll(',', '.').replaceFirst(RegExp(r'[.)]
  const IndonesianText(this.title,this.blocks);
  final String title;
  final List<ReadingBlock> blocks;
  static Future<IndonesianText?> load(Paper p)async {
    try{
      final json=jsonDecode(await rootBundle.loadString('assets/research/${p.id}.id.json')) as Map;
      final title=json['title'] as String;
      final blocks=(json['blocks'] as List).map<ReadingBlock>((b)=>(heading:b['heading']==true,text:b['text'] as String)).toList();
      if(title.trim().isEmpty||blocks.isEmpty||blocks.any((b)=>b.text.trim().isEmpty))return null;
      return IndonesianText(title,blocks);
    }catch(_){return null;}
  }
}
class ResearchReader extends StatefulWidget {
  const ResearchReader({super.key,required this.paper});
  final Paper paper;
  @override State<ResearchReader> createState()=>_ResearchReaderState();
}
class _ResearchReaderState extends State<ResearchReader> {
  late Future<ResearchDocument> document;
  late Future<IndonesianText?> translated;
  final scroll=ScrollController();
  bool originalText=false;
  double fontSize=16;
  int page=0;
  String get preferenceKey=>'mc_public_research_position_${widget.paper.id}';
  @override void initState(){super.initState();document=fetchResearch(widget.paper);translated=IndonesianText.load(widget.paper);restorePosition();}
  Future<void> restorePosition()async{
    try{
      final p=await SharedPreferencesAsync().getInt(preferenceKey);
      if(mounted&&page==0&&p!=null&&p>=0)setState(()=>page=p);
    }catch(_){}
  }
  void go(int next){
    setState(()=>page=next);
    if(scroll.hasClients)scroll.jumpTo(0);
    savePosition(next);
  }
  Future<void> savePosition(int value)async{
    try{await SharedPreferencesAsync().setInt(preferenceKey,value);}catch(_){}
  }
  @override void dispose(){scroll.dispose();super.dispose();}
  Future<void> original(BuildContext context)async {
    final a=AppScope.of(context);
    try{
      if(!await launchUrl(Uri.https('pmc.ncbi.nlm.nih.gov','/articles/${widget.paper.id}/'),webOnlyWindowName:'_blank'))throw StateError('Unavailable');
    }catch(_){if(context.mounted)toast(context,a.l('Sumber belum dapat dibuka.','Could not open source.'));}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),p=widget.paper;
    return ContentPage(title:a.l('Pembaca jurnal','Journal reader'),body:FutureBuilder<ResearchDocument>(
      future:document,builder:(context,snapshot){
        final d=snapshot.data;
        return FutureBuilder<IndonesianText?>(future:translated,builder:(context,translation){
          final idText=translation.data;
          final matched=d!=null&&idText!=null&&d.blocks.length==idText.blocks.length&&List.generate(d.blocks.length,(i)=>d.blocks[i].heading==idText.blocks[i].heading).every((v)=>v);
          final ready=snapshot.connectionState==ConnectionState.done&&d!=null&&!snapshot.hasError&&translation.connectionState==ConnectionState.done&&matched&&d.blocks.isNotEmpty;
          final blocks=ready?(originalText?d!.blocks:idText!.blocks):<ReadingBlock>[];
          // Always derive pagination from the same source flags in either language.
          final pages=readingPages(blocks);
          final current=pages.isEmpty?0:page.clamp(0,pages.length-1).toInt();
          return Column(children:[
            Expanded(child:Scrollbar(controller:scroll,child:SingleChildScrollView(controller:scroll,padding:const EdgeInsets.fromLTRB(18,16,18,28),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              PageIntro(originalText?p.title:p.titleId,'${p.journal} · ${p.year} · ${p.id}',tag:'Open Access'),
              SegmentedButton<bool>(segments:[
                ButtonSegment(value:false,label:Text(a.l('Indonesia','Indonesian'))),
                ButtonSegment(value:true,label:Text(a.l('Bahasa asli','Original'))),
              ],selected:{originalText},onSelectionChanged:(v)=>setState(()=>originalText=v.first)),
              const SizedBox(height:12),
              if(snapshot.connectionState!=ConnectionState.done||translation.connectionState!=ConnectionState.done)
                const Center(child:Padding(padding:EdgeInsets.all(24),child:CircularProgressIndicator()))
              else if(!ready) MCPanel(child:Column(children:[
                Text(a.l('Naskah atau terjemahan belum lengkap. Publikasi tidak dapat ditampilkan sebagai naskah lengkap.','The source or translation is incomplete.')),
                TextButton(onPressed:()=>setState((){document=fetchResearch(p);translated=IndonesianText.load(p);}),child:Text(a.l('Coba lagi','Retry'))),
              ]))
              else ...[
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  if(d!.authors.isNotEmpty)SelectableText(d!.authors),
                  if(d!.doi.isNotEmpty)SelectableText('DOI: ${d!.doi}'),
                  SelectableText(d!.license),
                  const SizedBox(height:8),
                  Text(originalText?a.l('Teks sumber diformat ulang untuk layar kecil.','Source text reformatted for small screens.'):'Terjemahan otomatis, bukan versi resmi penerbit atau hasil tinjauan klinis. Periksa istilah klinis dan angka pada sumber asli.',style:Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height:8),
                  Wrap(spacing:8,children:[
                    TextButton(onPressed:fontSize>14?()=>setState(()=>fontSize-=2):null,child:const Text('A−')),
                    TextButton(onPressed:fontSize<26?()=>setState(()=>fontSize+=2):null,child:const Text('A+')),
                    TextButton(onPressed:()=>original(context),child:Text(a.l('Sumber, gambar dan PDF','Source, figures and PDF'))),
                  ]),
                ])),
                const SizedBox(height:14),
                DropdownButtonFormField<int>(key:ValueKey('reading-$current-$originalText'),initialValue:current,isExpanded:true,decoration:InputDecoration(labelText:a.l('Daftar bagian','Sections')),items:[
                  for(var i=0;i<pages.length;i++)DropdownMenuItem(value:i,child:Text('${i+1}. ${pages[i].title.isEmpty?a.l('Bagian bacaan','Reading section'):pages[i].title}',overflow:TextOverflow.ellipsis)),
                ],onChanged:(v){if(v!=null)go(v);}),
                const SizedBox(height:14),
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  for(final block in blocks.sublist(pages[current].start,pages[current].end))
                    Padding(padding:EdgeInsets.only(top:block.heading?22:9,bottom:9),child:SelectableText(block.text,style:TextStyle(fontSize:block.heading?fontSize+3:fontSize,fontWeight:block.heading?FontWeight.w700:FontWeight.w400,height:1.75,color:MC.ink))),
                ])),
                if(current==pages.length-1)Padding(padding:const EdgeInsets.only(top:12),child:Text(a.l('Akhir naskah. Lihat publikasi asli untuk gambar, tata letak dan lampiran.','End of text. See the original publication for figures, layout and supplements.'),style:Theme.of(context).textTheme.bodySmall)),
              ],
              if(!ready)TextButton(onPressed:()=>original(context),child:Text(a.l('Lihat publikasi resmi','View official publication'))),
            ])))))),
            if(ready&&pages.isNotEmpty)SafeArea(top:false,child:Container(color:MC.white,padding:const EdgeInsets.fromLTRB(12,8,12,8),child:Column(mainAxisSize:MainAxisSize.min,children:[
              LinearProgressIndicator(value:(current+1)/pages.length,color:MC.deepTeal,backgroundColor:MC.line),
              Row(children:[
                IconButton(tooltip:a.l('Sebelumnya','Previous'),onPressed:current>0?()=>go(current-1):null,icon:const Icon(Icons.chevron_left)),
                Expanded(child:Text(a.l('Bagian ${current+1} dari ${pages.length}','Section ${current+1} of ${pages.length}'),textAlign:TextAlign.center)),
                IconButton(tooltip:a.l('Berikutnya','Next'),onPressed:current+1<pages.length?()=>go(current+1):null,icon:const Icon(Icons.chevron_right)),
              ]),
            ]))),
          ]);
        });
      }));
  }
}
),'');
  final labels=<String>[];
  int? previousAnchor;
  for(final p in pages){
    int? anchor;
    for(int i=p.start;i>=0;i--){
      if(meaningful(i)){
        anchor=i>0&&numeric(i-1)?i-1:i;
        break;
      }
      if(numeric(i)){
        anchor=i;
        break;
      }
    }
    if(anchor==null){
      for(int i=p.start;i<p.end;i++){
        if(meaningful(i)||numeric(i)){anchor=i;break;}
      }
    }
    String label=original?'Reading section':'Bagian bacaan';
    if(anchor!=null){
      final i=anchor;
      if(numeric(i)){
        final n=prefix(i);
        label=i+1<source.length&&meaningful(i+1)
          ? n+' '+title(i+1)
          : (original?'Subsection ':'Subbagian ')+n;
      }else{
        label=title(i);
      }
    }
    if(labels.isNotEmpty&&anchor==previousAnchor){
      label+=original?' (continued)':' (lanjutan)';
    }
    labels.add(label);
    previousAnchor=anchor;
  }
  return labels;
}

class IndonesianText {
  const IndonesianText(this.title,this.blocks);
  final String title;
  final List<ReadingBlock> blocks;
  static Future<IndonesianText?> load(Paper p)async {
    try{
      final json=jsonDecode(await rootBundle.loadString('assets/research/${p.id}.id.json')) as Map;
      final title=json['title'] as String;
      final blocks=(json['blocks'] as List).map<ReadingBlock>((b)=>(heading:b['heading']==true,text:b['text'] as String)).toList();
      if(title.trim().isEmpty||blocks.isEmpty||blocks.any((b)=>b.text.trim().isEmpty))return null;
      return IndonesianText(title,blocks);
    }catch(_){return null;}
  }
}
class ResearchReader extends StatefulWidget {
  const ResearchReader({super.key,required this.paper});
  final Paper paper;
  @override State<ResearchReader> createState()=>_ResearchReaderState();
}
class _ResearchReaderState extends State<ResearchReader> {
  late Future<ResearchDocument> document;
  late Future<IndonesianText?> translated;
  final scroll=ScrollController();
  bool originalText=false;
  double fontSize=16;
  int page=0;
  String get preferenceKey=>'mc_public_research_position_${widget.paper.id}';
  @override void initState(){super.initState();document=fetchResearch(widget.paper);translated=IndonesianText.load(widget.paper);restorePosition();}
  Future<void> restorePosition()async{
    try{
      final p=await SharedPreferencesAsync().getInt(preferenceKey);
      if(mounted&&page==0&&p!=null&&p>=0)setState(()=>page=p);
    }catch(_){}
  }
  void go(int next){
    setState(()=>page=next);
    if(scroll.hasClients)scroll.jumpTo(0);
    savePosition(next);
  }
  Future<void> savePosition(int value)async{
    try{await SharedPreferencesAsync().setInt(preferenceKey,value);}catch(_){}
  }
  @override void dispose(){scroll.dispose();super.dispose();}
  Future<void> original(BuildContext context)async {
    final a=AppScope.of(context);
    try{
      if(!await launchUrl(Uri.https('pmc.ncbi.nlm.nih.gov','/articles/${widget.paper.id}/'),webOnlyWindowName:'_blank'))throw StateError('Unavailable');
    }catch(_){if(context.mounted)toast(context,a.l('Sumber belum dapat dibuka.','Could not open source.'));}
  }
  @override Widget build(BuildContext context){
    final a=AppScope.of(context),p=widget.paper;
    return ContentPage(title:a.l('Pembaca jurnal','Journal reader'),body:FutureBuilder<ResearchDocument>(
      future:document,builder:(context,snapshot){
        final d=snapshot.data;
        return FutureBuilder<IndonesianText?>(future:translated,builder:(context,translation){
          final idText=translation.data;
          final matched=d!=null&&idText!=null&&d.blocks.length==idText.blocks.length&&List.generate(d.blocks.length,(i)=>d.blocks[i].heading==idText.blocks[i].heading).every((v)=>v);
          final ready=snapshot.connectionState==ConnectionState.done&&d!=null&&!snapshot.hasError&&translation.connectionState==ConnectionState.done&&matched&&d.blocks.isNotEmpty;
          final blocks=ready?(originalText?d!.blocks:idText!.blocks):<ReadingBlock>[];
          // Always derive pagination from the same source flags in either language.
          final pages=readingPages(blocks);
          final current=pages.isEmpty?0:page.clamp(0,pages.length-1).toInt();
          return Column(children:[
            Expanded(child:Scrollbar(controller:scroll,child:SingleChildScrollView(controller:scroll,padding:const EdgeInsets.fromLTRB(18,16,18,28),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              PageIntro(originalText?p.title:p.titleId,'${p.journal} · ${p.year} · ${p.id}',tag:'Open Access'),
              SegmentedButton<bool>(segments:[
                ButtonSegment(value:false,label:Text(a.l('Indonesia','Indonesian'))),
                ButtonSegment(value:true,label:Text(a.l('Bahasa asli','Original'))),
              ],selected:{originalText},onSelectionChanged:(v)=>setState(()=>originalText=v.first)),
              const SizedBox(height:12),
              if(snapshot.connectionState!=ConnectionState.done||translation.connectionState!=ConnectionState.done)
                const Center(child:Padding(padding:EdgeInsets.all(24),child:CircularProgressIndicator()))
              else if(!ready) MCPanel(child:Column(children:[
                Text(a.l('Naskah atau terjemahan belum lengkap. Publikasi tidak dapat ditampilkan sebagai naskah lengkap.','The source or translation is incomplete.')),
                TextButton(onPressed:()=>setState((){document=fetchResearch(p);translated=IndonesianText.load(p);}),child:Text(a.l('Coba lagi','Retry'))),
              ]))
              else ...[
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  if(d!.authors.isNotEmpty)SelectableText(d!.authors),
                  if(d!.doi.isNotEmpty)SelectableText('DOI: ${d!.doi}'),
                  SelectableText(d!.license),
                  const SizedBox(height:8),
                  Text(originalText?a.l('Teks sumber diformat ulang untuk layar kecil.','Source text reformatted for small screens.'):'Terjemahan otomatis, bukan versi resmi penerbit atau hasil tinjauan klinis. Periksa istilah klinis dan angka pada sumber asli.',style:Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height:8),
                  Wrap(spacing:8,children:[
                    TextButton(onPressed:fontSize>14?()=>setState(()=>fontSize-=2):null,child:const Text('A−')),
                    TextButton(onPressed:fontSize<26?()=>setState(()=>fontSize+=2):null,child:const Text('A+')),
                    TextButton(onPressed:()=>original(context),child:Text(a.l('Sumber, gambar dan PDF','Source, figures and PDF'))),
                  ]),
                ])),
                const SizedBox(height:14),
                DropdownButtonFormField<int>(key:ValueKey('reading-$current-$originalText'),initialValue:current,isExpanded:true,decoration:InputDecoration(labelText:a.l('Daftar bagian','Sections')),items:[
                  for(var i=0;i<pages.length;i++)DropdownMenuItem(value:i,child:Text('${i+1}. ${pages[i].title.isEmpty?a.l('Bagian bacaan','Reading section'):pages[i].title}',overflow:TextOverflow.ellipsis)),
                ],onChanged:(v){if(v!=null)go(v);}),
                const SizedBox(height:14),
                MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  for(final block in blocks.sublist(pages[current].start,pages[current].end))
                    Padding(padding:EdgeInsets.only(top:block.heading?22:9,bottom:9),child:SelectableText(block.text,style:TextStyle(fontSize:block.heading?fontSize+3:fontSize,fontWeight:block.heading?FontWeight.w700:FontWeight.w400,height:1.75,color:MC.ink))),
                ])),
                if(current==pages.length-1)Padding(padding:const EdgeInsets.only(top:12),child:Text(a.l('Akhir naskah. Lihat publikasi asli untuk gambar, tata letak dan lampiran.','End of text. See the original publication for figures, layout and supplements.'),style:Theme.of(context).textTheme.bodySmall)),
              ],
              if(!ready)TextButton(onPressed:()=>original(context),child:Text(a.l('Lihat publikasi resmi','View official publication'))),
            ])))))),
            if(ready&&pages.isNotEmpty)SafeArea(top:false,child:Container(color:MC.white,padding:const EdgeInsets.fromLTRB(12,8,12,8),child:Column(mainAxisSize:MainAxisSize.min,children:[
              LinearProgressIndicator(value:(current+1)/pages.length,color:MC.deepTeal,backgroundColor:MC.line),
              Row(children:[
                IconButton(tooltip:a.l('Sebelumnya','Previous'),onPressed:current>0?()=>go(current-1):null,icon:const Icon(Icons.chevron_left)),
                Expanded(child:Text(a.l('Bagian ${current+1} dari ${pages.length}','Section ${current+1} of ${pages.length}'),textAlign:TextAlign.center)),
                IconButton(tooltip:a.l('Berikutnya','Next'),onPressed:current+1<pages.length?()=>go(current+1):null,icon:const Icon(Icons.chevron_right)),
              ]),
            ]))),
          ]);
        });
      }));
  }
}
