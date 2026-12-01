// Create by LamberthRumpaidus
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    if(unique.isNotEmpty)return unique.values.toList()..sort((a,b)=>b.year.compareTo(a.year));
  }catch(_){}
  // Real discovery fallback: no fabricated or guessed bibliographic records.
  final unique=<String,Paper>{};
  await Future.wait(topics.map((topic) async {
    try{
      final query='(TITLE_ABS:"university students" OR TITLE_ABS:"college students" OR TITLE_ABS:"medical students") AND TITLE_ABS:"${topic.$3}" AND OPEN_ACCESS:Y AND HAS_FT:Y AND SRC:MED AND LANG:eng AND NOT PUB_TYPE:"retracted publication" AND NOT PUB_TYPE:"retraction of publication"';
      final uri=Uri.https('www.ebi.ac.uk','/europepmc/webservices/rest/search',{'query':query,'format':'json','resultType':'core','pageSize':'40'});
      final response=await http.get(uri).timeout(const Duration(seconds:20));
      if(response.statusCode!=200)return;
      final result=(jsonDecode(utf8.decode(response.bodyBytes))['resultList']['result'] as List);
      for(final r in result){
        final id=r['pmcid']?.toString()??'',title=r['title']?.toString()??'',journal=(r['journalTitle']??r['journalInfo']?['journal']?['title'])?.toString()??'';
        final license=(r['license']?.toString()??'').toLowerCase().replaceAll(RegExp(r'[^a-z]'),'');
        if(!RegExp(r'^PMC[0-9]+$').hasMatch(id)||title.isEmpty||journal.isEmpty||r['isOpenAccess']!='Y'||r['hasFullTextXML']=='N'||r['isRetracted']=='Y'||!['ccby','ccbylicense'].contains(license))continue;
        if('${r['pubTypeList']} ${r['commentCorrectionList']}'.toLowerCase().contains('retract'))continue;
        unique.putIfAbsent(id,()=>(id:id,title:title,titleId:'',journal:journal,year:r['pubYear']?.toString()??'',topicId:topic.$1,topicEn:topic.$2,authors:r['authorString']?.toString()??''));
      }
    }catch(_){}
  }));
  if(unique.isEmpty)throw StateError('Catalog unavailable');
  return unique.values.toList()..sort((a,b)=>b.year.compareTo(a.year));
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
          else if(snapshot.hasError)MCPanel(child:Column(children:[Text(a.l('Katalog belum dapat dimuat.','Catalog unavailable.')),TextButton(onPressed:()=>setState((){year='';catalog=loadResearchCatalog();}),child:Text(a.l('Coba lagi','Retry')))]))
          else if(papers.isEmpty)EmptyView(a.l('Tidak ada publikasi yang sesuai.','No matching publications.'))
          else ...[
            for(final p in papers.take(limit))Padding(padding:const EdgeInsets.only(bottom:12),child:FeatureTile(
              title:a.isEnglish||showOriginal?p.title:p.titleId.isNotEmpty?p.titleId:a.l('Penelitian: ${p.topicId}','Research: ${p.topicEn}'),
              subtitle:'${p.journal} · ${p.year}\n${p.authors}'+(!a.isEnglish&&!showOriginal&&p.titleId.isEmpty?'\nTerjemahan belum tersedia':''),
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
  bool originalText=false;
  double fontSize=16;
  @override void initState(){super.initState();document=fetchResearch(widget.paper);translated=IndonesianText.load(widget.paper);}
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
        final useOriginal=originalText||a.isEnglish;
        final idText=translation.data;
        final blocks=useOriginal?d?.blocks:idText?.blocks;
        return PaddedScroll(children:[
          PageIntro(useOriginal?p.title:idText?.title??(p.titleId.isNotEmpty?p.titleId:a.l('Penelitian: ${p.topicId}','Research: ${p.topicEn}')),'${p.journal} · ${p.year} · ${p.id}',tag:'Open Access'),
          if(!a.isEnglish)SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(originalText?'Bahasa asli':'Bahasa Indonesia'),subtitle:Text(originalText?'Naskah sumber':'Terjemahan mesin; bukan versi resmi penerbit'),value:originalText,onChanged:(v)=>setState(()=>originalText=v)),
          OutlinedButton.icon(onPressed:()=>original(context),icon:const Icon(Icons.open_in_new),label:Text(a.l('Publikasi asli, gambar dan PDF','Original publication, figures and PDF'))),
          const SizedBox(height:12),
          if(snapshot.connectionState!=ConnectionState.done)const Center(child:CircularProgressIndicator())
          else if(snapshot.hasError||d==null)MCPanel(child:Column(children:[
            Text(a.l('Teks belum dapat dimuat atau lisensi belum dapat dikonfirmasi.','Text could not be loaded or its license could not be confirmed.')),
            TextButton(onPressed:()=>setState(()=>document=fetchResearch(p)),child:Text(a.l('Coba lagi','Retry'))),
          ]))
          else if(!useOriginal&&translation.connectionState!=ConnectionState.done)const Center(child:CircularProgressIndicator())
          else if(!useOriginal&&idText==null)MCPanel(child:Column(children:[Text('Terjemahan Indonesia belum tersedia untuk publikasi ini.'),TextButton(onPressed:()=>setState(()=>originalText=true),child:const Text('Baca bahasa asli'))]))
          else ...[
            MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              if(d.authors.isNotEmpty)SelectableText(d.authors),
              if(d.doi.isNotEmpty)SelectableText('DOI: ${d.doi}'),
              const SizedBox(height:6),SelectableText(d.license),
              const SizedBox(height:8),
              Text(useOriginal?a.l('Teks asli diformat ulang. Lihat sumber untuk gambar dan lampiran.','Original text reformatted; see the source for figures and supplements.'):'Terjemahan otomatis dari teks asli, bukan versi resmi penerbit atau hasil tinjauan klinis. Periksa naskah asli untuk angka, istilah klinis, dan keputusan kesehatan. Referensi bibliografi dipertahankan.',style:Theme.of(context).textTheme.bodySmall),
              Wrap(children:[
                TextButton(onPressed:fontSize>14?()=>setState(()=>fontSize-=2):null,child:const Text('A−')),
                TextButton(onPressed:fontSize<24?()=>setState(()=>fontSize+=2):null,child:const Text('A+')),
              ]),
              for(final b in blocks??<ReadingBlock>[])Padding(padding:EdgeInsets.only(top:b.heading?18:7,bottom:5),child:SelectableText(b.text,style:TextStyle(fontSize:b.heading?fontSize+2:fontSize,fontWeight:b.heading?FontWeight.w700:FontWeight.w400,height:1.65,color:MC.ink))),
            ])),
          ],
        ]);
        });
      }));
  }
}
