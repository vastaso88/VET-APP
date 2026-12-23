import { readFile,writeFile,mkdir } from 'node:fs/promises';
import { dirname,resolve,join } from 'node:path';
import { fileURLToPath,pathToFileURL } from 'node:url';
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
const here=dirname(fileURLToPath(import.meta.url));
const out=resolve(here,'../../build/canvas-qa');
await mkdir(out,{recursive:true});
const screens=[['home','Home'],['activity','Attività'],['pets','Animali'],['profile','Profilo'],['settings','Impostazioni'],['login','Accesso']];
const name=id=>id==='activity'?'activities':id;
if(process.argv.includes('--compare')){
  const img=async file=>'<img alt="'+file+'" src="data:image/png;base64,'+(await readFile(join(out,file))).toString('base64')+'">';
  const three=process.argv.includes('--francesco');
  let doc='<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Quokka — confronto Canvas / Flutter</title><style>body{font:16px system-ui;margin:16px;background:#eeeae4;color:#213134}h1{font-size:26px}section{margin:24px 0}main{max-width:1220px;margin:auto}.pair{display:grid;grid-template-columns:repeat('+ (three?3:2) +',minmax(0,390px));gap:8px;align-items:start}figure{margin:0}img{width:100%;height:auto;display:block;border:1px solid #bbb}figcaption{padding:8px 0;font-weight:600}</style><main><h1>Quokka — confronto grafico</h1><p>Canvas originale (artefatto HTML), Flutter Roberto'+(three?' e Flutter Francesco ('+'93bb522'+')':'')+'. 390 × 824. Dati sintetici; il sistema operativo non è renderizzato da Flutter. Le immagini non sono ritoccate. Il tema scuro è una variante Flutter, non un riferimento originale.</p>';
  for(const [id,label] of screens){
    const n=name(id);
    doc+='<section><h2>'+label+'</h2><div class="pair"><figure><figcaption>Canvas originale</figcaption>'+await img('reference-'+n+'.png')+'</figure><figure><figcaption>Flutter Roberto modificato</figcaption>'+await img('light-'+n+'.png')+'</figure>';
    if(three)doc+='<figure><figcaption>Flutter Francesco attuale</figcaption>'+await img('francesco-'+n+'.png')+'</figure>';
    doc+='</div></section>';
  }
  await writeFile(join(out,three?'Quokka_confronto_3_colonne.html':'Quokka_Roberto_confronto.html'),doc+'</main>');
}else{
  const require=createRequire(import.meta.url);
  const { chromium }=require(join(process.env.RUNNER_TEMP,'canvas-browser/node_modules/playwright'));
  let executablePath;
  for(const c of ['google-chrome','chromium']){
    try{executablePath=execFileSync('which',[c],{encoding:'utf8'}).trim();break;}catch{}
  }
  const browser=await chromium.launch({executablePath,args:['--no-sandbox','--allow-file-access-from-files']});
  const page=await browser.newPage({viewport:{width:390,height:824},deviceScaleFactor:1});
  for(const [id] of screens){
    await page.goto(pathToFileURL(join(here,'Quokka_Canvas.html')).href,{waitUntil:'load'});
    await page.evaluate(id=>{document.body.innerHTML=phone(get(id));document.body.style.margin='0';document.body.style.overflow='hidden';},id);
    await page.evaluate(()=>document.fonts.ready);
    if(!await page.evaluate(()=>document.fonts.check('600 23px Fraunces')))throw new Error('Canvas font not loaded');
    await page.locator('.phone').screenshot({path:join(out,'reference-'+name(id)+'.png')});
  }
  await browser.close();
}
