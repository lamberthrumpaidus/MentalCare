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
