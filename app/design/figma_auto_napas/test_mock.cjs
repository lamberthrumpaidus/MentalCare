const fs=require('fs');const vm=require('vm');
let next=1;const reg=new Map(), connections=[];
class Node{
 constructor(type){this.type=type;this.id='n:'+next++;this.name=type;this.x=0;this.y=0;this.width=0;this.height=0;this.children=[];this.parent=null;this.fills=[];this.reactions=[];reg.set(this.id,this)}
 resize(w,h){this.width=w;this.height=h}
 appendChild(n){if(n.parent)n.parent.children=n.parent.children.filter(x=>x!==n);this.children.push(n);n.parent=this}
 remove(){if(this.parent)this.parent.children=this.parent.children.filter(x=>x!==this);reg.delete(this.id)}
 clone(){const n=new Node(this.type);n.name=this.name;n.width=this.width;n.height=this.height;n.x=this.x;n.y=this.y;n.characters=this.characters;n.visible=this.visible;n.reactions=this.reactions.map(r=>structuredClone(r));for(const c of this.children)n.appendChild(c.clone());return n}
 findOne(fn){for(const c of this.children){if(fn(c))return c;const deep=c.findOne(fn);if(deep)return deep}return null}
 async setReactionsAsync(r){this.reactions=r;connections.push({name:this.name,rx:r})}
}
const page=new Node('PAGE');page.flowStartingPoints=[];page.name='Original mentalcare';
const base=new Node('FRAME');base.name='Napas MentalCare awal';base.resize(440,956);page.appendChild(base);
let result='';
const make=(type)=>{const n=new Node(type);page.appendChild(n);return n};
const figma={currentPage:page,createFrame:()=>make('FRAME'),createRectangle:()=>make('RECTANGLE'),createEllipse:()=>make('ELLIPSE'),createText:()=>make('TEXT'),createSection:()=>make('SECTION'),loadFontAsync:async()=>{},closePlugin:(s)=>{result=s},viewport:{scrollAndZoomIntoView:()=>{}}};
page.selection=[base];
(async()=>{await vm.runInNewContext(fs.readFileSync(__dirname+'/code.js','utf8'),{figma,Promise,Number,Math,parseInt,String,console},{timeout:120000});
const section=page.children.find(x=>x.type==='SECTION'&&x.name==='MENTALCARE • NAPAS OTOMATIS 16 DETIK');
const frames=section?.children.filter(x=>x.type==='FRAME')||[];
const after=frames.filter(f=>f.reactions.some(r=>r.trigger.type==='AFTER_TIMEOUT')).length;
const counts=frames.map(f=>f.findOne(n=>n.name==='MC_Timer_Count')?.characters);
const autoLinked=base.reactions.some(r=>r.trigger.type==='AFTER_TIMEOUT');
console.log(JSON.stringify({frames:frames.length,after,counts,autoLinked,msg:result,start:page.flowStartingPoints}));
if(frames.length!==17||after!==16||counts[0]!=='04'||counts[16]!=='✓'||!autoLinked)process.exitCode=1;
})().catch(e=>{console.error(e);process.exitCode=1});
