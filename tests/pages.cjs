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
    const verified=solved.filter(c=>c.solution_assessment.lean_proof);
    const proofDays=verified.map(c=>c.solution_assessment.lean_proof.date);
    const firstDay=catalog.meta.cutoff;
    const reviewed=catalog.cards.map(c=>c.solution_assessment.reviewed_on).sort().at(-1);
    const dates=[...new Set([firstDay,...publishedDays,reviewed])].filter(d=>d>=firstDay).sort();
    const series=dates.map(day=>[day,publishedDays.filter(d=>d<=day).length]);
    const {raw_fit, ...timeline}=await page.locator('#timeline-data').evaluate(el=>JSON.parse(el.textContent));
    assert.deepEqual(timeline,{total:catalog.cards.length,points:series});
    assert(Number.isFinite(raw_fit.midpoint) && raw_fit.rate>0 && Number.isFinite(raw_fit.rate));
    const shades={'status-lean':'rgb(33, 99, 68)','status-likely':'rgb(152, 204, 148)'};
    const bands=page.locator('#progress-chart path.series');
    assert.equal(await bands.count(),1);
    assert.equal(await bands.evaluate(el=>getComputedStyle(el).fill),shades['status-likely']);
    const timelineLegend=page.locator('#timeline .status-legend li');
    assert.equal(await timelineLegend.count(),1);
    assert.equal(await timelineLegend.locator('a').textContent(),'Public solution likely');
    assert.equal(await timelineLegend.locator('a').getAttribute('href'),'index.html?status=solved');
    assert.equal(await timelineLegend.locator('span').evaluate(el=>getComputedStyle(el).backgroundColor),shades['status-likely']);
    assert.equal(await page.locator('#timeline .status-lean').count(),0);
    assert.doesNotMatch(await page.locator('#timeline').textContent(),/\bLean\b/i);
    const publicationDates=dates.filter(day=>publishedDays.includes(day));
    assert.deepEqual(await page.locator('#progress-chart .observation').evaluateAll(items=>
      items.map(el=>el.getAttribute('href'))),publicationDates.map(day=>'#published-'+day));
    const endpoints=page.locator('#progress-chart circle.endpoint');
    assert.equal(await endpoints.count(),1);
    assert.equal(await endpoints.evaluate(el=>getComputedStyle(el).fill),shades['status-likely']);
    const bandRange=await bands.evaluate(el=>{
      const ticks=el.ownerSVGElement.querySelectorAll('g.y-tick');
      const y0=ticks[0].transform.baseVal.consolidate().matrix.f;
      const y100=ticks[ticks.length-1].transform.baseVal.consolidate().matrix.f;
      const box=el.getBBox();
      return {base:box.y+box.height-y0,share:(box.y-y0)/(y100-y0)};
    });
    assert(Math.abs(bandRange.base)<0.01 && Math.abs(bandRange.share-solved.length/catalog.cards.length)<0.0001,
      'The light-green band covers every public solution from the baseline');
    assert.deepEqual(await page.locator('.y-tick text').allTextContents(),['0%','25%','50%','75%','100%']);
    const lastYear=Math.max(Number(firstDay.slice(0,4))+3, Number(reviewed.slice(0,4)));
    assert.equal(await page.locator('.x-tick').last().textContent(),'Jan '+lastYear);
    const shapesBefore=await bands.evaluateAll(items=>items.map(el=>el.getAttribute('d')));
    const observations=page.locator('#progress-chart a.observation circle');
    const observedLevels=await observations.evaluateAll(items=>items.map(el=>el.getAttribute('cy')));
    const fitToggle=page.locator('#raw-fit');
    const fitLines=page.locator('#progress-chart .raw-fit-line');
    assert(await fitToggle.isVisible());
    assert.equal(await fitToggle.isChecked(),false);
    assert.equal(await fitLines.count(),0);
    await fitToggle.check();
    assert.equal(await fitLines.count(),2);
    const join=await page.locator('.raw-fit-line.projection').evaluate(projection=>{
      const chart=projection.ownerSVGElement;
      const history=chart.querySelector('.raw-fit-line:not(.projection)');
      const a=history.getPointAtLength(history.getTotalLength()),b=projection.getPointAtLength(0);
      const ticks=chart.querySelectorAll('g.y-tick');
      const y0=ticks[0].transform.baseVal.consolidate().matrix.f;
      const y100=ticks[ticks.length-1].transform.baseVal.consolidate().matrix.f;
      const x0=Number(ticks[0].querySelector('line').getAttribute('x1'));
      const sample=projection.getPointAtLength(projection.getTotalLength()/3);
      return {gap:Math.hypot(a.x-b.x,a.y-b.y),share:(b.y-y0)/(y100-y0),
        xOffset:b.x-Number(chart.querySelector('circle.endpoint').getAttribute('cx')),
        sampleTimeRatio:(sample.x-x0)/(b.x-x0),sampleShare:(sample.y-y0)/(y100-y0)};
    });
    const elapsed=(Date.parse(reviewed)-Date.parse(firstDay))/86400000;
    const fittedShare=days=>1/(1+Math.exp(-raw_fit.rate*(days-raw_fit.midpoint)));
    assert(join.gap<0.1 && Math.abs(join.xOffset)<0.1,'History and projection meet at the review date');
    assert(Math.abs(join.share-fittedShare(elapsed))<0.0001,'Raw sigmoid uses the fitted share at the review date');
    assert(Math.abs(join.sampleShare-fittedShare(elapsed*join.sampleTimeRatio))<0.001,
      'The extrapolated curve follows the same sigmoid beyond the review date');
    // A projection can extend the time axis while keeping each observed share fixed.
    assert.deepEqual(await observations.evaluateAll(items=>items.map(el=>el.getAttribute('cy'))),observedLevels);
    await fitToggle.uncheck();
    assert.deepEqual(await bands.evaluateAll(items=>items.map(el=>el.getAttribute('d'))),shapesBefore);
    await fitToggle.check();
    await page.getByLabel('Zoom to data').check();
    assert.equal(await fitLines.count(),1);
    assert.equal(await page.locator('.raw-fit-line.projection').count(),0);
    assert.notDeepEqual(await bands.evaluateAll(items=>items.map(el=>el.getAttribute('d'))),shapesBefore);
    await fitToggle.uncheck();
    assert.equal(await fitLines.count(),0);
    assert.equal(await page.locator('.endpoint-label').textContent(),solved.length+'/'+catalog.cards.length);
    await page.setViewportSize({width:320,height:700});
    const seriesSelector=page.locator('#timeline-series');
    const retrospective=await page.locator('#historical-timeline-data').evaluate(el=>JSON.parse(el.textContent));
    assert.equal(await seriesSelector.inputValue(),'benchmark');
    assert.deepEqual(retrospective.linear_fits.map(fit=>[fit.start,fit.end]),[
      ['2023-01-01','2026-01-01'],['2026-09-01',reviewed],
    ]);
    const historicalLines=page.locator('#progress-chart line.historical-linear-fit');
    assert.equal(await historicalLines.count(),0);
    await fitToggle.check();
    const zoomToggle=page.locator('#zoom');
    assert(await zoomToggle.isChecked());
    const officialTicks=await page.locator('#progress-chart .x-tick').allTextContents();
    await seriesSelector.selectOption('historical');
    assert.equal(await page.locator('.endpoint-label').textContent(),(solved.length+retrospective.additional.length)+'/'+retrospective.total);
    assert.equal(await fitToggle.isVisible(),false);
    assert.equal(await zoomToggle.isVisible(),false);
    assert.equal(await fitLines.count(),0);
    assert.equal(await page.locator('#timeline figcaption:visible, #timeline details:visible').count(),0);
    const firstYear=Number(retrospective.points[0][0].slice(0,4));
    const observedYear=Number(retrospective.points.at(-1)[0].slice(0,4));
    const labels=await page.locator('#progress-chart .x-tick').allTextContents();
    assert.deepEqual(labels,Array.from({length:observedYear-firstYear+1},(_,i)=>'1.1.'+(firstYear+i)));
    const trends=await historicalLines.evaluateAll(lines=>lines.map(line=>{
      const chart=line.ownerSVGElement;
      const xStart=Number(chart.querySelector('.x-tick').getAttribute('x'));
      const xEnd=Number(chart.querySelector('circle.endpoint').getAttribute('cx'));
      const ticks=Array.from(chart.querySelectorAll('g.y-tick'),tick=>({
        y:tick.transform.baseVal.consolidate().matrix.f,share:parseFloat(tick.querySelector('text').textContent)/100,
      }));
      const [origin,step]=ticks;
      const fraction=x=>(x-xStart)/(xEnd-xStart);
      const share=y=>origin.share+(y-origin.y)*(step.share-origin.share)/(step.y-origin.y);
      const style=getComputedStyle(line);
      return {
        startX:fraction(line.x1.baseVal.value),endX:fraction(line.x2.baseVal.value),
        startShare:share(line.y1.baseVal.value),endShare:share(line.y2.baseVal.value),
        stroke:style.stroke,dash:style.strokeDasharray,width:parseFloat(style.strokeWidth),
        visible:style.visibility==='visible' && style.display!=='none',
      };
    }));
    assert.equal(trends.length,2);
    const allDays=Date.parse(reviewed)-Date.parse(retrospective.points[0][0]);
    for (const [index,fit] of retrospective.linear_fits.entries()) {
      const line=trends[index];
      const start=Date.parse(fit.start),end=Date.parse(fit.end);
      const fraction=date=>(date-Date.parse(retrospective.points[0][0]))/allDays;
      const expectedEnd=fit.intercept+fit.slope*(end-start)/86400000;
      assert(Number.isFinite(fit.intercept) && fit.slope>0);
      assert(Math.abs(line.startX-fraction(start))<0.0001 && Math.abs(line.endX-fraction(end))<0.0001);
      assert(Math.abs(line.startShare-fit.intercept/retrospective.total)<0.0001);
      assert(Math.abs(line.endShare-expectedEnd/retrospective.total)<0.0001);
      assert(line.visible && line.width>0 && line.stroke!=='none' && parseFloat(line.dash)>0);
    }
    assert.equal(trends[0].stroke,trends[1].stroke);
    assert.equal(trends[0].dash,trends[1].dash);
    await seriesSelector.selectOption('benchmark');
    assert.equal(await historicalLines.count(),0);
    assert.equal(await page.locator('.endpoint-label').textContent(),solved.length+'/'+catalog.cards.length);
    assert(await fitToggle.isVisible() && await fitToggle.isChecked());
    assert(await zoomToggle.isVisible() && await zoomToggle.isChecked());
    assert.equal(await fitLines.count(),1);
    assert(await page.locator('#timeline figcaption').isVisible());
    assert.deepEqual(await page.locator('#progress-chart .x-tick').allTextContents(),officialTicks);
    assert.equal(await timelineLegend.locator('a').getAttribute('href'),'index.html?status=solved');
    await fitToggle.uncheck();
    const timelineTab=page.getByRole('tab',{name:'Timeline'});
    const areaTab=page.getByRole('tab',{name:'By research area'});
    const dateTab=page.getByRole('tab',{name:'By publication date'});
    const historicalTab=page.getByRole('tab',{name:'Historical problems'});
    assert.equal(await timelineTab.getAttribute('aria-selected'),'true');
    await historicalTab.click();
    const historicalPanel=page.getByRole('tabpanel',{name:'Historical problems'});
    await historicalPanel.waitFor({state:'visible'});
    assert.equal(new URL(page.url()).hash,'#historical');
    const historyTitles=await historicalPanel.innerText();
    for(const problem of retrospective.additional) {
      assert(historyTitles.includes(problem.title),problem.id+' appears in the historical list');
    }
    await dateTab.click();
    const days=[...new Set([...publishedDays,...proofDays])].sort().reverse();
    const groups=await page.locator('#publications .publication-day').evaluateAll(sections=>sections.map(section=>({
      day:section.querySelector('time').dateTime,
      rows:[...section.querySelectorAll('.public-solutions li')].map(li=>({
        id:li.querySelector('.publication-title').hash.slice(1),
        source:li.querySelector('.publication-source').getAttribute('href'),
        credit:li.querySelector('p')?.textContent,
      })),
      proofSources:[...section.querySelectorAll('.lean-source')].map(link=>link.getAttribute('href')).sort(),
    })));
    assert.deepEqual(groups.map(group=>group.day),days);
    for(const group of groups){
      assert.deepEqual(group.rows,solved.filter(c=>c.solution_assessment.public_date===group.day).map(c=>({
        id:c.id, source:c.solution_assessment.solution_url, credit:c.solution_assessment.attribution?.credit,
      })));
      assert.deepEqual(group.proofSources,verified.filter(c=>c.solution_assessment.lean_proof.date===group.day)
        .map(c=>c.solution_assessment.lean_proof.url).sort());
    }
    const mathCard=solved.find(card=>card.title.includes('\\('));
    if(mathCard) assert(await page.locator('#result-'+mathCard.id+' .katex').first().isVisible());
    assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Publication list fits on mobile');
    const latestCard=groups.find(group=>group.rows.length).rows[0].id;
    await page.locator('#result-'+latestCard).click();
    await page.locator('#'+latestCard+' .card-detail').waitFor({state:'visible'});
    await page.goBack();
    await page.getByRole('tabpanel',{name:'By publication date'}).waitFor();
    await dateTab.press('Home');
    assert.equal(await timelineTab.getAttribute('aria-selected'),'true');
    const latestPublication=publicationDates.at(-1);
    await page.locator('.observation[href="#published-'+latestPublication+'"]').press('Enter');
    await page.locator('#published-'+latestPublication).waitFor();
    assert.equal(await dateTab.getAttribute('aria-selected'),'true');
    await dateTab.press('ArrowLeft');
    assert.equal(await areaTab.getAttribute('aria-selected'),'true');
    assert.equal(await page.locator('#areas table').count(),0);
    const legend=await page.locator('#areas .status-legend li').evaluateAll(items=>items.map(item=>({
      label:item.textContent, color:getComputedStyle(item.querySelector('span')).backgroundColor,
    })));
    assert.deepEqual(legend.map(item=>item.label),['Lean-verified','Public solution likely','Uncertain','Likely open']);
    assert.deepEqual(legend.slice(0,2).map(item=>item.color), Object.values(shades));
    assert.equal(new Set(legend.map(item=>item.color)).size,4);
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
      const leanCount=group.filter(c=>c.solution_assessment.lean_proof).length;
      const solvedCount=group.filter(c=>c.solution_assessment.solved===true).length;
      const counts=[leanCount,solvedCount-leanCount,
        group.filter(c=>c.solution_assessment.solved===null).length,
        group.filter(c=>c.solution_assessment.solved===false).length];
      assert.equal(counts.reduce((sum,n)=>sum+n,0),group.length);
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
    await page.goto(base+'#TCS-0427');
    await page.locator('#TCS-0427 .card-detail').waitFor({state:'visible'});
    assert.match(await page.locator('#TCS-0427 .card-toggle').innerText(),/homeomorphism/i);
    const oldId='TCS-6527';
    await page.goto(base+'#'+oldId);
    await page.waitForURL('**/progress.html#'+oldId);
    await historicalPanel.waitFor({state:'visible'});
    assert.equal(await historicalTab.getAttribute('aria-selected'),'true');
    const oldCard=historicalPanel.locator('#'+oldId);
    const oldRecord=retrospective.additional.find(problem=>problem.id===oldId);
    assert(oldRecord);
    assert((await oldCard.textContent()).includes(oldRecord.title));
    assert((await oldCard.textContent()).includes('Is there an absolute constant'));
    assert.equal(await oldCard.getByRole('link',{name:'Public solution',exact:true}).getAttribute('href'),oldRecord.source);
    const archive=JSON.parse(fs.readFileSync(path.resolve(__dirname,'../data/historical_solutions.json')));
    const target=archive.problems.find(item=>item.id===oldId).lean_snapshot;
    const leanUrl='https://github.com/vaclavrozhon/atlas/blob/'+target.revision+'/'+target.module+'#L'+target.line;
    assert.equal(await oldCard.getByRole('link',{name:'Lean statement',exact:true}).getAttribute('href'),leanUrl);
    for (const [id, source] of Object.entries(catalog.meta.former_card_sources)) {
      await page.goto(base+'#'+id);
      const history = page.locator('#result-count');
      const notice = await history.innerText();
      assert(notice.includes(source.title));
      assert(notice.includes(source.disposition === 'archived' ? 'archived' : 'reserve'));
      assert.equal(await history.getByRole('link', {name:'Read the previous statement'}).getAttribute('href'), source.url);
      assert.equal(new URL(page.url()).hash, '#'+id);
      if (source.disposition === 'archived') {
        assert(notice.includes(source.reason));
        await history.getByRole('link', {name: new RegExp(source.replacement)}).click();
        await page.waitForSelector('#'+source.replacement+' .card-toggle[aria-expanded="true"]');
        assert.equal(new URL(page.url()).hash, '#'+source.replacement);
        assert(!(await history.innerText()).includes(source.reason));
      }
    }
    const linked = catalog.cards.filter(card => card.lean);
    assert.equal(linked.length, 500);
    assert.equal(await page.locator('#methodology a', {hasText:'Browse TCS500 on Prove2Me'}).getAttribute('href'),
      'https://prove2.me/formalpedia?q=tcs500cards');
    assert(linked.every(card => card.lean.semantic_review?.check));
    const manifold = linked.find(card => card.id === 'TCS-0427');
    assert.equal(manifold.lean.declaration, 'Atlas500.B.tcs0427');
    assert(!linked.some(card => card.id === oldId));
    for (const card of [manifold, ...linked.filter(c => c.lean.alternatives || c.lean.results)]) {
      await page.goto(base+'#'+card.id);
      const detail = page.locator('#'+card.id+' [data-section="lean"]');
      assert.equal(await page.locator('#'+card.id).getByRole('link', {name:'Open on Prove2Me'}).getAttribute('href'),
        card.lean.prove2me_url);
      await detail.locator('summary').click();
      assert.equal(await detail.getByRole('link', {name:card.lean.declaration, exact:true}).getAttribute('href'), card.lean.url);
      assert((await detail.textContent()).includes(card.lean.semantic_review.check));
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
    for (const [key, expected] of [['lean',verified], ['likely',solved.filter(c=>!c.solution_assessment.lean_proof)]]) {
      await page.goto(base+'?status='+key);
      assert.deepEqual(await page.locator('.problem-card').evaluateAll(items=>items.map(el=>el.id).sort()),
        expected.map(c=>c.id).sort());
      if (expected.length) {
        const example=expected[0];
        await page.locator('#'+example.id+' .card-toggle').click();
        const card=page.locator('#'+example.id);
        assert.equal(await card.locator('.status').innerText(),key==='lean'?'Lean-verified':'Public solution likely');
        const proof=card.getByRole('link',{name:'Lean-verified proof',exact:true});
        if (key==='lean') assert.equal(await proof.getAttribute('href'),example.solution_assessment.lean_proof.url);
        else assert.equal(await proof.count(),0);
      }
    }
    assert.deepEqual(errors,[]);
    console.log('Reader: benchmark entry points, glossary, publication dates and sources, timeline links, raw sigmoid and projection toggle, area order and totals, tabs, filters, full-list search, deep links and mobile.');
  } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
