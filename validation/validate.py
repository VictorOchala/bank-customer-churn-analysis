"""Reconcile the supplied CSVs and SQL INSERT payloads; reproduce aggregate results.
Run from any folder with Python 3.9+; standard library only. Does not execute SQL or DAX.
"""
import csv, re, json, zipfile, hashlib
from collections import Counter, defaultdict
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def read(name):
    with (ROOT/'data'/name).open(encoding='utf-8-sig', newline='') as f:
        r=csv.DictReader(f); return r.fieldnames,list(r)

def number(x): return Decimal(x.replace('€',''))
def norm(x): return '' if x is None else x

def check():
    cfields,c=read('Customer_Info.csv'); afields,a=read('Account_Info.csv'); rf,r=read('Bank_Churn.csv')
    assert (len(c),len(a),len(r))==(10001,10002,10000)
    ref={x['CustomerId']:x for x in r}; assert len(ref)==10000
    def unique(rows, fields):
        distinct={tuple(x[k] for k in fields) for x in rows}
        out={x[0]:dict(zip(fields,x)) for x in distinct}; assert len(out)==len(distinct); return out
    cu,au=unique(c,cfields),unique(a,afields); assert cu.keys()==au.keys()==ref.keys()
    audit={'customer_duplicate_rows':len(c)-len(cu),'account_duplicate_rows':len(a)-len(au),'missing_age':sum(not x['Age'].strip() for x in c),'missing_surname':sum(not x['Surname'].strip() for x in c),'invalid_salary':sum(number(x['EstimatedSalary'])<0 for x in c),'nonstandard_france_raw_rows':sum(x['Geography'] in ('FRA','French') for x in c),'raw_card_matches_activity':sum(x['HasCrCard']==x['IsActiveMember'] for x in au.values()),'card_reference_mismatches':sum(str(int(x['HasCrCard']=='Yes'))!=ref[k]['HasCrCard'] for k,x in au.items())}
    assert list(audit.values())==[1,2,3,3,3,3274,10000,4992],audit
    clean=[]
    for k,x in cu.items():
        y=au[k]; z=ref[k]; assert x['Tenure']==y['Tenure']
        d={**x,**y}; d['Geography']={'FRA':'France','French':'France'}.get(x['Geography'],x['Geography']); d['Surname']=x['Surname'].strip() or z['Surname'];d['Age']=x['Age'] or z['Age'];d['EstimatedSalary']=z['EstimatedSalary'] if number(x['EstimatedSalary'])<0 else x['EstimatedSalary'];d['HasCrCard']=z['HasCrCard'];d['IsActiveMember']=str(int(y['IsActiveMember']=='Yes'))
        for f in rf:
            if f in ('Balance','EstimatedSalary'): assert number(d[f])==number(z[f]),(k,f)
            else: assert d[f]==z[f],(k,f,d[f],z[f])
        clean.append(d)
    # Check every embedded row, not just counts. Numeric reference tokens may differ in formatting.
    sql=(ROOT/'sql/01_Load_Data.sql').read_text(encoding='utf-8-sig')
    token=re.compile(r"N?'(?:[^']|'')*'|NULL|-?\d+(?:\.\d+)?")
    parsed=defaultdict(list); current=None
    for line in sql.splitlines():
        m=re.match(r'INSERT dbo\.(\w+) \(',line)
        if m: current=m.group(1); continue
        if current and line.startswith('('):
            vals=[]
            for t in token.findall(line):
                if t=='NULL': vals.append('')
                elif t.startswith(("N'","'")):vals.append(t[t.index("'")+1:-1].replace("''","'"))
                else:vals.append(t)
            parsed[current].append(tuple(vals))
    for name,fields,rows in [('RawCustomer',cfields,c),('RawAccount',afields,a),('ReferenceCustomer',rf,r)]:
        expected=[tuple(x[f] for f in fields) for x in rows]
        def canon(row):
            assert len(row)==len(fields)
            return tuple(Decimal(v) if name=='ReferenceCustomer' and f in ('Balance','EstimatedSalary') else v for f,v in zip(fields,row))
        assert Counter(map(canon,parsed[name]))==Counter(map(canon,expected)),name
    def group(d):
        age=int(d['Age']); return '18-29' if age<30 else '30-39' if age<40 else '40-49' if age<50 else '50-59' if age<60 else '60+'
    def activity(d):return 'Active' if d['IsActiveMember']=='1' else 'Inactive'
    groups={'Overall':lambda d:'All customers','Country':lambda d:d['Geography'],'Age group':group,'Activity':activity,'Products':lambda d:d['NumOfProducts'],'Country / activity':lambda d:d['Geography']+' / '+activity(d)}
    results=[]
    for dim,fn in groups.items():
        g=defaultdict(list)
        for d in clean:g[fn(d)].append(d)
        for label,rows in sorted(g.items()):
            n=len(rows);ch=sum(int(d['Exited']) for d in rows);rate=(Decimal(100)*ch/n).quantize(Decimal('.01'),rounding=ROUND_HALF_UP)
            results.append(dict(dimension=dim,segment=label,customers=n,churned=ch,retained=n-ch,churn_rate_percent=str(rate)))
    assert results[0]['churned']==2037 and results[0]['churn_rate_percent']=='20.37'
    balances={ 'churned_customer_balance':str(sum(number(d['Balance']) for d in clean if d['Exited']=='1').quantize(Decimal('.01'))),'total_customer_balance':str(sum(number(d['Balance']) for d in clean).quantize(Decimal('.01')))}
    assert balances=={'churned_customer_balance':'185588094.63','total_customer_balance':'764858892.88'}
    pbix=ROOT/'power-bi/Bank_Customer_Churn_Analysis.pbix'
    with zipfile.ZipFile(pbix) as z:
        assert z.testzip() is None and 'DataModel' in z.namelist()
        pages=[json.loads(z.read(n)) for n in z.namelist() if n.endswith('/page.json')]
        visuals=[json.loads(z.read(n)) for n in z.namelist() if n.endswith('/visual.json')]
        types=Counter(v['visual']['visualType'] for v in visuals); measures=set()
        def walk(o):
            if isinstance(o,dict):
                for k,v in o.items():
                    if k=='Measure':measures.add(v['Property'])
                    walk(v)
            elif isinstance(o,list):
                for v in o:walk(v)
        for v in visuals:walk(v)
        assert len(pages)==1 and len(visuals)==14
        assert types=={'cardVisual':4,'clusteredColumnChart':2,'clusteredBarChart':1,'donutChart':1,'slicer':3,'textbox':3}
    summary={'status':'PASS (offline checks only)','source_rows':{'customer':len(c),'account':len(a),'reference':len(r)},'audit':audit,'reconciled_field_values':len(clean)*len(rf),'embedded_sql_rows_matched':sum(map(len,parsed.values())),'balances':balances,'pbix':{'page':pages[0]['displayName'],'visual_types':dict(types),'referenced_measures':sorted(measures),'sha256':hashlib.sha256(pbix.read_bytes()).hexdigest()},'limitations':'No live SQL execution, DAX expression extraction or Power BI refresh/render test.'}
    return results,summary
if __name__=='__main__':
    rows,summary=check()
    with (ROOT/'results/segment-results.csv').open('w',encoding='utf-8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
    (ROOT/'results/validation-results.json').write_text(json.dumps(summary,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(summary,indent=2))
