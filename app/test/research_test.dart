import 'package:flutter_test/flutter_test.dart';
import 'package:mentalcare/screens/research.dart';

String article(String license, {bool body=true}) => '''
<article xmlns:xlink="http://www.w3.org/1999/xlink"><front><article-meta>
<article-id pub-id-type="doi">10.0000/fixture</article-id>
<contrib-group><contrib contrib-type="author"><name><surname>Example</surname><given-names>Test</given-names></name></contrib></contrib-group>
<permissions><license xlink:href="$license"/></permissions>
<abstract><p>Abstract fixture.</p></abstract>
</article-meta></front>${body?'<body><sec><title>Methods</title><p>Original paragraph.</p><table-wrap><table><tr><td>A</td><td>B</td></tr></table></table-wrap></sec></body>':''}</article>
''';

void main(){
  test('numbered journal headings resolve to their actual Indonesian titles',(){
    final source=<ReadingBlock>[
      (heading:true,text:'Abstract'),(heading:false,text:'Abstract body'),
      (heading:true,text:'2.2.'),(heading:true,text:'Anxiety and insomnia'),
      (heading:false,text:'Body'),(heading:true,text:'Table 1'),(heading:false,text:'Data'),
      (heading:true,text:'3'),(heading:true,text:'Methods'),(heading:false,text:'Method body'),
    ];
    final translated=<ReadingBlock>[
      (heading:true,text:'Abstract'),(heading:false,text:'Isi abstrak'),
      (heading:true,text:'2,2.'),(heading:true,text:'Kecemasan dan insomnia'),
      (heading:false,text:'Isi'),(heading:true,text:'Tabel 1'),(heading:false,text:'Data'),
      (heading:true,text:'3'),(heading:true,text:'Metode'),(heading:false,text:'Isi metode'),
    ];
    final pages=<ReadingPage>[
      (start:0,end:2,title:'Abstract'),(start:2,end:3,title:'2.2.'),
      (start:3,end:5,title:'Anxiety and insomnia'),(start:5,end:7,title:'Table 1'),
      (start:7,end:10,title:'3'),
    ];
    expect(readingNavigationTitles(pages,source,translated,original:false),[
      'Abstrak','2.2 Kecemasan dan insomnia','2.2 Kecemasan dan insomnia (lanjutan)',
      '2.2 Kecemasan dan insomnia (lanjutan)','3 Metode',
    ]);
    expect(readingNavigationTitles(pages,source,source,original:true),[
      'Abstract','2.2 Anxiety and insomnia','2.2 Anxiety and insomnia (continued)',
      '2.2 Anxiety and insomnia (continued)','3 Methods',
    ]);
    expect(pages.expand((p)=>source.sublist(p.start,p.end)),source);
  });
  test('missing section title uses an honest localized fallback',(){
    final source=<ReadingBlock>[(heading:true,text:'4.1'),(heading:false,text:'Body')];
    final pages=readingPages(source);
    expect(readingNavigationTitles(pages,source,source,original:false),['Subbagian 4.1']);
    expect(readingNavigationTitles(pages,source,source,original:true),['Subsection 4.1']);
    final plain=<ReadingBlock>[(heading:false,text:'Text without a heading')];
    expect(readingNavigationTitles(readingPages(plain),plain,plain,original:false),['Bagian bacaan']);
  });
  test('uses the actual original heading if machine translation is only a number',(){
    final source=<ReadingBlock>[(heading:true,text:'Stress and sleep'),(heading:false,text:'Body')];
    final translated=<ReadingBlock>[(heading:true,text:'1'),(heading:false,text:'Isi')];
    expect(readingNavigationTitles(readingPages(source),source,translated,original:false),['Stress and sleep']);
  });
  test('pagination preserves every block in order in long articles',(){
    final blocks=List<ReadingBlock>.generate(137,(i)=>(heading:i%11==0,text:'Block $i'));
    final pages=readingPages(blocks,pageSize:24);
    expect(pages.first.start,0);
    expect(pages.last.end,blocks.length);
    expect(pages.every((p)=>p.end>p.start&&p.end-p.start<=24),isTrue);
    final reconstructed=pages.expand((p)=>blocks.sublist(p.start,p.end)).toList();
    expect(reconstructed,blocks);
    for(var i=1;i<pages.length;i++){expect(pages[i-1].end,pages[i].start);}
  });
  test('pagination handles empty and single-block articles',(){
    expect(readingPages([]),isEmpty);
    expect(readingPages([(heading:false,text:'Only paragraph')]).single.end,1);
  });
  test('Indonesian and original section boundaries remain identical',(){
    final a=List<ReadingBlock>.generate(71,(i)=>(heading:i%7==0,text:'Original $i'));
    final b=List<ReadingBlock>.generate(71,(i)=>(heading:i%7==0,text:'Terjemahan $i'));
    expect(readingPages(a).map((p)=>(p.start,p.end)),readingPages(b).map((p)=>(p.start,p.end)));
  });
  test('CC BY article keeps attribution and original text',(){
    final result=ResearchDocument.parse(article('https://creativecommons.org/licenses/by/4.0/'));
    expect(result.authors,'Test Example');
    expect(result.doi,'10.0000/fixture');
    expect(result.blocks.map((b)=>b.text),containsAll(['Abstract fixture.','Methods','Original paragraph.','A | B']));
  });
  test('restricted license is rejected',(){
    expect(()=>ResearchDocument.parse(article('https://creativecommons.org/licenses/by-nc/4.0/')),throwsFormatException);
  });
  test('missing article body is rejected',(){
    expect(()=>ResearchDocument.parse(article('https://creativecommons.org/licenses/by/4.0/',body:false)),throwsFormatException);
  });
}
