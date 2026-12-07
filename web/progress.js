/* Each problem enters the timeline on its first public solution date. */
(() => {
  'use strict';
  const tabList = document.querySelector('.progress-tabs');
  const tabs = [...tabList.querySelectorAll('a')];
  tabList.setAttribute('role', 'tablist');
  for (const tab of tabs) {
    tab.setAttribute('role', 'tab');
    document.querySelector(tab.hash).setAttribute('role', 'tabpanel');
  }

  function showView(id) {
    for (const tab of tabs) {
      const panel = document.querySelector(tab.hash);
      const selected = panel.id === id;
      panel.hidden = !selected;
      tab.tabIndex = selected ? 0 : -1;
      tab.setAttribute('aria-selected', String(selected));
    }
  }

  function followFragment() {
    const target = document.getElementById(location.hash.slice(1));
    const panel = target?.closest('.progress-view');
    showView(panel ? panel.id : 'timeline');
    if (panel) {
      target.scrollIntoView();
      if (target.classList.contains('publication-day')) target.focus({preventScroll: true});
    }
  }

  for (const tab of tabs) {
    tab.addEventListener('click', event => {
      if (event.button || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      if (location.hash !== tab.hash) history.pushState(null, '', tab.hash);
      showView(tab.getAttribute('aria-controls'));
    });
  }
  tabList.addEventListener('keydown', event => {
    const index = tabs.indexOf(event.target);
    const next = {
      ArrowLeft: (index + tabs.length - 1) % tabs.length,
      ArrowRight: (index + 1) % tabs.length,
      Home: 0,
      End: tabs.length - 1,
    }[event.key];
    if (index < 0 || next === undefined) return;
    event.preventDefault();
    tabs[next].focus();
    tabs[next].click();
  });
  window.addEventListener('hashchange', followFragment);
  window.ATLAS_MATH?.render(document.getElementById('publications'));
  window.ATLAS_MATH?.render(document.getElementById('historical'));
  followFragment();

  const benchmark = JSON.parse(document.getElementById('timeline-data').textContent);
  const historical = JSON.parse(document.getElementById('historical-timeline-data').textContent);
  const parseDay = d3.utcParse('%Y-%m-%d');
  const formatDay = d3.utcFormat('%b %-d, %Y');
  const percent = d3.format('.1~%');
  const seriesSelect = document.getElementById('timeline-series');
  const historicalPageByDay = new Map(historical?.additional.map(item => [item.public_date, '#' + item.id]));
  if (historical) {
    seriesSelect.options[1].textContent = 'TCS500 + ' + historical.additional.length + ' historical problems';
    document.getElementById('series-control').hidden = false;
  }

  function prepare(data, includeHistorical) {
    const points = data.points.map(([day, count]) => {
      const publication = document.getElementById('published-' + day);
      const href = publication?.querySelector('.public-solutions') ? '#' + publication.id :
        includeHistorical ? historicalPageByDay.get(day) : null;
      return {day: parseDay(day), count, share: data.total ? count / data.total : 0, href};
    });
    const trends = (data.linear_fits || []).map(({start, end, slope, intercept}) => {
      const from = parseDay(start), through = parseDay(end);
      const days = (through - from) / 86400000;
      return {from, through, firstShare: intercept / data.total, lastShare: (intercept + days * slope) / data.total};
    });
    return {points, total: data.total, fit: data.raw_fit, trends};
  }
  const benchmarkSeries = prepare(benchmark, false);
  const historicalSeries = historical && prepare(historical, true);
  let current = benchmarkSeries;
  const chart = document.getElementById('progress-chart');
  const zoom = document.getElementById('zoom');
  const fitToggle = document.getElementById('raw-fit');
  const fitCaption = document.getElementById('fit-caption');
  const dayMs = 86400000;
  const svg = d3.select(chart);
  const plot = svg.append('g');

  function selectSeries() {
    const expanded = seriesSelect.value === 'historical' && historicalSeries !== null;
    current = expanded ? historicalSeries : benchmarkSeries;
    const {points, total, fit} = current;
    const first = points[0], last = points[points.length - 1];
    const name = expanded ? 'retrospective series' : 'benchmark';
    document.getElementById('chart-title').textContent = expanded ?
      'Share with a public solution · retrospective series' : 'Share with a public solution';
    document.getElementById('chart-description').textContent = 'Cumulative share of the ' + total + ' ' + name +
      ' problems with a public solution. As of ' + formatDay(last.day) + ', ' + last.count + ' of ' + total +
      ' (' + percent(last.share) + ') had one.';
    const legend = document.getElementById('series-legend');
    chart.closest('figure').querySelector('figcaption').hidden = expanded;
    document.getElementById('zoom-control').hidden = expanded;
    if (expanded) {
      legend.textContent = 'Public solutions in the retrospective series';
      legend.removeAttribute('href');
    } else {
      legend.textContent = 'Public solution likely';
      legend.href = 'index.html?status=solved';
    }
    document.getElementById('raw-fit-control').hidden = expanded || !fit;
    if (!expanded && fit) {
      const targetDay = d3.utcDay.offset(first.day, Math.round(fit.midpoint + Math.log(19) / fit.rate));
      fitCaption.textContent = 'The raw sigmoid fits daily totals for the ' + name + '. ' +
        (Number.isFinite(+targetDay) ? 'It reaches 95% on ' + formatDay(targetDay) + '. ' : '') +
        'Dashes show the projection beyond the last observation.';
    }
    fitCaption.hidden = expanded || !fit || !fitToggle.checked;
    draw();
  }

  function draw() {
    const {width, height} = chart.getBoundingClientRect();
    if (!width || !height) return;
    const {points, total, fit, trends} = current;
    const first = points[0], last = points[points.length - 1];
    const expanded = current === historicalSeries;
    const observedDomain = expanded || zoom.checked;
    const fullEnd = new Date(Math.max(d3.utcYear.offset(first.day, 3), last.day));
    const fittedShare = day => 1 / (1 + Math.exp(-fit.rate * ((day - first.day) / dayMs - fit.midpoint)));
    svg.attr('viewBox', [0, 0, width, height]);
    plot.selectAll('*').remove();
    const left = 44, right = width - 12, top = 16, bottom = height - 34;
    const showFit = !expanded && fit && fitToggle.checked;
    fitCaption.hidden = !showFit;
    const projectionEnd = showFit ? Math.max(+fullEnd, +d3.utcYear.offset(last.day, 1)) : +fullEnd;
    const end = observedDomain ? new Date(Math.max(+last.day, +d3.utcDay.offset(first.day, 1))) : new Date(projectionEnd);
    const x = d3.scaleUtc([first.day, end], [left, right]);
    const y = d3.scaleLinear([0, 1], [bottom, top]);
    if (observedDomain) {
      const maxShare = Math.max(last.share, showFit ? fittedShare(end) : 0);
      y.domain([0, maxShare || 1 / (total || 1)]).nice(4);
    }
    if (trends.length) {
      // A free intercept can place the fitted count slightly below zero.
      const fittedShares = trends.flatMap(trend => [trend.firstShare, trend.lastShare]);
      y.domain([Math.min(0, ...fittedShares), Math.max(y.domain()[1], ...fittedShares)]);
    }
    const yTicks = observedDomain ? y.ticks(4).filter(value => value >= 0) : [0, .25, .50, .75, 1];
    const grid = plot.selectAll('g.y-tick').data(yTicks).join('g').attr('class', 'y-tick')
      .attr('transform', value => 'translate(0,' + y(value) + ')');
    grid.append('line').attr('class', 'grid-line').attr('x1', left).attr('x2', right);
    grid.append('text').attr('x', left - 8).attr('dy', '0.32em').attr('text-anchor', 'end').text(percent);

    const xTicks = !expanded && zoom.checked ? x.ticks(width < 500 ? 4 : 6) : x.ticks(d3.utcYear.every(1));
    let dateFormat = '%b %Y';
    if (!zoom.checked && width < 450) dateFormat = '%Y';
    if (zoom.checked && end - first.day < 60 * 86400000) dateFormat = '%b %-d';
    const dateLabel = d3.utcFormat(expanded ? '1.1.%Y' : dateFormat);
    plot.selectAll('text.x-tick').data(xTicks).join('text').attr('class', 'x-tick')
      .attr('x', x).attr('y', bottom + 22)
      .attr('text-anchor', day => x(day) > right - 26 ? 'end' : 'middle')
      .text(dateLabel);

    const area = d3.area().x(point => x(point.day)).y0(y(0)).y1(point => y(point.share))
      .curve(d3.curveStepAfter);
    plot.append('path').attr('class', 'series status-likely').attr('d', area(points));
    plot.selectAll('line.historical-linear-fit').data(trends).join('line').attr('class', 'historical-linear-fit')
      .attr('x1', trend => x(trend.from)).attr('y1', trend => y(trend.firstShare))
      .attr('x2', trend => x(trend.through)).attr('y2', trend => y(trend.lastShare));
    if (showFit) {
      const line = d3.line().x(day => x(day)).y(day => y(fittedShare(day)));
      const drawSegment = (from, through, className) => {
        const days = d3.utcDay.range(from, through);
        days.push(through);
        plot.append('path').attr('class', className).attr('d', line(days));
      };
      drawSegment(first.day, last.day, 'raw-fit-line');
      if (+end > +last.day && !zoom.checked) drawSegment(last.day, end, 'raw-fit-line projection');
    }
    if (last.count) {
      plot.append('circle').attr('class', 'endpoint status-likely').attr('r', 4)
        .attr('cx', x(last.day)).attr('cy', y(last.share));
    }
    const anchorLeft = x(last.day) > right - 70;
    plot.append('text').attr('class', 'endpoint-label').attr('text-anchor', anchorLeft ? 'end' : 'start')
      .attr('x', x(last.day) + (anchorLeft ? -7 : 7)).attr('y', Math.max(top + 4, y(last.share) - 9))
      .text(last.count + '/' + total);
    const observationLabel = point => formatDay(point.day) + ' · ' + point.count + ' of ' + total +
      ' problems with a public solution (' + percent(point.share) + ')';
    const observations = plot.selectAll('a.observation').data(points.filter(point => point.href)).join('a').attr('class', 'observation')
      .attr('href', point => point.href).attr('aria-label', observationLabel);
    observations.append('title').text(observationLabel);
    observations.append('circle').attr('class', 'status-likely')
      .attr('cx', point => x(point.day)).attr('cy', point => y(point.share)).attr('r', 7);
  }

  chart.removeAttribute('hidden');
  zoom.addEventListener('change', draw);
  fitToggle.addEventListener('change', draw);
  seriesSelect.addEventListener('change', selectSeries);
  new ResizeObserver(draw).observe(chart);
  selectSeries();
})();
