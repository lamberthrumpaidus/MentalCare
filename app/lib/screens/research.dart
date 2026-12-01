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

typedef Paper = ({String id, String title, String journal, String year, String topicId, String topicEn});
const researchPapers = <Paper>[
  (id:'PMC10553303',title:'The effect of mindfulness interventions on stress in medical students: A systematic review and meta-analysis',journal:'PLOS ONE',year:'2023',topicId:'Stres mahasiswa',topicEn:'Student stress'),
  (id:'PMC9944037',title:'Effects of online mindfulness-based interventions on the mental health of university students: A systematic review and meta-analysis',journal:'Frontiers in Psychology',year:'2023',topicId:'Mindfulness dan kecemasan',topicEn:'Mindfulness and anxiety'),
  (id:'PMC12827587',title:'Influence of physical activity on perceived stress and mental health in university students: a systematic review',journal:'Frontiers in Sports and Active Living',year:'2026',topicId:'Aktivitas fisik',topicEn:'Physical activity'),
];

class ResearchLibrary extends StatefulWidget {
  const ResearchLibrary({super.key});
  @override State<ResearchLibrary> createState()=>_ResearchLibraryState();
}
class _ResearchLibraryState extends State<ResearchLibrary> {
  String query='';
  @override Widget build(BuildContext context) {
    final a=AppScope.of(context);
    final q=query.trim().toLowerCase();
    final papers=researchPapers.where((p)=>[p.title,p.journal,p.year,p.id,p.topicId,p.topicEn].join(' ').toLowerCase().contains(q));
    return ContentPage(title:a.l('Jurnal Ilmiah','Scientific journals'),body:PaddedScroll(children:[
      PageIntro(a.l('Perpustakaan penelitian','Research library'),a.l('Publikasi ilmiah Open Access asli tentang kesehatan mental mahasiswa. Teks tersedia dalam bahasa asli penerbit.','Original open-access research on student mental health, in the original publication language.')),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:a.l('Cari judul, topik atau tahun','Search title, topic or year'))),
      const SizedBox(height:12),
      if(papers.isEmpty)EmptyView(a.l('Tidak ada publikasi yang sesuai.','No matching publications.')),
      for(final p in papers)Padding(padding:const EdgeInsets.only(bottom:12),child:FeatureTile(
        title:p.title,subtitle:'${p.journal} · ${p.year} · ${a.l(p.topicId,p.topicEn)}',
        tag:'Open Access',onTap:()=>openPage<void>(context,ResearchReader(paper:p)))),
      Text(a.l('Penelitian tidak menggantikan konsultasi tenaga kesehatan.','Research does not replace professional care.'),style:Theme.of(context).textTheme.bodySmall),
    ]));
  }
}

class ResearchDocument {
  const ResearchDocument(this.authors,this.doi,this.license,this.blocks);
  final String authors,doi,license;
  final List<({bool heading,String text})> blocks;
  static String clean(String s)=>s.replaceAll(RegExp(r'\s+'),' ').trim();
  static ResearchDocument parse(String xml) {
    final doc=XmlDocument.parse(xml);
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

class ResearchReader extends StatefulWidget {
  const ResearchReader({super.key,required this.paper});
  final Paper paper;
  @override State<ResearchReader> createState()=>_ResearchReaderState();
}
class _ResearchReaderState extends State<ResearchReader> {
  late Future<ResearchDocument> document;
  double fontSize=16;
  @override void initState(){super.initState();document=fetchResearch(widget.paper);}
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
        return PaddedScroll(children:[
          PageIntro(p.title,'${p.journal} · ${p.year} · ${p.id}',tag:'Open Access'),
          OutlinedButton.icon(onPressed:()=>original(context),icon:const Icon(Icons.open_in_new),label:Text(a.l('Publikasi asli, gambar dan PDF','Original publication, figures and PDF'))),
          const SizedBox(height:12),
          if(snapshot.connectionState!=ConnectionState.done)const Center(child:CircularProgressIndicator())
          else if(snapshot.hasError||d==null)MCPanel(child:Column(children:[
            Text(a.l('Teks belum dapat dimuat atau lisensi belum dapat dikonfirmasi.','Text could not be loaded or its license could not be confirmed.')),
            TextButton(onPressed:()=>setState(()=>document=fetchResearch(p)),child:Text(a.l('Coba lagi','Retry'))),
          ]))
          else ...[
            MCPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              if(d.authors.isNotEmpty)SelectableText(d.authors),
              if(d.doi.isNotEmpty)SelectableText('DOI: ${d.doi}'),
              const SizedBox(height:6),SelectableText(d.license),
              const SizedBox(height:8),
              Text(a.l('Versi teks asli yang diformat ulang untuk layar kecil; tata letak, gambar dan lampiran lihat publikasi asli.','Original text reformatted for small screens; see the source for layout, figures and supplements.'),style:Theme.of(context).textTheme.bodySmall),
              Wrap(children:[
                TextButton(onPressed:fontSize>14?()=>setState(()=>fontSize-=2):null,child:const Text('A−')),
                TextButton(onPressed:fontSize<24?()=>setState(()=>fontSize+=2):null,child:const Text('A+')),
              ]),
              for(final b in d.blocks)Padding(padding:EdgeInsets.only(top:b.heading?18:7,bottom:5),child:SelectableText(b.text,style:TextStyle(fontSize:b.heading?fontSize+2:fontSize,fontWeight:b.heading?FontWeight.w700:FontWeight.w400,height:1.65,color:MC.ink))),
            ])),
          ],
        ]);
      }));
  }
}
