const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');

(async()=>{
  const browser=await chromium.launch({executablePath:process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH});
  try {
    const page=await browser.newPage(),errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    await page.goto(pathToFileURL(path.resolve(__dirname,'../build/index.html')).href);
    const actual=await page.evaluate(()=>{
      const api=ATLAS_DEBUG,original=api.data;
      const source=original.cards.find(c=>c.related_problem_ids.length>1),id=source.related_problem_ids[0];
      const target=original.cards.find(c=>c.id===id);
      api.go(source.id,false);
      const chain=()=>document.getElementById(source.id).querySelector('[data-section="related"]');
      chain().open=true;
      const incoming=()=>chain().querySelector('a[href="#'+id+'"]');
      const renamed={...original,cards:original.cards.map(c=>c===target?{...target,title:'<b>Literal title</b>'}:c)};
      api.applyCatalogue(renamed);
      const preserved=chain().open && incoming().textContent==='#'+target.number+' · <b>Literal title</b>' && !incoming().querySelector('b');
      api.applyCatalogue({...original,cards:original.cards.filter(c=>c.id!==id)});
      const removed=!incoming() && !api.go(id,false) && !api.state.matches.some(c=>c.id===id);
      const mixed=api.applyCatalogue({...original,cards:[...original.cards,{...target,id:'TCS-99999',selection:{...target.selection,color:'red'}}]});
      api.applyCatalogue(original);
      return {preserved,removed,rejected:!mixed,restored:Boolean(incoming())};
    });
    assert.deepEqual(actual,{preserved:true,removed:true,rejected:true,restored:true});
    assert.deepEqual(errors,[]);
    console.log('Reader updates: related links, escaped titles, open details, restored membership and rejection of mixed editions.');
  } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
