/* Each solution enters the total once. A later Lean proof changes its category. */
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
  followFragment();

  const data = JSON.parse(document.getElementById('timeline-data').textContent);
  const formatDay = d3.utcFormat('%b %-d, %Y');
  const percent = d3.format('.1~%');
  const points = data.points.map(([day, count, verified]) => ({
    day: d3.utcParse('%Y-%m-%d')(day),
    count, verified,
    share: data.total ? count / data.total : 0,
    verifiedShare: data.total ? verified / data.total : 0,
    publication: document.getElementById('published-' + day),
  }));
  const publicationPoints = points.filter(point => point.publication);
  const first = points[0], last = points[points.length - 1];
  const fullEnd = new Date(Math.max(d3.utcYear.offset(first.day, 3), last.day));
  const chart = document.getElementById('progress-chart');
  const zoom = document.getElementById('zoom');
  const svg = d3.select(chart);
  const plot = svg.append('g');

  function draw() {
    const {width, height} = chart.getBoundingClientRect();
    if (!width || !height) return;
    svg.attr('viewBox', [0, 0, width, height]);
    plot.selectAll('*').remove();
    const left = 44, right = width - 12, top = 16, bottom = height - 34;
    const end = zoom.checked ? new Date(Math.max(+last.day, +d3.utcDay.offset(first.day, 1))) : fullEnd;
    const x = d3.scaleUtc([first.day, end], [left, right]);
    const y = d3.scaleLinear([0, 1], [bottom, top]);
    if (zoom.checked) y.domain([0, last.share || 1 / (data.total || 1)]).nice(4);
    const yTicks = zoom.checked ? y.ticks(4) : [0, .25, .50, .75, 1];
    const grid = plot.selectAll('g.y-tick').data(yTicks).join('g').attr('class', 'y-tick')
      .attr('transform', value => 'translate(0,' + y(value) + ')');
    grid.append('line').attr('class', 'grid-line').attr('x1', left).attr('x2', right);
    grid.append('text').attr('x', left - 8).attr('dy', '0.32em').attr('text-anchor', 'end').text(percent);

    const xTicks = zoom.checked ? x.ticks(width < 500 ? 4 : 6) : x.ticks(d3.utcYear.every(1));
    let dateFormat = '%b %Y';
    if (!zoom.checked && width < 450) dateFormat = '%Y';
    if (zoom.checked && end - first.day < 60 * 86400000) dateFormat = '%b %-d';
    const dateLabel = d3.utcFormat(dateFormat);
    plot.selectAll('text.x-tick').data(xTicks).join('text').attr('class', 'x-tick')
      .attr('x', x).attr('y', bottom + 22)
      .attr('text-anchor', day => x(day) > right - 26 ? 'end' : 'middle')
      .text(dateLabel);

    const area = d3.area().x(point => x(point.day)).curve(d3.curveStepAfter);
    plot.append('path').attr('class', 'series status-likely')
      .attr('d', area.y0(point => y(point.verifiedShare)).y1(point => y(point.share))(points));
    plot.append('path').attr('class', 'series status-lean')
      .attr('d', area.y0(bottom).y1(point => y(point.verifiedShare))(points));
    if (last.count > last.verified) {
      plot.append('circle').attr('class', 'endpoint status-likely').attr('r', 4)
        .attr('cx', x(last.day)).attr('cy', y(last.share));
    }
    if (last.verified) {
      plot.append('circle').attr('class', 'endpoint status-lean').attr('r', 4)
        .attr('cx', x(last.day)).attr('cy', y(last.verifiedShare));
    }
    const anchorLeft = x(last.day) > right - 70;
    plot.append('text').attr('class', 'endpoint-label').attr('text-anchor', anchorLeft ? 'end' : 'start')
      .attr('x', x(last.day) + (anchorLeft ? -7 : 7)).attr('y', Math.max(top + 4, y(last.share) - 9))
      .text(last.count + '/' + data.total);
    const observationLabel = point => formatDay(point.day) + ' · ' + point.count + ' of ' + data.total +
      ' (' + percent(point.share) + ') · Lean-verified ' + point.verified + ' · Public solution likely ' +
      (point.count - point.verified);
    const observations = plot.selectAll('a.observation').data(publicationPoints).join('a').attr('class', 'observation')
      .attr('href', point => '#' + point.publication.id).attr('aria-label', observationLabel);
    observations.append('title').text(observationLabel);
    observations.each(function(point) {
      const group = d3.select(this);
      const hasPublication = Boolean(point.publication.querySelector('.public-solutions'));
      if (hasPublication) {
        group.append('circle').attr('class', 'status-' + (point.count === point.verified ? 'lean' : 'likely'))
          .attr('cx', x(point.day)).attr('cy', y(point.share)).attr('r', 7);
      }
      if (point.publication.querySelector('.lean-source') && (!hasPublication || point.count > point.verified)) {
        group.append('circle').attr('class', 'status-lean')
          .attr('cx', x(point.day)).attr('cy', y(point.verifiedShare)).attr('r', 7);
      }
    });
  }

  chart.removeAttribute('hidden');
  document.getElementById('zoom-control').hidden = false;
  zoom.addEventListener('change', draw);
  new ResizeObserver(draw).observe(chart);
  draw();
})();
