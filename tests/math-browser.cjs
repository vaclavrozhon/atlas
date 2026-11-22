const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH,args:['--no-sandbox']});
 try{
  const page=await browser.newPage({viewport:{width:1440,height:1000}}),errors=[];
  page.on('pageerror',error=>errors.push(error.message));
  await page.route('https://api.github.com/**',r=>r.fulfill({json:[]}));
  await page.route('https://atlas-public-notes.vaclavrozhon.chatgpt.site/**',r=>r.fulfill({json:{notes:[],next:null,votes:[],mine:[]}}));
  await page.goto(pathToFileURL(path.resolve(__dirname,'../build/index.html')).href);
  await page.waitForFunction(()=>window.ATLAS_DEBUG&&window.ATLAS_MATH);
  const audit=await page.evaluate(async()=>{
   const rows=ATLAS_DEBUG.data.cards,failures=[],result={cards:rows.length,compact:0,full:0,expressions:0};
   const host=document.createElement('div');host.id='math-audit';document.body.append(host);
   for(const view of ['compact','full']){
    for(let i=0;i<rows.length;i++){
     host.innerHTML=view==='full'?ATLAS_DEBUG.detail(rows[i]):ATLAS_DEBUG.renderCard(rows[i]);ATLAS_DEBUG.math(host);result[view]++;
     result.expressions+=host.querySelectorAll('.katex').length;
     const broken=[...host.querySelectorAll('.katex-error')].map(el=>({text:el.textContent,error:el.title}));
     if(broken.length)failures.push({id:rows[i].id,view,broken});
     const walker=document.createTreeWalker(host,NodeFilter.SHOW_TEXT);let node;
     while(node=walker.nextNode()){
      if(node.parentElement.closest('.katex,.public-notes,.problem-votes'))continue;
      if(/\\[()[\]]|(?<!\\)\$/.test(node.textContent))failures.push({id:rows[i].id,view,unrendered:node.textContent.slice(0,180)});
     }
     if(i%25===0)await new Promise(resolve=>setTimeout(resolve,0));
    }
   }
   host.remove();return {...result,failures};
  });
  assert.deepEqual(audit.failures,[],'Every active card renders in both layouts');
  await page.setViewportSize({width:390,height:844});
  for(const id of ['TCS-0001','TCS-0305','TCS-6523','TCS-6575']){
    if(!await page.evaluate(id=>ATLAS_DEBUG.go(id),id))continue;
    const definitions=page.locator('#'+id+' [data-section="definitions"] summary');
    if(await definitions.count())await definitions.click();
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Mathematics should fit a narrow page');
  }
  assert.deepEqual(errors,[]);console.log(JSON.stringify({...audit,errors}));
 }finally{await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
