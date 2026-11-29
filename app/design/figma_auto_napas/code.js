/* MentalCare — breathing auto prototype, editable Figma Design frames.
 * Run with ONE original breathing FRAME selected in the Figma Design editor.
 * Creates a fresh 17-frame horizontal flow by cloning the existing screen.
 * Keeps the original header, logo, nav and Figma page untouched except for
 * appending an After Delay reaction to the selected breathing frame.
 */
(async () => {
  const SECTION_NAME = 'MENTALCARE • NAPAS OTOMATIS 16 DETIK';
  const screen = figma.currentPage.selection.find(n => n.type === 'FRAME');
  if (!screen) {
    figma.closePlugin('Pilih satu FRAME Napas asli di Figma Design sebelum menjalankan plugin.');
    return;
  }
  await figma.loadFontAsync({family:'Inter', style:'Regular'});
  await figma.loadFontAsync({family:'Inter', style:'Semi Bold'});
  await figma.loadFontAsync({family:'Inter', style:'Bold'});

  const BLUE = '#EAF5FF', WHITE = '#FFFFFF', MINT = '#EAFBF5';
  const TEAL = '#14B8A6', DARK = '#0C9689', INK = '#20324A', MUTED = '#62758C';
  const size = {width:screen.width, height:screen.height};
  if (size.width < 350 || size.height < 650) {
    figma.closePlugin('Pilih frame layar Napas berukuran mobile, bukan elemen kecil.');
    return;
  }
  const rgb = hex => ({r:parseInt(hex.substring(1,3),16)/255,
    g:parseInt(hex.substring(3,5),16)/255,
    b:parseInt(hex.substring(5,7),16)/255});
  const paint = hex => [{type:'SOLID',color:rgb(hex)}];
  const row = (x,y,w,h,hex,rad=0,parent) => {
    const n=figma.createRectangle();(parent||figma.currentPage).appendChild(n);
    n.x=x;n.y=y;n.resize(w,h);n.fills=paint(hex);n.cornerRadius=rad;return n;
  };
  const txt = (parent,label,x,y,w,fontSize,color=INK,bold=false) => {
    const n=figma.createText();parent.appendChild(n);n.fontName={family:'Inter',style:bold?'Bold':'Regular'};
    n.characters=label;n.fontSize=fontSize;n.fills=paint(color);n.textAutoResize='HEIGHT';
    n.resize(w, Math.ceil(fontSize*1.65));n.x=x;n.y=y;return n;
  };
  const setText=(parent,name,label)=> {
    const node=parent.findOne(n=>n.type==='TEXT'&&n.name===name);
    if (node) node.characters=label;
  };
  const phases=['Tarik napas','Tahan napas','Hembuskan','Istirahat'];
  const notes=['Tarik perlahan','Tahan jika nyaman','Hembuskan perlahan','Ambil jeda'];
  const scaleFactor=(i)=>{
    const p=Math.floor(i/4),progress=(i%4)/4;
    if(p===0)return .78+.22*progress;
    if(p===1)return 1.0;
    if(p===2)return 1.0-.22*progress;
    return .78;
  };

  const existing=figma.currentPage.children.find(n=>n.type==='SECTION' && n.name===SECTION_NAME);
  if (existing) existing.remove();
  const right=figma.currentPage.children.reduce((m,n)=>Math.max(m,Number(n.x||0)+Number(n.width||0)),0);
  const section=figma.createSection();section.name=SECTION_NAME;section.x=right+180;section.y=0;
  const frames=[];
  const first=screen.clone();section.appendChild(first);
  first.name='NAPAS OTOMATIS • 00:16 • Tarik';
  // Screen-relative dimensions preserve the original portrait device frame size.
  const w=size.width,h=size.height;
  const cover=row(0,148,w,h-255,BLUE,0,first);cover.name='MC_Timer_Cover';
  const panelX=20,panelW=w-40,panelY=278,panelH=435;
  txt(first,'Latihan Napas',22,177,w-44,23,INK,true).name='MC_Timer_Title';
  txt(first,'Ikuti lingkaran bergerak. Tidak perlu tap tiap detik.',22,216,w-44,12,MUTED).name='MC_Timer_Subtitle';
  const panel=row(panelX,panelY,panelW,panelH,WHITE,20,first);panel.name='MC_Timer_Panel';
  const phaseLabel=txt(first,'Tarik napas',panelX+28,panelY+52,panelW-56,22,INK,true);
  phaseLabel.name='MC_Timer_Phase';phaseLabel.textAlignHorizontal='CENTER';
  const baseSize=190;
  const circ=figma.createEllipse();first.appendChild(circ);
  circ.name='MC_Timer_Circle';circ.resize(baseSize*.78,baseSize*.78);
  circ.fills=paint(MINT);circ.strokes=paint(TEAL);circ.strokeWeight=2;
  circ.x=(w-circ.width)/2;circ.y=panelY+125+(baseSize-circ.height)/2;
  const count=txt(first,'04',panelX+100,panelY+172,panelW-200,63,DARK,true);
  count.name='MC_Timer_Count';count.textAlignHorizontal='CENTER';
  const second=txt(first,'detik',panelX+100,panelY+244,panelW-200,12,MUTED);
  second.name='MC_Timer_Seconds';second.textAlignHorizontal='CENTER';
  const note=txt(first,notes[0],panelX+35,panelY+332,panelW-70,13,MUTED);
  note.name='MC_Timer_Note';note.textAlignHorizontal='CENTER';
  const remain=txt(first,'Sisa 00:16',panelX+35,panelY+385,panelW-70,13,DARK,true);
  remain.name='MC_Timer_Remaining';remain.textAlignHorizontal='CENTER';
  const progress=row(panelX+23,panelY+367,panelW-46,7,BLUE,3,first);progress.name='MC_Timer_ProgressBase';
  const progressFill=row(panelX+23,panelY+367,1,7,TEAL,3,first);progressFill.name='MC_Timer_ProgressFill';
  const endButton=row(50,755,w-100,52,TEAL,14,first);endButton.name='MC_Timer_RepeatButton';endButton.visible=false;
  const repeat=txt(first,'Ulangi latihan',70,767,w-140,14,WHITE,true);
  repeat.name='MC_Timer_RepeatLabel';repeat.textAlignHorizontal='CENTER';repeat.visible=false;
  frames.push(first);
  // Clone the SAME named node structure; Smart Animate interpolates circle size.
  for(let i=1;i<=16;i++){
    const f=first.clone();section.appendChild(f);frames.push(f);
  }
  for(let i=0;i<frames.length;i++){
    const f=frames[i];f.x=30+i*(w+64);f.y=65;
    const complete=i===16;
    const phase=complete?3:Math.floor(i/4);
    f.name=complete?'NAPAS OTOMATIS • SELESAI':`NAPAS OTOMATIS • ${String(16-i).padStart(2,'0')} DETIK • ${phases[phase]}`;
    setText(f,'MC_Timer_Phase',complete?'Latihan selesai':phases[phase]);
    setText(f,'MC_Timer_Count',complete?'✓':String(4-(i%4)).padStart(2,'0'));
    setText(f,'MC_Timer_Note',complete?'Satu putaran selesai':notes[phase]);
    setText(f,'MC_Timer_Remaining',`Sisa 00:${String(16-i).padStart(2,'0')}`);
    const circle=f.findOne(n=>n.name==='MC_Timer_Circle');
    if(circle){const dimension=baseSize*(complete?.78:scaleFactor(i));circle.resize(dimension,dimension);
      circle.x=(w-dimension)/2;circle.y=panelY+125+(baseSize-dimension)/2;}
    const bar=f.findOne(n=>n.name==='MC_Timer_ProgressFill');
    if(bar)bar.resize(Math.max(1,(panelW-46)*i/16),7);
    const btn=f.findOne(n=>n.name==='MC_Timer_RepeatButton');
    const label=f.findOne(n=>n.name==='MC_Timer_RepeatLabel');
    if(btn)btn.visible=complete;if(label)label.visible=complete;
  }
  const autoTrigger=(destination)=>({trigger:{type:'AFTER_TIMEOUT',timeout:0.82},
    actions:[{type:'NODE',destinationId:destination.id,navigation:'NAVIGATE',
      transition:{type:'SMART_ANIMATE',duration:0.18,easing:{type:'EASE_IN_AND_OUT'}}}]});
  for(let i=0;i<16;i++) await frames[i].setReactionsAsync([autoTrigger(frames[i+1])]);
  const repeatNode=frames[16].findOne(n=>n.name==='MC_Timer_RepeatButton');
  if(repeatNode)await repeatNode.setReactionsAsync([{trigger:{type:'ON_CLICK'},
    actions:[{type:'NODE',destinationId:frames[0].id,navigation:'NAVIGATE',
      transition:{type:'DISSOLVE',duration:0.15,easing:{type:'EASE_OUT'}}}]}]);
  const oldReactions=(screen.reactions||[]).filter(r=>r.trigger.type!=='AFTER_TIMEOUT');
  await screen.setReactionsAsync([...oldReactions,{
    trigger:{type:'AFTER_TIMEOUT',timeout:0.2},
    actions:[{type:'NODE',destinationId:frames[0].id,navigation:'NAVIGATE',
      transition:{type:'DISSOLVE',duration:0.1,easing:{type:'EASE_OUT'}}}],
  }]);
  const starts=figma.currentPage.flowStartingPoints||[];
  figma.currentPage.flowStartingPoints=[...starts.filter(x=>x.name!=='MentalCare Napas Otomatis'),
    {nodeId:frames[0].id,name:'MentalCare Napas Otomatis'}];
  section.resize(frames.length*(w+64)+24,h+125);
  figma.currentPage.selection=[section];figma.viewport.scrollAndZoomIntoView([frames[0]]);
  figma.closePlugin('Napas otomatis dibuat: 17 layar, sekitar 16 detik, tanpa tap tiap hitungan.');
})();
