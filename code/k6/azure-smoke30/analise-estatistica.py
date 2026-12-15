#!/usr/bin/env python3
"""Análise estatística da bateria Azure smoke x30 (artigo, Seções 4.4 e 6).

Recalcula, a partir dos summary.json (k6) e contagens.json de cada execução em runs/, todas as
estatísticas das Tabelas 2 e 3 e os dados do gráfico de caixa. Nenhum valor é digitado à mão.

Uso:  python3 analise-estatistica.py [--fig ../../../artigo/figuras/boxplot-dados.tex]
Requer: numpy, scipy.

Definições adotadas (ver changelog do artigo):
- Execução válida: mesma regra do agg-smoke30.py (timestamp >= 20261212T1550, cenários viral com
  contagens.json, descarte de execuções com 100% de falha).
- Requisições de carga: somente as do cenário k6 "traffic". Na orientada a eventos, o k6 também
  executa a sonda da fila (cenário "queue", GET no endpoint Prometheus do RabbitMQ), cujas
  requisições entram em http_reqs/http_req_failed globais e são excluídas aqui. Na busca de perfil
  (baseline_user_lookup.js) não há sonda nem tag de cenário; usa-se o total.
- Duração da execução k6: http_reqs.count / http_reqs.rate (inclui encerramento gracioso e, na
  orientada a eventos, o término da sonda).
- Vazão: requisições de carga / duração da execução k6.
- Vazão efetiva: requisições de carga bem-sucedidas / (duração da execução k6 + tempo até a
  estabilização das contagens, drenagem.segundos_total). A drenagem é medida a partir do fim da
  execução k6, então o denominador é o tempo de parede do início da carga até contagens estáveis.
- Latências (p50, p95, p99): http_req_duration global do summary (inclui a sonda na orientada a
  eventos; o summary não traz percentis restritos ao cenário traffic).
- Censura: um percentil q é censurado quando a proporção de falhas da execução é >= 1 - q, pois as
  requisições que atingem o tempo limite de 30 s ocupam a cauda superior da distribuição.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import re
import statistics as st
import sys
from pathlib import Path

import numpy as np
from scipy import stats

HERE = Path(__file__).resolve().parent
RUNS = HERE / 'runs'
RUN_RE = re.compile(r'^(baseline|viral)-(sync|async)-smoke-?(\w*?)-?(2026\d{4}T\d{6}Z)$')
SCEN = ['baseline', 'organic', 'viral_peak']
SCEN_PT = {'baseline': 'Busca de perfil', 'organic': 'Viralização orgânica', 'viral_peak': 'Pico de viralização'}
ARCH = ['sync', 'async']
NOMINAL_S = {'baseline': 40, 'organic': 40, 'viral_peak': 55}  # soma das stages do k6 (só para limite)
ALPHA = 0.05


def load_runs():
    groups, discarded, ignored = {}, [], []
    for d in sorted(os.listdir(RUNS)):
        m = RUN_RE.match(d)
        if not m:
            ignored.append(d); continue
        kind, arch, sc, ts = m.group(1), m.group(2), (m.group(3) or 'baseline'), m.group(4)
        if ts < '20261212T1550':
            ignored.append(d); continue
        p = RUNS / d
        if kind == 'viral' and not (p / 'contagens.json').exists():
            ignored.append(d); continue
        s = json.loads((p / 'summary.json').read_text())['metrics']
        if s['http_req_failed'].get('value', 0) >= 0.99:
            discarded.append(d); continue
        c = json.loads((p / 'contagens.json').read_text()) if (p / 'contagens.json').exists() else None
        tr = s.get('http_req_failed{scenario:traffic}') or s['http_req_failed']
        fails = tr.get('passes', 0)               # Rate: passes = valores verdadeiros = falhas
        reqs = tr.get('passes', 0) + tr.get('fails', 0)
        dur = s['http_reqs']['count'] / s['http_reqs']['rate']
        lat = s['http_req_duration']
        drain = c['drenagem']['segundos_total'] if c else 0.0
        if c and (not c['drenagem'].get('completa') or drain is None):
            raise SystemExit(f'drenagem incompleta em {d}: tratar antes de analisar')
        r = dict(dir=d, reqs=reqs, fails=fails, ok=reqs - fails, dur=dur, drain=drain,
                 http_all=s['http_reqs']['count'], rate_k6=s['http_reqs']['rate'],
                 fail_pct=100 * fails / reqs, fail_pct_k6=100 * s['http_req_failed'].get('value', 0),
                 p50=lat['p(50)'], p95=lat['p(95)'], p99=lat['p(99)'],
                 pico=(c['drenagem'].get('pico_fila') if c else None))
        r['vazao'] = reqs / dur
        r['vazao_ef'] = r['ok'] / (dur + drain)
        r['vazao_nominal'] = reqs / NOMINAL_S[sc]
        r['cens95'] = fails / reqs >= 0.05
        r['cens99'] = fails / reqs >= 0.01
        groups.setdefault((sc, arch), []).append(r)
    return groups, discarded, ignored


def msd(v):
    return st.mean(v), st.stdev(v)


def welch(a, b):
    """Diferença b - a (eventos - síncrona), IC 95% de Welch, t, gl, p bicaudal, d de Cohen."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    na, nb = len(a), len(b)
    va, vb = a.var(ddof=1), b.var(ddof=1)
    diff = b.mean() - a.mean()
    se = math.sqrt(va / na + vb / nb)
    df = (va / na + vb / nb) ** 2 / ((va / na) ** 2 / (na - 1) + (vb / nb) ** 2 / (nb - 1))
    t = diff / se
    p = 2 * stats.t.sf(abs(t), df)
    q = stats.t.ppf(0.975, df)
    sp = math.sqrt(((na - 1) * va + (nb - 1) * vb) / (na + nb - 2))
    chk = stats.ttest_ind(b, a, equal_var=False)
    assert abs(chk.statistic - t) < 1e-9 and abs(chk.pvalue - p) < 1e-9
    mw = stats.mannwhitneyu(b, a, alternative='two-sided')
    return dict(diff=diff, lo=diff - q * se, hi=diff + q * se, t=t, df=df, p=p, d=diff / sp,
                mw_U=float(mw.statistic), mw_p=float(mw.pvalue))


def wilson(x, n, z=1.959963984540054):
    ph = x / n
    den = 1 + z * z / n
    c = (ph + z * z / (2 * n)) / den
    h = z * math.sqrt(ph * (1 - ph) / n + z * z / (4 * n * n)) / den
    return ph, max(0.0, c - h), min(1.0, c + h)


def newcombe(x1, n1, x2, n2):
    """Diferença p2 - p1 com IC 95% híbrido de escore (Newcombe, 1998, método 10)."""
    p1, l1, u1 = wilson(x1, n1)
    p2, l2, u2 = wilson(x2, n2)
    d = p2 - p1
    lo = d - math.sqrt((p2 - l2) ** 2 + (u1 - p1) ** 2)
    hi = d + math.sqrt((u2 - p2) ** 2 + (p1 - l1) ** 2)
    return d, lo, hi


def holm(pvals):
    order = sorted(range(len(pvals)), key=lambda i: pvals[i])
    m, adj, run = len(pvals), [0.0] * len(pvals), 0.0
    for k, i in enumerate(order):
        run = max(run, min(1.0, (m - k) * pvals[i]))
        adj[i] = run
    return adj


def boxstats(v):
    v = np.sort(np.asarray(v, float))
    q1, med, q3 = np.percentile(v, [25, 50, 75])  # interpolação linear (numpy padrão)
    iqr = q3 - q1
    lw = v[v >= q1 - 1.5 * iqr].min()
    uw = v[v <= q3 + 1.5 * iqr].max()
    out = v[(v < lw) | (v > uw)]
    return dict(q1=q1, med=med, q3=q3, lw=lw, uw=uw, out=out.tolist())


def write_fig(groups, path: Path):
    """Gera os macros pgfplots da Figura 2: grade 2 x 3 (vazão e p95 x três cenários).

    Um macro por célula (ex.: \\FigVazaoBusca), com escala linear própria. Em cada célula, a posição
    1 é a síncrona e a 2 é a orientada a eventos. Quartis com interpolação linear (numpy) e bigodes
    no último valor dentro de 1,5 IIQ (Tukey). Grupos com p95 censurado ficam sem caixa e sem pontos.
    """
    rng = np.random.default_rng(42)  # deslocamento horizontal (jitter) determinístico
    name = {'baseline': 'Busca', 'organic': 'Organica', 'viral_peak': 'Pico'}
    style = {'sync': 'FigSinc', 'async': 'FigEv'}
    lines = ['% Gerado por code/k6/azure-smoke30/analise-estatistica.py; não editar à mão.',
             '% Valores por execução lidos de runs/*/summary.json e contagens.json (dados brutos).']
    for metric, mname in (('vazao', 'Vazao'), ('p95', 'Pnoventaecinco')):
        for sc in SCEN:
            lines.append(f'\\newcommand{{\\Fig{mname}{name[sc]}}}{{%')
            for pos, arch in enumerate(ARCH, start=1):
                g = groups[(sc, arch)]
                if metric == 'p95' and any(r['cens95'] for r in g):
                    lines.append(f'  % {arch}: p95 censurado no tempo limite em {sum(r["cens95"] for r in g)}/30 execuções; omitido')
                    continue
                v = [r[metric] for r in g]
                b = boxstats(v)
                lines.append(
                    f'  \\addplot+[{style[arch]}, boxplot/draw direction=y, boxplot prepared={{draw position={pos}, '
                    f'lower whisker={b["lw"]:.4f}, lower quartile={b["q1"]:.4f}, median={b["med"]:.4f}, '
                    f'upper quartile={b["q3"]:.4f}, upper whisker={b["uw"]:.4f}}}] coordinates {{}};')
                pts = ' '.join(f'({pos + x:.3f},{y:.4f})' for x, y in zip(rng.uniform(-0.2, 0.2, len(v)), v))
                lines.append(f'  \\addplot[FigPontos] coordinates {{{pts}}};')
            lines.append('}')
    path.write_text('\n'.join(lines) + '\n', encoding='utf-8')


def br(x, nd=1):
    """Formato pt-BR com separador de milhar (ponto) e vírgula decimal."""
    s = f'{x:,.{nd}f}'
    return s.replace(',', 'X').replace('.', ',').replace('X', '.')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fig', type=Path, default=HERE.parent.parent.parent / 'artigo' / 'figuras' / 'boxplot-dados.tex')
    ap.add_argument('--json', type=Path, default=HERE / 'analise-estatistica.json')
    a = ap.parse_args()

    groups, discarded, ignored = load_runs()
    assert sorted(groups) == sorted((s, x) for s in SCEN for x in ARCH)
    out = {'descartadas': discarded, 'ignoradas': ignored,
           'n': {f'{k[0]}/{k[1]}': len(v) for k, v in groups.items()}}
    P = print
    P(f'Execuções encontradas: {sum(len(v) for v in groups.values()) + len(discarded)} '
      f'(válidas {sum(len(v) for v in groups.values())}; descartadas {len(discarded)}: {discarded})')

    # ---------- Tabela 2 (descritiva) ----------
    desc = {}
    P('\n== Tabela 2: média ± dp (n por grupo) ==')
    keys = ['reqs', 'vazao', 'vazao_ef', 'p50', 'p95', 'p99', 'fail_pct', 'pico', 'drain', 'dur',
            'rate_k6', 'fail_pct_k6', 'http_all', 'vazao_nominal']
    for k, g in sorted(groups.items(), key=lambda kv: (SCEN.index(kv[0][0]), ARCH.index(kv[0][1]))):
        row = {}
        for f in keys:
            v = [r[f] for r in g]
            row[f] = None if any(x is None for x in v) else msd(v)
        row['cens95'] = sum(r['cens95'] for r in g)
        row['cens99'] = sum(r['cens99'] for r in g)
        row['n'] = len(g)
        desc[f'{k[0]}/{k[1]}'] = row
        P(f'{k[0]:10s} {k[1]:5s} n={len(g)} ' + ' '.join(
            f'{f}={row[f][0]:.2f}±{row[f][1]:.2f}' if row[f] else f'{f}=n.a.' for f in keys)
          + f' censurados95={row["cens95"]} censurados99={row["cens99"]}')
    out['descritiva'] = desc

    # ---------- Normalidade (Shapiro-Wilk) ----------
    P('\n== Shapiro-Wilk por grupo (W; p) ==')
    sw = {}
    for f in ('vazao', 'vazao_ef', 'p95'):
        for k, g in groups.items():
            v = [r[f] for r in g]
            if f == 'p95' and any(r['cens95'] for r in g):
                continue
            if f == 'vazao_ef' and k[0] == 'baseline':
                continue
            res = stats.shapiro(v)
            sw[f'{f}/{k[0]}/{k[1]}'] = (float(res.statistic), float(res.pvalue))
    for k in sorted(sw):
        P(f'  {k:28s} W={sw[k][0]:.3f} p={sw[k][1]:.4f}{"  <0,05" if sw[k][1] < ALPHA else ""}')
    out['shapiro'] = sw

    # ---------- Comparações contínuas (Welch + Mann-Whitney) ----------
    tests = []
    for sc in SCEN:
        S, E = groups[(sc, 'sync')], groups[(sc, 'async')]
        for f in ('vazao', 'p95', 'vazao_ef'):
            if f == 'p95' and (any(r['cens95'] for r in S) or any(r['cens95'] for r in E)):
                P(f'\n[{sc}] p95 excluído do modelo contínuo: execuções censuradas '
                  f'(sync {sum(r["cens95"] for r in S)}/30, async {sum(r["cens95"] for r in E)}/30)')
                continue
            if f == 'vazao_ef' and sc == 'baseline':
                continue  # sem escrita e sem drenagem: vazão efetiva = vazão (0 falhas)
            w = welch([r[f] for r in S], [r[f] for r in E])
            tests.append(dict(cen=sc, met=f, kind='welch', **w))

    # ---------- Proporção de falhas no pico (Wilson + Fisher + Newcombe) ----------
    props = {}
    for sc in SCEN:
        for arch in ARCH:
            g = groups[(sc, arch)]
            x, n = sum(r['fails'] for r in g), sum(r['reqs'] for r in g)
            p, lo, hi = wilson(x, n)
            props[f'{sc}/{arch}'] = dict(falhas=x, reqs=n, p=p, lo=lo, hi=hi)
    out['proporcoes'] = props
    S, E = props['viral_peak/sync'], props['viral_peak/async']
    table = [[S['falhas'], S['reqs'] - S['falhas']], [E['falhas'], E['reqs'] - E['falhas']]]
    fis = stats.fisher_exact(table, alternative='two-sided')
    chi = stats.chi2_contingency(table, correction=True)
    dd, dlo, dhi = newcombe(S['falhas'], S['reqs'], E['falhas'], E['reqs'])
    tests.append(dict(cen='viral_peak', met='falhas', kind='fisher', diff=dd, lo=dlo, hi=dhi,
                      p=float(fis.pvalue), odds=float(fis.statistic), chi2=float(chi.statistic),
                      chi2_p=float(chi.pvalue)))
    # Sensibilidade: IC t sobre as 30 proporções por execução (capta a variação entre execuções).
    per = {arch: [r['fails'] / r['reqs'] for r in groups[('viral_peak', arch)]] for arch in ARCH}
    sens = {}
    for arch in ARCH:
        m, sd = msd(per[arch]); h = stats.t.ppf(0.975, 29) * sd / math.sqrt(30)
        sens[arch] = (m, m - h, m + h)
    out['falhas_pico_ic_t_por_execucao'] = sens

    adj = holm([t['p'] for t in tests])
    for t, pa in zip(tests, adj):
        t['p_holm'] = pa
    out['testes'] = tests

    P('\n== Tabela 3: eventos - síncrona ==')
    for t in tests:
        if t['kind'] == 'welch':
            P(f"  {t['cen']:10s} {t['met']:8s} dif={t['diff']:+.3f} IC=[{t['lo']:.3f}; {t['hi']:.3f}] "
              f"t={t['t']:.2f} gl={t['df']:.1f} p={t['p']:.3g} p_holm={t['p_holm']:.3g} d={t['d']:.2f} "
              f"MW U={t['mw_U']:.0f} p={t['mw_p']:.3g}")
        else:
            P(f"  {t['cen']:10s} falhas   dif(p_ev-p_sinc)={100*t['diff']:+.3f} pp IC=[{100*t['lo']:.3f}; "
              f"{100*t['hi']:.3f}] Fisher p={t['p']:.3g} p_holm={t['p_holm']:.3g} OR={t['odds']:.5f} "
              f"qui2(Yates)={t['chi2']:.1f} p={t['chi2_p']:.3g}")
    P('\n== Proporção agregada de falhas (Wilson, IC 95%) ==')
    for k, v in props.items():
        P(f"  {k:20s} {v['falhas']}/{v['reqs']} = {100*v['p']:.4f}% IC=[{100*v['lo']:.4f}; {100*v['hi']:.4f}]")
    P('  sensibilidade (IC t sobre 30 proporções por execução): ' +
      '; '.join(f'{a}: {100*m:.3f}% [{100*l:.3f}; {100*h:.3f}]' for a, (m, l, h) in sens.items()))

    # ---------- Reprodução da v1.12 (definição antiga: http_reqs.rate global, p95 censurado) ----------
    P('\n== Reprodução da Tabela 3 da v1.12 (vazão = http_reqs.rate global) ==')
    old = []
    for sc in SCEN:
        S, E = groups[(sc, 'sync')], groups[(sc, 'async')]
        for f in ('rate_k6', 'p95'):
            w = welch([r[f] for r in S], [r[f] for r in E])
            old.append(dict(cen=sc, met=f, **w))
            P(f"  {sc:10s} {f:8s} dif={w['diff']:+.2f} IC=[{w['lo']:.2f}; {w['hi']:.2f}] t={w['t']:.2f} "
              f"gl={w['df']:.1f} p={w['p']:.3g} d={w['d']:.2f}")
    out['v1_12_reproducao'] = old

    # ---------- Limite da vazão orgânica (duração nominal) ----------
    P('\n== Vazão sobre a duração nominal das stages (limite superior; sem encerramento gracioso) ==')
    for sc in SCEN:
        for arch in ARCH:
            m, sd = msd([r['vazao_nominal'] for r in groups[(sc, arch)]])
            dm, dsd = msd([r['dur'] for r in groups[(sc, arch)]])
            P(f'  {sc:10s} {arch:5s} {m:.2f}±{sd:.2f} req/s (duração k6 medida {dm:.1f}±{dsd:.1f} s; '
              f'nominal {NOMINAL_S[sc]} s)')
    S, E = groups[('organic', 'sync')], groups[('organic', 'async')]
    w = welch([r['vazao_nominal'] for r in S], [r['vazao_nominal'] for r in E])
    P(f"  orgânica, Welch sobre duração nominal: dif={w['diff']:+.2f} IC=[{w['lo']:.2f}; {w['hi']:.2f}] p={w['p']:.3g}")
    out['organica_vazao_nominal_welch'] = w

    # ---------- Persistência após o fim da carga (contagens.json) ----------
    P('\n== Persistência após o fim da carga (média ± dp por execução) ==')
    pers = {}
    for sc in ('organic', 'viral_peak'):
        for arch in ARCH:
            rows = []
            for r in groups[(sc, arch)]:
                c = json.loads((RUNS / r['dir'] / 'contagens.json').read_text())
                fe, ff = c['persistidos_fim_carga']['feed_items'], c['persistidos_final']['feed_items']
                rows.append(dict(
                    feed_apos=100 * (ff - fe) / ff if ff else 0.0,
                    excesso_posts=c['persistidos_final']['posts'] - c['aceitos']['posts'],
                    excesso_shares=c['persistidos_final']['shares'] - c['aceitos']['shares']))
            pers[f'{sc}/{arch}'] = {k: msd([x[k] for x in rows]) for k in rows[0]}
            P(f'  {sc:10s} {arch:5s} ' + ' '.join(f'{k}={m:.1f}±{s:.1f}' for k, (m, s) in pers[f"{sc}/{arch}"].items()))
    out['persistencia_apos_carga'] = pers
    vr = {f'{f}/{sc}': (desc[f'{sc}/async'][f][1] / desc[f'{sc}/sync'][f][1]) ** 2
          for f in ('vazao', 'vazao_ef', 'p95') for sc in SCEN
          if not (f == 'p95' and sc == 'viral_peak') and not (f == 'vazao_ef' and sc == 'baseline')}
    vr = {k: max(v, 1 / v) for k, v in vr.items()}
    P('\n== Razão entre variâncias (maior/menor) ==\n  ' + '; '.join(f'{k}={v:.1f}' for k, v in vr.items()))
    out['razao_variancias'] = vr

    write_fig(groups, a.fig)
    a.json.write_text(json.dumps(out, indent=1, ensure_ascii=False, default=float), encoding='utf-8')
    P(f'\nFigura: {a.fig}\nJSON: {a.json}')


if __name__ == '__main__':
    main()
