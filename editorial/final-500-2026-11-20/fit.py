"""Reproduce both fixed-ceiling curves from the final 500 and the dated assessments."""
import calendar
import hashlib
import json
from collections import Counter
from datetime import date, timedelta
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from matplotlib.ticker import PercentFormatter
import numpy as np
from scipy.optimize import curve_fit
from scipy.special import expit, logit
from scipy.stats import fisk

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[1]
START, END = date(2026, 1, 1), date(2029, 1, 1)
BATCH = date(2026, 10, 6)
CUTOFF = date(2026, 11, 20)
EDITION = 'e90ae9a4e883b8dbbe3f'
N = 500


def two_months_earlier(day):
    year, month0 = divmod(day.year * 12 + day.month - 3, 12)
    return date(year, month0 + 1, min(day.day, calendar.monthrange(year, month0 + 1)[1]))


def read(name):
    return json.loads((ROOT / name).read_text())


def cumulative(events, dates):
    prior = sum(count for day, count in events.items() if day < dates[0])
    return 100 * (prior + np.cumsum([events[day] for day in dates])) / N


def draw(name, fn, params, milestones, dates, actual, scenario):
    ink, muted, raw, adjusted, fit = '#162e30', '#425c60', '#006b60', '#3066a1', '#9c461c'
    fig = plt.figure(figsize=(11.5, 7.55), facecolor='white')
    ax = fig.add_axes([.077, .322, .866, .465])
    fig.text(.077, .924, 'How fast are 500 Atlas problems being solved?', fontsize=24, weight='bold', color=ink)
    subtitle = 'Logistic fit' if name == 'logistic' else 'Log-logistic fit with a power-law tail'
    fig.text(.077, .865, subtitle + '  ·  100% eventually solved', fontsize=15, color=muted)
    ax.set_xlim(START, END)
    ax.set_ylim(0, 100)
    ax.set_yticks(np.arange(0, 101, 20))
    ax.yaxis.set_major_formatter(PercentFormatter(decimals=0))
    ax.set_axisbelow(True)
    ax.grid(axis='y', color='#dbe4e3', linewidth=.8)
    ax.spines[['top', 'left', 'right']].set_visible(False)
    ax.spines['bottom'].set_color('#a8b9b7')
    ax.tick_params(colors=muted, labelsize=11, length=0, pad=8)
    ticks = [date(y, m, 1) for y in range(2026, 2029) for m in (1, 7)] + [END]
    ax.set_xticks(ticks, labels=[t.strftime('%b %Y') for t in ticks])
    ax.axvspan(CUTOFF, END, color='#f5f7f7', zorder=0)
    ax.axvline(CUTOFF, color='#9badaa', linewidth=.9, linestyle=(0, (3, 3)))
    ax.text(mdates.date2num(CUTOFF)+11, 87, 'Projection', color=muted, fontsize=10)
    t = np.arange((END-START).days+1)
    all_dates = [START+timedelta(days=int(i)) for i in t]
    split = len(dates)-1
    ax.plot(all_dates[:split+1], fn(t[:split+1], *params), color=fit, lw=2.7, zorder=3)
    ax.plot(all_dates[split:], fn(t[split:], *params), color=fit, lw=2.7, linestyle=(0,(4,2)), zorder=3)
    ax.step(dates, scenario, where='post', color=adjusted, lw=2.15, zorder=4)
    ax.step(dates, actual, where='post', color=raw, lw=2.15, zorder=4)
    for y, c in [(actual[-1],raw),(scenario[-1],adjusted)]:
        ax.scatter([CUTOFF],[y],s=35,color=c,edgecolor='white',linewidth=.9,zorder=5)
    p95=milestones[1]
    day95=START+timedelta(days=round(p95['days_from_start']))
    ax.scatter([day95],[95],s=46,color=fit,edgecolor='white',linewidth=1.1,zorder=6)
    ax.annotate('95% solved', (day95,95), xytext=(5,-20), textcoords='offset points', color=fit, fontsize=10)
    for x, label, color in [(.077,f'{actual[-1]:.1f}% documented',raw),(.323,f'{scenario[-1]:.1f}% in scenario',adjusted),(.61,subtitle,fit)]:
        fig.text(x,.811,label,fontsize=11.5,color=color,weight='bold')
    labels=('Half remaining','25 remaining · 95% solved','20 remaining','1 remaining')
    for x,label,mark in zip((.077,.295,.555,.766), labels, milestones):
        when=date.fromisoformat(mark['nearest_date'])
        fig.text(x,.208,label,fontsize=11.3,color=muted)
        fig.text(x,.160,f'{when:%b} {when.day}, {when.year}',fontsize=16,weight='bold',color=ink)
    fig.text(.077,.088,'Scenario: researcher-led results are dated two months earlier. Lab results keep their public dates.',fontsize=11,color=muted)
    fig.text(.077,.052,'50 hypothetical solves are added on Oct 6, 2026. Observations end Nov 20, 2026.',fontsize=11,color=muted)
    fig.savefig(OUT / f'atlas-{name}-500.png', dpi=175, metadata={'Software':'Matplotlib'})
    plt.close(fig)


def main():
    selection = read('build/selected-green.json')
    assert len(selection['cards']) == N and selection['meta']['final_selection']['version'] == EDITION
    records = read('data/solution_assessments.json')
    assert records['as_of'] == CUTOFF.isoformat()
    rows, observed, modeled, groups = [], Counter(), Counter(), Counter()
    ids = sorted(c['id'] for c in selection['cards'])
    cohort_hash = hashlib.sha256(('\n'.join(ids)+'\n').encode()).hexdigest()
    assert cohort_hash == read('data/green_subsets.json')['parent_cohort_sha256']
    for i in ids:
        record = records['assessments'][i]
        if record['solved'] is not True:
            continue
        public = date.fromisoformat(record['public_date'])
        group = record['attribution']['group']
        effective = two_months_earlier(public) if group == 'academic' else public
        observed[public] += 1
        modeled[effective] += 1
        groups[group] += 1
        rows.append(dict(id=i, group=group, credit=record['attribution']['credit'],
                         public_date=public.isoformat(), fit_date=effective.isoformat(),
                         attribution_source=record['attribution']['source_url']))
    bonus = N // 10
    modeled[BATCH] += bonus
    days = np.arange((CUTOFF - START).days + 1)
    dates = [START + timedelta(days=int(t)) for t in days]
    actual, scenario = cumulative(observed, dates), cumulative(modeled, dates)
    prior = 100 * sum(count for day, count in modeled.items() if day < START) / N
    report = dict(selection_version=EDITION, cohort_sha256=cohort_hash,
                  n=N, as_of=CUTOFF.isoformat(), first_day=START.isoformat(), plot_end=END.isoformat(),
                  observed_count=len(rows), observed_by_group=dict(groups), adjusted_count=len(rows)+bonus,
                  calendar_months_subtracted_from_academic=2, pre_origin_count=round(prior*N/100),
                  hypothetical=dict(date=BATCH.isoformat(), count=bonus, share_of_all=.10,
                      announcement='https://openai.com/index/sharing-ai-progress-in-mathematics/'),
                  objective='Unweighted nonlinear least squares on daily cumulative percentage from Jan 1 through Nov 20 inclusive. Each calendar day is weighted equally. Both asymptotes are 100%. Dates are rounded to the nearest day.',
                  fits={}, documented_events=sorted(rows,key=lambda row:(row['public_date'],row['id'])))
    def logistic(t, rate, half):
        return 100 * expit(rate*(t-half))

    def loglogistic(t, exponent, scale):
        return prior + (100-prior)*fisk.cdf(t, exponent, scale=scale)

    for name, fn, guess, bounds in [('logistic',logistic,[.02,400],([1e-8,-np.inf],[np.inf,np.inf])),
                                   ('loglogistic',loglogistic,[4,400],([1,.001],[np.inf,np.inf]))]:
        params,_=curve_fit(fn, days, scenario, p0=guess, bounds=bounds, ftol=1e-13,xtol=1e-13,gtol=1e-13)
        a,b = params
        milestones=[]
        for remaining in (N//2,25,20,1):
            target=100*(1-remaining/N)
            offset=b+logit(target/100)/a if name=='logistic' else b*((target-prior)/(100-target))**(1/a)
            assert abs(fn(offset,*params)-target)<1e-7
            milestones.append(dict(remaining=remaining,percent=target,days_from_start=float(offset),
                                   nearest_date=(START+timedelta(days=round(offset))).isoformat()))
        parameters=dict(rate_per_day=a,midpoint_days=b) if name=='logistic' else dict(exponent=a,scale_days=b,initial_percent=prior)
        report['fits'][name]=dict(parameters=parameters,rmse_percentage_points=float(np.sqrt(np.mean((fn(days,*params)-scenario)**2))),milestones=milestones)
        draw(name,fn,params,milestones,dates,actual,scenario)
    (OUT/'fit.json').write_text(json.dumps(report, ensure_ascii=False,indent=2)+'\n')
    for name,v in report['fits'].items(): print(name, [(m['remaining'],m['nearest_date']) for m in v['milestones']])


if __name__ == '__main__':
    main()
