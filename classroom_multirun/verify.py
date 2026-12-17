"""Offline verification. Run with python verify.py after build_multirun."""
import csv, math, hashlib, json, sys, copy
from pathlib import Path
from datetime import datetime
from collections import Counter
sys.dont_write_bytecode=True
from extract import pair

root=Path(__file__).resolve().parent
inp=root/'inputs'
out=root/'results'
cmp=out/'comparison'

def read(file):
    with file.open(encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f))

def polygon(pts):
    return abs(sum(a*d-b*c for (a,b),(c,d) in zip(pts,pts[1:]+pts[:1])))*.5

def self_test():
    q={'ordinal':'T01','triggered_at':'2026-12-15T14:50:00.000+08:00','status':'pending'}
    ok=dict(q,status='success',measured_at='2026-12-15T14:50:02.500+08:00',temperature_c='14.2',humidity_rh='53',message='第 2 次读取成功')
    def fixture(*events):
        return pair([dict(sequence=i,event="measurement",details={"result":r}) for i,r in enumerate(events,1)])[0]
    assert fixture(q)[0]['qc']=='no_terminal'
    assert fixture(ok)[0]['qc']=='orphan_terminal'
    assert fixture(q,ok,dict(ok,temperature_c='23'))[0]['qc']=='conflicting_terminals'
    assert fixture(q,dict(ok,temperature_c='Inf'))[0]['qc']=='invalid_value_or_time'
    assert fixture(q,dict(ok,humidity_rh='NaN'))[0]['qc']=='invalid_value_or_time'
    assert fixture(q,dict(ok,humidity_rh='101'))[0]['qc']=='invalid_value_or_time'
    assert fixture(q,dict(ok,measured_at='2026-12-15T14:49:59.000+08:00'))[0]['qc']=='invalid_value_or_time'
    assert fixture(q,ok,copy.copy(ok))[0]['extra_terminal']==1
    assert fixture(q,q,ok)[0]['extra_pending']==1
    second={'ordinal':'T01','triggered_at':'2026-12-15T14:50:01.000+08:00','status':'pending'}
    later=fixture(q,second,dict(ok,triggered_at=second['triggered_at']),ok)
    assert [i['result_event'] for i in later]==[4,3] and later[0]['delay_s']==2.5

self_test()
summary=read(cmp/'summary.csv')
checks=read(cmp/'S18_check.csv')
assert len(summary)==len(checks)==5
expected=[(12,11,1,0,''),(31,28,3,31,'15'),(34,28,5,33,'18'),(50,48,2,48,'19'),(50,44,6,50,'18')]
figs=[cmp/'comparison',cmp/'frame_evidence',out/'D15_1448'/'right_edge_check']
audit=read(cmp/'interpolation_audit.csv')
sensitivity=read(cmp/'edge_sensitivity.csv')
assert len(audit)==177
right={'T02','T05','T06','T09','T10','T13','T14'}
outer=right | {'S05','S12','S13','S20','S21','S28','S29'}
for row,s18,exp in zip(summary,checks,expected):
    key=row['key']
    src=inp/key; dst=out/key
    manifest=json.loads((src/'index.json').read_text(encoding='utf-8'))
    assert manifest['run_id']==row['run_id']==s18['run_id']
    for frame in read(src/'frames.csv'):
        assert hashlib.sha256((src/(frame['frame']+'.jpg')).read_bytes()).hexdigest()==frame['sha256']
    before=read(src/'requests.csv'); after=read(dst/'stations.csv')
    assert len(before)==len(after)==int(row['requests'])==exp[0]
    assert (int(row['first']),int(row['retry']),int(row['mapped_valid']),s18['S18_ordinal'])==exp[1:]
    loc=[r['physical_station'] for r in after if r['used_in_map']=='1']
    assert len(set(loc))==len(loc)==exp[3]
    for a,b in zip(before,after):
        assert b['run_id']==row['run_id']
        for k in ('triggered_at','result_at','software_ordinal','status','pending_event','result_event','qc'):
            assert a[k]==b[k],(key,k,a[k],b[k])
        if a['result_at']:
            delay=(datetime.fromisoformat(b['result_at'])-datetime.fromisoformat(b['triggered_at'])).total_seconds()
            assert abs(delay-float(b['delay_s']))<1e-7
        for k in ('temperature_c','humidity_rh'):
            assert float(a[k])==float(b[k]) or (math.isnan(float(a[k])) and math.isnan(float(b[k])))
        if b['physical_station']=='S18':
            assert s18['S18_status']==b['status'] and b['result_event']==s18['result_event']
            assert b['temperature_c']==s18['temperature_c'] and b['humidity_rh']==s18['humidity_rh']
    if key=='D14_1453':
        assert s18['result_event']=='4507' and s18['S18_status']=='timeout'
        assert float(s18['delay_s'])==10.024 and 'S18' not in loc
        assert abs(float(row['area_m2'])-28.41755518)<1e-6
    if key=='D15_1442':
        assert 'S07' not in loc and 'S34' in loc and len(loc)==48
        assert [r['software_ordinal'] for r in after if r['used_in_map']=='0']==['5','6']
    if key=='D15_1448':
        assert len(loc)==50 and s18['result_event']=='11277'
        assert loc[25:27]==['S18','S19']
        assert [r['triggered_at'][11:] for r in after[25:27]]==['14:51:15.080+08:00','14:51:18.780+08:00']
        assert [float(r['temperature_c']) for r in after]==[14.2]*26+[14.1]*24
        assert all(float(r['humidity_rh'])==53 for r in after)
        assert max((float(r['delay_s']),r['physical_station']) for r in after)==(4.101,'T02')
    # Reconstruct both membership counts directly from the saved mesh.
    # All retained old faces can be recovered by filtering the new mesh
    # because the Delaunay inputs are identical for the two edge limits.
    rows=[r for r in audit if r['key']==key]
    assert len(rows)==len(after)
    area=old_area=0
    counts=Counter()
    previous=Counter()
    extra=[]
    faces=read(dst/'triangles.csv') if loc else []
    for f in faces:
        ids=[int(j)-1 for j in f.values()]
        assert len(set(ids))==3 and all(0<=j<len(after) and after[j]['used_in_map']=='1' for j in ids)
        p=[(float(after[j]['x_m_approx']),float(after[j]['y_m_approx'])) for j in ids]
        longest=max(math.dist(p[j],p[j-1]) for j in range(3))
        assert longest<=1.85+1e-9 and polygon(p)>0
        counts.update(ids)
        area+=polygon(p)
        if longest<=1.80+1e-9:
            previous.update(ids)
            old_area+=polygon(p)
        else:
            extra.append({after[j]['physical_station'] for j in ids})
    assert abs(area-float(row['area_m2']))<1e-7
    assert set(counts)=={j for j,r in enumerate(after) if r['used_in_map']=='1'}
    for j,(record,r) in enumerate(zip(rows,after)):
        assert int(record['trigger_row'])==j+1
        assert all(record[k]==r[k] for k in ('run_id','software_ordinal','physical_station',
                                              'triggered_at','temperature_c','humidity_rh','qc'))
        assert record['eligible']==r['used_in_map']==record['used_in_interpolation']
        assert float(record['limit_m'])==1.85 and float(record['previous_limit_m'])==1.80
        assert int(record['triangles'])==counts[j] and int(record['previous_triangles'])==previous[j]
    if loc:
        limits={float(r['limit_m']):r for r in sensitivity if r['key']==key}
        assert [lim for lim,r in limits.items() if int(r['primary'])]==[1.85]
        for lim,c,value in [(1.80,previous,old_area),(1.85,counts,area)]:
            assert int(limits[lim]['vertices'])==len(c)
            assert int(limits[lim]['triangles'])*3==sum(c.values())
            assert abs(float(limits[lim]['full_m2'])-value)<1e-7
    if key in ('D15_1442','D15_1448'):
        assert len(extra)==12 and all(face<=outer and face & right for face in extra)
        assert {after[j]['physical_station'] for j in set(counts)-set(previous)}==right-{'T02'}
        assert round(area-old_area,2)==9.96
    if key=='D15_1448':
        assert (len(counts),len(previous),len(faces))==(50,44,75)
        assert {after[j]['physical_station']:counts[j] for j in counts
                if after[j]['physical_station'] in right}=={
                    'T02':3,'T05':2,'T06':3,'T09':4,'T10':2,'T13':3,'T14':2}
        assert Counter(after[j]['kind'] for j in counts if after[j]['qc']=='retry')=={'turn':3,'tape':3}
        assert {after[j]['physical_station'] for j in counts if after[j]['physical_station'] in right
                and float(after[j]['temperature_c'])==14.2}=={'T02','T05','T06'}
    figs.extend([dst/'map',dst/'time_qc'])
    if int(row['corner_requests']):figs.append(dst/'bend_effect')

# Regression checks for the numerical claims in both language versions.
totals=[sum(int(r[k]) for r in summary) for k in ('first','retry','timeout','valid','requests','mapped_valid')]
assert totals==[159,17,1,176,177,162]
valid=[r for r in read(cmp/'all_requests.csv') if r['valid']=='1']
assert max((float(r['delay_s']),r['key'],r['physical_station']) for r in valid)==(6.154,'D15_1442','S15')
paired=[r for r in read(cmp/'paired_points.csv') if r['earlier']=='D15_1442'
        and r['later']=='D15_1448' and r['physical_station'].startswith('S')]
assert len(paired)==len({r['physical_station'] for r in paired})==33
for field,expected_mean in [('delta_c',-0.60),('delta_rh_pp',1.36)]:
    assert round(math.fsum(float(r[field]) for r in paired)/len(paired),2)==expected_mean

wall=polygon([(float(r['wall_x_m']),float(r['wall_y_m'])) for r in read(cmp/'drawn_boundary.csv')])
limits={float(r['limit_m']):r for r in sensitivity if r['key']=='D15_1448'}
tape,full=[float(limits[1.85][k]) for k in ('tape_m2','full_m2')]
assert [round(v,2) for v in (wall,tape,full,full-tape)]==[81.75,31.30,52.41,21.11]
assert [round(100*v,1) for v in (tape/wall,full/wall,(full-tape)/wall,full/tape-1)]==[38.3,64.1,25.8,67.4]
assert round(float(limits[1.80]['full_m2']),2)==42.45
assert limits[1.85]['full_m2']==limits[1.90]['full_m2']

for f in figs:
    pdf=f.with_suffix('.pdf').read_bytes()
    assert pdf.startswith(b'%PDF') and b'%%EOF' in pdf[-256:]
    assert f.with_suffix('.png').read_bytes().startswith(b'\x89PNG')
    assert f.with_suffix('.fig').stat().st_size>5000
print('Pass: request edge cases, 5 runs, 177 requests, 176 valid readings, 162 supported observations, 50/50 final vertices, all 7 right bends, areas and',len(figs),'figure sets.')
