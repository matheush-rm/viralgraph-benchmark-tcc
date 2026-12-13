import json,glob,os,statistics as st,re,sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'runs'))
g={}
for d in sorted(glob.glob('*-smoke-*20261212T*')+glob.glob('*-smoke-*20261213T*')):
    if d[-16:]<'20261212T1550': continue
    m=re.match(r'(baseline|viral)-(sync|async)-smoke-?(\w*?)-?2026',d)
    if not m: continue
    sc=m.group(3) or 'baseline'; a=m.group(2)
    if d.startswith('viral') and not os.path.exists(d+'/contagens.json'): continue
    try: s=json.load(open(d+'/summary.json'))['metrics']
    except Exception: continue
    if s['http_req_failed'].get('value',0)>=0.99: print('INVALIDO (100% falha):',d,file=sys.stderr); continue
    r=[s['http_reqs']['rate'],s['http_req_duration']['p(95)'],100*s['http_req_failed'].get('value',0)]
    c=json.load(open(d+'/contagens.json')).get('drenagem',{}) if os.path.exists(d+'/contagens.json') else {}
    r+=[c.get('pico_fila'),c.get('segundos_total')]
    g.setdefault((sc,a),[]).append(r)
if len(sys.argv)>1:
    print(min(len(v) for v in g.values()) if len(g)==6 else 0); sys.exit()
f=lambda v:'n.a.' if any(x is None for x in v) else (f"{st.mean(v):.1f}±{st.stdev(v):.1f}" if len(v)>1 else f"{v[0]:.1f}")
print("cen|arq|n|req/s|p95 ms|falha%|pico fila|drenagem s")
for k in sorted(g): print(k[0],k[1],len(g[k]),*[f([r[i] for r in g[k]]) for i in range(5)],sep='|')
