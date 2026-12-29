import { readFile,writeFile,mkdir,access } from 'node:fs/promises';
import { dirname,resolve,join } from 'node:path';
import { fileURLToPath,pathToFileURL } from 'node:url';
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
const here=dirname(fileURLToPath(import.meta.url));
const out=resolve(here,'../../build/canvas-qa');
await mkdir(out,{recursive:true});
const filename=id=>id==='activity'?'activities':id;
const escape=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const exists=async file=>{try{await access(join(out,file));return true;}catch{return false;}};
// Preserve exact artifact identity, and exclude files with an invalid PNG
// signature or unexpected viewport from coverage. This is not a visual pass.
const signature=Buffer.from([137,80,78,71,13,10,26,10]);
async function captureEvidence(file){
  if(!(await exists(file)))return {file,present:false,valid:false};
  const bytes=await readFile(join(out,file));
  const png=bytes.length>=33&&bytes.subarray(0,8).equals(signature)&&bytes.toString('ascii',12,16)==='IHDR';
  const width=png?bytes.readUInt32BE(16):null,height=png?bytes.readUInt32BE(20):null;
  return {file,present:true,valid:png&&width===390&&height===824,width,height,bytes:bytes.length,sha256:createHash('sha256').update(bytes).digest('hex')};
}
async function verifyStandaloneHtml(){
  // CI already installs this exact Chromium/Playwright pair for the Canvas.
  const require=createRequire(import.meta.url);
  const { chromium }=require(join(process.env.RUNNER_TEMP,'canvas-browser/node_modules/playwright'));
  let executablePath;
  for(const name of ['google-chrome','chromium']){
    try{executablePath=execFileSync('which',[name],{encoding:'utf8'}).trim();break;}catch{}
  }
  const browser=await chromium.launch({executablePath,args:['--no-sandbox','--allow-file-access-from-files']});
  const page=await browser.newPage({viewport:{width:1220,height:824},deviceScaleFactor:1});
  const errors=[],network=[];
  page.on('pageerror',error=>errors.push(String(error)));
  page.on('request',request=>{if(/^https?:/i.test(request.url()))network.push(request.url());});
  await page.route(/^https?:\/\//i,route=>route.abort());
  const keys=['reference','light','francesco'];
  const controls=keys.map(key=>page.locator('#toggle-'+key));
  const assert=(condition,message)=>{if(!condition)throw new Error(message);};
  const verified=[];
  try{
    await page.goto(pathToFileURL(join(out,'Quokka_confronto_3_colonne.html')).href,{waitUntil:'load'});
    const initial=await Promise.all(controls.map(control=>control.isChecked()));
    assert(JSON.stringify(initial)===JSON.stringify([false,true,true]),'Wrong standalone switch defaults');
    assert(await page.locator('main section[data-id]').count()===117,'Wrong standalone screen count');
    // Real keyboard activation is independent of the other two switches.
    await controls[0].focus();
    await controls[0].press('Space');
    assert(await controls[0].isChecked()&&await controls[1].isChecked()&&await controls[2].isChecked(),'Keyboard switch activation was not independent');
    for(let mask=0;mask<8;mask++){
      const on=keys.map((_,index)=>Boolean(mask&(1<<index)));
      for(let index=0;index<keys.length;index++){
        await controls[index].setChecked(on[index]);
      }
      const result=await page.evaluate(({keys,on})=>{
        const sections=[...document.querySelectorAll('main section[data-id]')];
        const shown=element=>Boolean(element&&element.getClientRects().length);
        const mismatched=sections.filter(section=>keys.some((key,index)=>shown(section.querySelector('.col-'+key))!==on[index])).map(section=>section.dataset.id);
        return {count:sections.length,mismatched,
          allOff:shown(document.getElementById('all-off')),
          checked:keys.map(key=>document.getElementById('toggle-'+key).checked),
          visibleColumns:Number(document.body.style.getPropertyValue('--visible'))};
      },{keys,on});
      assert(result.count===117&&result.mismatched.length===0,'Column visibility mismatch in state '+mask+': '+result.mismatched.join(','));
      assert(JSON.stringify(result.checked)===JSON.stringify(on),'Switch state mismatch '+mask);
      const n=on.filter(Boolean).length;
      assert(result.allOff===(n===0)&&result.visibleColumns===Math.max(1,n),'All-off/grid mismatch '+mask);
      verified.push({mask,enabled:keys.filter((_,index)=>on[index]),sections:result.count});
    }
    // With all columns enabled, verify real visible PNG decode in the first
    // triple and the final one that has all three screenshots.
    const triples=page.locator('main section[data-native="2"]');
    for(const section of [triples.first(),triples.last()]){
      await section.scrollIntoViewIfNeeded();
      for(const key of keys){
        const decoded=await section.locator('.col-'+key+' img').evaluate(async img=>{
          img.loading='eager';
          await img.decode();
          return [img.naturalWidth,img.naturalHeight];
        });
        assert(decoded[0]===390&&decoded[1]===824,'Standalone browser decoded wrong viewport');
      }
    }
    await controls[0].setChecked(false);
    await page.setViewportSize({width:390,height:824});
    const scroll=await triples.first().locator('.scroll').evaluate(el=>({width:el.clientWidth,scrollWidth:el.scrollWidth}));
    assert(scroll.scrollWidth>scroll.width,'Mobile two-column comparison must scroll horizontally');
    assert(errors.length===0&&network.length===0,'Standalone browser errors or external requests');
    await writeFile(join(out,'html_browser_qa.json'),JSON.stringify({
      engine:'Chromium/Playwright',screen_count:117,initial,keyboard_switch:true,
      states:verified,mobile_horizontal_scroll:scroll,decoded_sample_images:6,
      external_requests:network.length,page_errors:errors.length,
      note:'Standalone HTML interaction and sampled browser image decode, not native fidelity acceptance.',
    },null,2));
    console.log('Standalone Chromium QA: 8/8 independent switch states, 117 sections, keyboard and mobile scroll, 6 decoded images.');
  }finally{await browser.close();}
}
if(process.argv.includes('--compare')){
  // The PR head and the CI checkout/merge SHA are distinct evidence.
  const verifiedSha=value=>typeof value==='string'&&/^[a-f0-9]{40}$/.test(value)?value:null;
  let branchHead=null;
  if(process.env.GITHUB_EVENT_PATH){
    try{
      const event=JSON.parse(await readFile(process.env.GITHUB_EVENT_PATH,'utf8'));
      branchHead=verifiedSha(event.pull_request?.head?.sha);
    }catch{ /* Local runs and non-PR events may not have a PR head. */ }
  }
  const workflowSha=verifiedSha(process.env.GITHUB_SHA);
  const runNumber=/^\d+$/.test(process.env.GITHUB_RUN_NUMBER??'')?process.env.GITHUB_RUN_NUMBER:null;
  const evidenceLabel=[runNumber?'CI #'+runNumber:null,branchHead?'branch '+branchHead.slice(0,8):null,workflowSha?'checkout '+workflowSha.slice(0,8):null].filter(Boolean).join(' · ');
  const atlas=JSON.parse(await readFile(join(out,'atlas.json'),'utf8'));
  const cols=[['reference','Mockup · Canvas originale'],['light','Nuovo Roberto'],['francesco','Francesco · 93bb522']];
  let complete=0,partial=0,unpaired=0,roberto=0,francesco=0,dark=0; const sections=[],missing=[],screens=[];
  for(const screen of atlas){
    const entries=await Promise.all([...cols.map(([key])=>key),'dark'].map(async key=>[key,await captureEvidence(key+'-'+filename(screen.id)+'.png')]));
    const captures=Object.fromEntries(entries);
    screens.push({id:screen.id,name:screen.name,html_anchor:'screen-'+screen.id,captures});
    const files=cols.map(([key])=>captures[key].valid?captures[key].file:null);
    const native=files.slice(1).filter(Boolean).length;
    if(files[1])roberto++; if(files[2])francesco++; if(captures.dark.valid)dark++;
    if(native===2&&files[0])complete++;else if(native)partial++;else unpaired++;
    const figures=[];
    for(let i=0;i<cols.length;i++){
      const [key,label]=cols[i],file=files[i];
      figures.push('<figure class="col-'+key+'"><figcaption>'+escape(label)+'</figcaption>'+(file?'<img loading="lazy" alt="'+escape(screen.name+' — '+label)+'" src="data:image/png;base64,'+(await readFile(join(out,file))).toString('base64')+'">':'<div class="unavailable">Cattura non disponibile</div>')+'</figure>');
    }
    const section='<section id="screen-'+escape(screen.id)+'" data-native="'+native+'" data-id="'+escape(screen.id)+'"><h2>'+escape(screen.name)+'</h2><div class="scroll"><div class="pair">'+figures.join('')+'</div></div></section>';
    (native?sections:missing).push(section);
  }
  // Coverage counts paired IDs; exact image identity is a separate check.
  // The pinned Francesco gallery is a single native timeline route for both
  // conceptual gallery/chronology IDs. Do not silently call it two states.
  const hashGroups={};
  for(const key of ['reference','light','dark','francesco']){
    const byHash=new Map();
    for(const row of screens){
      const capture=row.captures[key];
      if(!capture.valid)continue;
      const list=byHash.get(capture.sha256)??[];
      list.push(row.id);byHash.set(capture.sha256,list);
    }
    hashGroups[key]=[...byHash.values()];
  }
  const uniqueHashes=Object.fromEntries(Object.entries(hashGroups).map(([key,groups])=>[key,groups.length]));
  const duplicateIds=Object.fromEntries(Object.entries(hashGroups).map(([key,groups])=>[key,groups.filter(ids=>ids.length>1)]));
  const baselineNote=duplicateIds.francesco.length
    ? ' Francesco: '+francesco+' acquisizioni, '+uniqueHashes.francesco+' immagini distinte; le viste '+duplicateIds.francesco.map(ids=>ids.join(' / ')).join('; ')+' hanno lo stesso hash.'+(duplicateIds.francesco.some(ids=>ids.includes('gallery')&&ids.includes('timeline'))?' Nella baseline fissata Galleria e Cronologia sono un solo percorso nativo, non due stati distinti.':'')
    : '';
    const doc='<!doctype html><html lang="it"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Quokka — confronto grafico</title><style>'+
  'body{font:15px system-ui;margin:0;background:#eeeae4;color:#213134}header{position:sticky;top:0;z-index:5;background:#fcfaf7;border-bottom:1px solid #e6ddd2;padding:12px 16px}header h1{font-size:21px;margin:0 0 8px}.controls{display:flex;flex-wrap:wrap;gap:12px}label{display:flex;align-items:center;gap:7px;cursor:pointer;font-weight:650}input[role=switch]{appearance:none;width:36px;height:21px;background:#a6aaa7;border-radius:20px;position:relative;margin:0;cursor:pointer}input[role=switch]:before{content:"";position:absolute;width:15px;height:15px;border-radius:50%;background:white;top:3px;left:3px}input[role=switch]:checked{background:#2e686a}input[role=switch]:checked:before{left:18px}input:focus-visible{outline:2px solid #0e3b47;outline-offset:3px}main{max-width:1220px;margin:auto;padding:16px;box-sizing:border-box}section{margin:0 0 25px}h2{font-size:19px;margin:6px 0 10px}.scroll{overflow-x:auto}.pair{display:grid;grid-template-columns:repeat(var(--visible,2),minmax(0,390px));gap:10px;align-items:start;min-width:calc(var(--visible,2)*250px)}figure{margin:0;min-width:0}img{width:100%;height:auto;display:block;border:1px solid #d6cec4;border-radius:8px;box-sizing:border-box}figcaption{padding:7px 0;font-weight:650}.off-reference .col-reference,.off-light .col-light,.off-francesco .col-francesco{display:none}.unavailable{aspect-ratio:390/824;display:grid;place-items:center;text-align:center;background:#f6f1ea;border:1px dashed #cadbd0;border-radius:8px;color:#52645f;padding:12px;box-sizing:border-box}.off-reference #unpaired{display:none}summary{cursor:pointer;font-weight:700;margin:18px 0}#all-off{display:none}.all-off #all-off{display:block}.all-off main section,.all-off #unpaired{display:none}.note{font-size:13px;color:#52645f;margin:6px 0 14px}</style>'+
  '<body class="off-reference" style="--visible:2"><header><h1>Quokka — confronto grafico</h1><div class="controls"><label><input id="toggle-reference" type="checkbox" role="switch">Mockup</label><label><input id="toggle-light" type="checkbox" role="switch" checked>Nuovo Roberto</label><label><input id="toggle-francesco" type="checkbox" role="switch" checked>Francesco</label></div><p style="margin:9px 0 0;font-size:12px">Roberto '+roberto+'/'+atlas.length+' · '+complete+' triple complete · '+partial+' parziali · '+unpaired+' solo mockup · Dark '+dark+'/'+atlas.length+' (atlas ZIP) · Roberto uniche '+uniqueHashes.light+'/'+atlas.length+' · Dark uniche '+uniqueHashes.dark+'/'+atlas.length+'</p>'+(evidenceLabel?'<p style="margin:4px 0 0;font-size:12px">'+escape(evidenceLabel)+'</p>':'')+'</header><main><p class="note">Catture 390 × 824, widget Flutter reali e HTML originale. Dati sintetici; nelle catture Roberto i riquadri cartografici con dicitura QA SCHEMATIC sono tile originali di prova, non dati geografici né immagini sostitutive delle schermate. Marker, percorsi e interazioni sono widget Flutter reali. Le pagine dipendenti da servizi (mappe, documenti, notizie, abbonamenti) possono mostrare stati vuoti o non disponibili. La presenza di tre immagini non equivale alla conformità grafica; alcune route hanno funzionalità e contenuti diversi dal mockup. La barra di sistema non è renderizzata dai widget. Le immagini non sono ritoccate.'+escape(baselineNote)+'</p><p id="all-off">Attiva almeno una colonna.</p>'+sections.join('')+'<details id="unpaired"><summary>Viste del Canvas senza catture Flutter ('+unpaired+')</summary>'+missing.join('')+'</details></main><script>const keys=["reference","light","francesco"];function update(){let n=0;for(const k of keys){const on=document.getElementById("toggle-"+k).checked;document.body.classList.toggle("off-"+k,!on);n+=on?1:0}document.body.style.setProperty("--visible",Math.max(1,n));document.body.classList.toggle("all-off",!n)}for(const k of keys)document.getElementById("toggle-"+k).addEventListener("change",update);update();</script></body></html>';
  await writeFile(join(out,'Quokka_confronto_3_colonne.html'),doc);
  await writeFile(join(out,'coverage.json'),JSON.stringify({complete,partial,unpaired,roberto,francesco,total:atlas.length,unique_hashes:uniqueHashes,duplicate_ids:duplicateIds},null,2));
  await writeFile(join(out,'capture_manifest.json'),JSON.stringify({
    workflow_run_id:process.env.GITHUB_RUN_ID??null,
    workflow_run_number:process.env.GITHUB_RUN_NUMBER??null,
    workflow_sha:workflowSha,
    pr_head_sha:branchHead,
    francesco_baseline_sha:'93bb5222898d814693ab02e8107c30eea2c060db',
    note:'PNG header dimensions and byte identity only; no visual acceptance, successful route test, or pixel content claim. Read QA_REGISTER and the CI capture outcomes.',
    unique_hashes:uniqueHashes,
    duplicate_ids:duplicateIds,
    screens,
  },null,2));
  console.log('Canvas coverage:',complete,partial,unpaired,atlas.length);
  // Only enforce this particular approved PR's frozen atlas contract.
  // Diagnostics have already been written and CI uploads them even on failure.
  if(process.env.GITHUB_HEAD_REF==='issue/140-canvas-fidelity-roberto'&&process.env.GITHUB_BASE_REF==='roberto'){
    const missing=[];
    for(const key of ['reference','light','dark']){
      for(const row of screens)if(!row.captures[key].valid)missing.push(key+':'+row.id);
    }
    const contract=atlas.length===117&&new Set(atlas.map(s=>s.id)).size===117&&roberto===117&&francesco===112&&complete===112&&partial===5&&unpaired===0&&uniqueHashes.reference===117&&uniqueHashes.light===117&&uniqueHashes.dark===117;
    if(!contract||missing.length){
      console.error('Atlas contract incomplete; missing/invalid viewport:',missing.join(', '),'duplicate IDs:',JSON.stringify(duplicateIds));
      process.exitCode=1;
    }else{
      console.log('117 distinct exact hashes for original, Roberto light and dark; Francesco '+francesco+' paired IDs / '+uniqueHashes.francesco+' unique hashes. No fidelity acceptance implied.');
      if(process.env.GITHUB_ACTIONS==='true'||process.argv.includes('--verify-html'))await verifyStandaloneHtml();
    }
  }
}else{
  const require=createRequire(import.meta.url);
  const { chromium }=require(join(process.env.RUNNER_TEMP,'canvas-browser/node_modules/playwright'));
  let executablePath;
  for(const c of ['google-chrome','chromium']){
    try{executablePath=execFileSync('which',[c],{encoding:'utf8'}).trim();break;}catch{}
  }
  const browser=await chromium.launch({executablePath,args:['--no-sandbox','--allow-file-access-from-files']});
  const page=await browser.newPage({viewport:{width:390,height:824},deviceScaleFactor:1});
  await page.goto(pathToFileURL(join(here,'Quokka_Canvas.html')).href,{waitUntil:'load'});
  const atlas=await page.evaluate(()=>db.map(({id,name})=>({id,name})));
  await writeFile(join(out,'atlas.json'),JSON.stringify(atlas,null,2));
  for(const {id} of atlas){
    try{
      await page.evaluate(id=>{document.body.innerHTML=phone(get(id));document.body.style.margin='0';document.body.style.overflow='hidden';},id);
      await page.evaluate(()=>document.fonts.ready);
      if(!await page.evaluate(()=>document.fonts.check('600 23px Fraunces')))throw new Error('Canvas font not loaded');
      await page.locator('.phone').screenshot({path:join(out,'reference-'+filename(id)+'.png')});
    }catch(error){console.error('Reference capture failed:',id,error.message);}
  }
  await browser.close();
}
