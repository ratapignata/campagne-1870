from pathlib import Path
import subprocess,os,concurrent.futures,json,time,sys
w=Path('REPLACE_WITH_RESULTS_PATH');p=Path('REPLACE_WITH_PROJECT_PATH')
cases=[('v76','sector',20,918536,style) for style in [0,1]] + [('v76','full_t8',8,918536,0)]
def run(case):
 pol,kind,last,seed,style=case;name=f'{kind}_{style}_{pol}';folder=w/name;folder.mkdir(exist_ok=True)
 env=dict(os.environ,XDG_CONFIG_HOME='REPLACE_WITH_GODOT_CONFIG_PATH',XDG_DATA_HOME=str(folder/'data'),XDG_CACHE_HOME=str(folder/'cache'))
 with (folder/'log.txt').open('w') as log:
  x=subprocess.run(['REPLACE_WITH_GODOT451_PATH','--headless','--path',str(p),'--script','res://tests/v43/simulate_v76.gd','--',pol,kind,str(folder/'report.json'),str(last),str(seed),str(style)],env=env,stdout=log,stderr=subprocess.STDOUT,timeout=7200)
 report=json.loads((folder/'report.json').read_text());print(name,'PASS' if x.returncode==0 and report.get('complete') and not report.get('failures') else 'FAIL',report.get('elapsed_ms'),flush=True)
 return {'case':case,'exit':x.returncode,'complete':report.get('complete'),'checks':report.get('checks'),'failures':report.get('failures')}
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as ex:results=list(ex.map(run,cases))
(w/('release_candidate_runs.json')).write_text(json.dumps(results,indent=2))
assert all(r['exit']==0 and r['complete'] and r['failures']==0 for r in results)
