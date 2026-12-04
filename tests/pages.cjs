const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const path=require('node:path');
const fs=require('node:fs');
const {pathToFileURL}=require('node:url');

(async()=>{
  const site=path.resolve(__dirname,'../build'),base=process.argv[2]||pathToFileURL(site+'/index.html').href;
  const selection=JSON.parse(fs.readFileSync(path.resolve(__dirname,'../data/final_selection.json'))).cards;
  const red=Object.keys(selection).find(id=>selection[id].color==='red');
  const catalog=JSON.parse(fs.readFileSync(site+'/catalog.json'));
  const browser=await chromium.launch({executablePath:process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH});
  try {
    const page=await browser.newPage({viewport:{width:1250,height:840}}),errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    await page.goto(base);
    await page.waitForSelector('.problem-card');
    const greenIds=Object.keys(selection).filter(id=>selection[id].color==='green').sort();
    const greenCount=greenIds.length;
    const cards=page.locator('#cards > .problem-card');
    assert.deepEqual(await cards.evaluateAll(items=>items.map(card=>card.id).sort()),greenIds);
    assert.equal(await page.getByRole('button',{name:'Show more problems'}).count(),0);
    const found=await cards.evaluateAll(items=>{
      const target=items.findLast(card=>!card.querySelector('.card-toggle .katex'));
      const title=target.querySelector('.card-toggle').innerText.trim();
      window.getSelection().removeAllRanges();
      while(window.find(title,true,false,false)) {
        if(target.contains(window.getSelection().anchorNode)) return true;
      }
      return false;
    });
    assert(found,'Browser Find reaches titles near the end of the initial list');
    assert.equal(await page.locator('#result-count').innerText(),greenCount+' problems');
    assert.equal(await page.locator('#benchmark-title').innerText(),greenCount+' problems in theoretical computer science');
    const areaKeys=catalog.areas.map(area=>area.area);
    assert.deepEqual(await page.locator('#area-filter option:not([value=""])').evaluateAll(options=>options.map(o=>o.value)),areaKeys);
    const progressLink=page.getByRole('link',{name:'Progress',exact:true});
    assert.equal(await progressLink.getAttribute('href'),'progress.html');
    await progressLink.click();
    await page.waitForSelector('#progress-chart path.series');
    const solved=catalog.cards.filter(c=>c.solution_assessment.solved===true);
    const publishedDays=solved.map(c=>c.solution_assessment.public_date);
    const firstDay=catalog.meta.cutoff;
    const reviewed=catalog.cards.map(c=>c.solution_assessment.reviewed_on).sort().at(-1);
    const dates=[...new Set([firstDay,...publishedDays.filter(d=>d>=firstDay),reviewed])].sort();
    const series=dates.map(day=>[day,publishedDays.filter(d=>d<=day).length]);
    assert.deepEqual(await page.locator('#timeline-data').evaluate(el=>JSON.parse(el.textContent)),{total:catalog.cards.length,points:series});
    assert.equal(await page.locator('#progress-chart path').count(),1,'Only the observed step series is plotted');
    assert.deepEqual(await page.locator('.y-tick text').allTextContents(),['0%','25%','50%','75%','100%']);
    const lastYear=Math.max(Number(firstDay.slice(0,4))+3, Number(reviewed.slice(0,4)));
    assert.equal(await page.locator('.x-tick').last().textContent(),'Jan '+lastYear);
    const pathBefore=await page.locator('path.series').getAttribute('d');
    await page.getByLabel('Zoom to data').check();
    assert.notEqual(await page.locator('path.series').getAttribute('d'),pathBefore);
    assert.equal(await page.locator('.endpoint-label').textContent(),solved.length+'/'+catalog.cards.length);
    await page.setViewportSize({width:320,height:700});
    const timelineTab=page.getByRole('tab',{name:'Timeline'});
    const areaTab=page.getByRole('tab',{name:'By research area'});
    const dateTab=page.getByRole('tab',{name:'By publication date'});
    assert.equal(await timelineTab.getAttribute('aria-selected'),'true');
    await dateTab.click();
    const days=[...new Set(publishedDays)].sort().reverse();
    const groups=await page.locator('#publications .publication-day').evaluateAll(sections=>sections.map(section=>({
      day:section.querySelector('time').dateTime,
      rows:[...section.querySelectorAll('li')].map(li=>({
        id:li.querySelector('.publication-title').hash.slice(1),
        source:li.querySelector('.publication-source').getAttribute('href'),
        credit:li.querySelector('p').textContent,
      })),
    })));
    assert.deepEqual(groups.map(group=>group.day),days);
    for(const group of groups){
      assert.deepEqual(group.rows,solved.filter(c=>c.solution_assessment.public_date===group.day).map(c=>({
        id:c.id, source:c.solution_assessment.solution_url, credit:c.solution_assessment.attribution.credit,
      })));
    }
    const mathCard=solved.find(card=>card.title.includes('\\('));
    if(mathCard) assert(await page.locator('#result-'+mathCard.id+' .katex').first().isVisible());
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Publication list fits on mobile');
    const latestCard=groups[0].rows[0].id;
    await page.locator('#result-'+latestCard).click();
    await page.locator('#'+latestCard+' .card-detail').waitFor({state:'visible'});
    await page.goBack();
    await page.getByRole('tabpanel',{name:'By publication date'}).waitFor();
    await dateTab.press('Home');
    assert.equal(await timelineTab.getAttribute('aria-selected'),'true');
    await page.locator('.observation[href="#published-'+days[0]+'"]').press('Enter');
    await page.locator('#published-'+days[0]).waitFor();
    assert.equal(await dateTab.getAttribute('aria-selected'),'true');
    await dateTab.press('ArrowLeft');
    assert.equal(await areaTab.getAttribute('aria-selected'),'true');
    assert.equal(await page.locator('#areas table').count(),0);
    const legend=await page.locator('.status-legend li').evaluateAll(items=>items.map(item=>({
      label:item.textContent, color:getComputedStyle(item.querySelector('span')).backgroundColor,
    })));
    assert.deepEqual(legend.map(item=>item.label),['Public solution likely','Uncertain','Likely open']);
    assert.equal(new Set(legend.map(item=>item.color)).size,3);
    const rows=page.locator('.area-row');
    const bars=await rows.evaluateAll(items=>items.map(item=>{
      const link=item.querySelector('.area-name a');
      const track=item.querySelector('.status-bar');
      return {
        area:link && new URL(link.href).searchParams.get('area'),
        label:item.querySelector('.area-name').textContent,
        width:track.getBoundingClientRect().width,
        segments:[...track.children].map(segment=>({
          width:segment.getBoundingClientRect().width, color:getComputedStyle(segment).backgroundColor,
        })),
        counts:[...item.querySelectorAll('dd')].map(value=>value.textContent),
      };
    }));
    assert.equal(bars[0].label,'All areas');
    assert.deepEqual(bars.slice(1).map(bar=>bar.area),areaKeys);
    for(const bar of bars){
      const group=bar.area?catalog.cards.filter(c=>c.area===bar.area):catalog.cards;
      const counts=[true,null,false].map(status=>group.filter(c=>c.solution_assessment.solved===status).length);
      assert.deepEqual(bar.counts,[String(group.length),...counts.map(n=>n+' ('+Number((100*n/group.length).toFixed(1))+'%)')]);
      const expected=counts.map((n,i)=>({n,color:legend[i].color})).filter(segment=>segment.n>0);
      assert.deepEqual(bar.segments.map(s=>s.color),expected.map(s=>s.color));
      assert(bar.width>0);
      expected.forEach(({n},i)=>assert(Math.abs(bar.segments[i].width-bar.width*n/group.length)<1,bar.label));
    }
    const overall=rows.first();
    assert(await overall.locator('.bar-counts').isHidden());
    await overall.locator('summary').press('Enter');
    assert(await overall.locator('.bar-counts').isVisible());
    await overall.locator('summary').press('Enter');
    assert(await overall.locator('.bar-counts').isHidden());
    await page.goto(new URL('progress.html#publications',base).href);
    await page.getByRole('tabpanel',{name:'By publication date'}).waitFor();
    await page.goto(new URL('progress.html#areas',base).href);
    await page.locator('.status-bar').first().waitFor({state:'visible'});
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Progress fits on mobile');
    await page.setViewportSize({width:1250,height:840});
    await page.getByRole('link',{name:'View the problems with public solutions'}).click();
    await page.waitForSelector('.problem-card');
    assert.equal(await page.locator('#result-count').innerText(),solved.length+' problems');
    await page.goto(base+'?selection=red');
    assert(await page.locator('#area-filter').isHidden());
    assert(await page.locator('#methodology a[href="definitions.html"]').isHidden());
    const about=page.locator('#methodology');
    assert(await page.locator('#acknowledgments').isHidden());
    await about.locator('summary').click();
    assert(await about.locator('#acknowledgments').isVisible());
    assert.deepEqual(await about.locator('#authors a').evaluateAll(links=>links.map(a=>[a.textContent,a.href])),[
      ['Michal Koucký','https://iuuk.mff.cuni.cz/~koucky/'],
      ['Václav Rozhoň','https://vaclavrozhon.github.io/'],
    ]);
    await about.locator('summary').click();
    await page.getByRole('button',{name:'P versus NP',exact:true}).click();
    const p=page.locator('#TCS-0001');
    assert.match(await p.innerText(),/<5% probability that a public solution exists/);
    assert(await p.getByRole('heading',{name:'Model & notation'}).isHidden());
    await p.locator('[data-section="definitions"] summary').click();
    assert(await p.getByRole('heading',{name:'What would settle it?'}).isVisible());
    const glossary=p.locator('[data-section="definitions"] a[href^="definitions.html#"]').first();
    const anchor=(await glossary.getAttribute('href')).split('#')[1];
    await glossary.click();
    await page.waitForURL('**/definitions.html#'+anchor);
    await page.locator('section.definition-entry#'+anchor).waitFor({state:'visible'});
    await page.goto(base+'?selection=green');
    await page.locator('#filters summary').click();
    await page.locator('#solution-filter').selectOption('solved');
    const totalSolved=catalog.cards.filter(c=>c.solution_assessment.solved===true).length;
    assert.equal(await page.locator('#result-count').innerText(),totalSolved+' problems');
    assert.equal(await cards.count(),totalSolved);
    await page.locator('.card-toggle').first().click();
    const solution=page.getByRole('link',{name:'Public solution',exact:true}).first();
    assert.match(await solution.getAttribute('href'),/^https?:/);
    const id=await solution.locator('xpath=ancestor::article').getAttribute('id');
    const record=catalog.cards.find(c=>c.id===id).solution_assessment;
    assert.equal(await solution.getAttribute('href'),record.solution_url);
    assert((await page.locator('#'+id).innerText()).includes(record.public_date));
    for(const [oldId, currentId] of [['TCS-1649','TCS-7192'], ['TCS-6721','TCS-6640'], ['TCS-6946','TCS-6937'], ['TCS-7235','TCS-7220']]){
      await page.goto(base+'#'+oldId);
      await page.locator('#'+currentId+' .card-detail').waitFor({state:'visible'});
      assert.equal(new URL(page.url()).hash,'#'+currentId);
    }
    for (const [id, source] of Object.entries(catalog.meta.former_card_sources)) {
      await page.goto(base+'#'+id);
      const history = page.locator('#result-count');
      assert((await history.innerText()).includes(source.title));
      assert.equal(await history.getByRole('link', {name:'Read the previous statement'}).getAttribute('href'), source.url);
      assert.equal(new URL(page.url()).hash, '#'+id);
    }
    const linked = catalog.cards.filter(card => card.lean);
    assert(linked.length > 0);
    for (const card of [linked[0], ...linked.filter(c => c.lean.alternatives || c.lean.results)]) {
      await page.goto(base+'#'+card.id);
      const detail = page.locator('#'+card.id+' [data-section="lean"]');
      await detail.locator('summary').click();
      assert.equal(await detail.getByRole('link', {name:card.lean.declaration, exact:true}).getAttribute('href'), card.lean.url);
      for (const variant of card.lean.alternatives || []) {
        assert.equal(await detail.getByRole('link', {name:variant.declaration, exact:true}).getAttribute('href'), variant.url);
      }
      for (const result of card.lean.results || []) {
        assert.equal(await detail.getByRole('link', {name:result.label, exact:true}).getAttribute('href'), result.url);
      }
    }
    await page.goto(base+'?selection=top50');
    assert.equal(await page.locator('#result-count').innerText(),'50 problems');
    assert.equal(await cards.count(),50);
    await page.locator('#filters summary').click();
    await page.locator('#selection-filter').selectOption('');
    for(const area of catalog.areas){
      await page.locator('#area-filter').selectOption(area.area);
      assert.equal(await page.locator('#result-count').innerText(),area.count+' problems');
      assert.equal(await cards.count(),area.count,area.label);
    }
    await page.locator('#clear').click();
    assert.equal(await cards.count(),greenCount);
    const tailId=await cards.last().getAttribute('id');
    await page.locator('#search').fill(tailId);
    assert.deepEqual(await cards.evaluateAll(items=>items.map(card=>card.id)),[tailId]);
    await page.locator('#search').fill(red);
    assert(await page.locator('#empty').isVisible());
    await page.goto(base+'?selection=yellow#'+red);
    assert.match(await page.locator('#result-count').innerText(),/outside the benchmark/);
    assert.equal(await page.locator('#'+red).count(),0);
    const last=catalog.cards.at(-1).id;
    await page.goto(base+'?q=impossible_query#'+last);
    assert.equal(await page.locator('#'+last+' button').getAttribute('aria-expanded'),'true');
    assert.equal(await page.locator('#search').inputValue(),'');
    await page.setViewportSize({width:390,height:844});
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
    assert.deepEqual(errors,[]);
    console.log('Reader: benchmark entry points, glossary, publication dates and sources, timeline links, area order and totals, tabs, filters, full-list search, deep links and mobile.');
  } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
