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
