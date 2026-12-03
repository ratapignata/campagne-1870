from pathlib import Path
import subprocess,os,json,sys,concurrent.futures,time,re
r=Path('REPLACE_WITH_PROJECT_PATH');w=Path('REPLACE_WITH_RESULTS_PATH')/sys.argv[1];w.mkdir(parents=True,exist_ok=True)
tests=[x['test'] for x in json.loads((r/'tests/results/0843_15/regression.json').read_text())]+['v43/test_v4316','graphics/test_availability10','graphics/test_previous_save','graphics/test_contract','graphics/test_header09','graphics/test_hud06','graphics/test_guidance07','graphics/test_feedback12','v43/test_v4317_rules','v43/test_v4317_ai']
tests+=['v43/test_v75_hq','v43/test_v75','v43/test_v70','intro_bd/test_resume_direct','v43/test_v701','v43/test_v702','v43/test_v703','v43/test_v704','v43/test_v705']
tests += ['v43/test_v76_normal','v43/test_v76_nieder','v43/test_v76_batteries','v43/test_v76_counters']
tests += ['v43/test_v77_batteries']
if len(sys.argv)>2:tests=sys.argv[2:]
def run(n):
 folder=w/n.replace('/','_');folder.mkdir(parents=True,exist_ok=True);env=dict(os.environ,XDG_CONFIG_HOME='REPLACE_WITH_GODOT_CONFIG_PATH',XDG_DATA_HOME=str(folder/'data'),XDG_CACHE_HOME=str(folder/'cache'))
 start=time.monotonic();p=subprocess.run(['REPLACE_WITH_GODOT451_PATH','--headless','--path',str(r),'--script','res://tests/'+n+'.gd'],env=env,text=True,capture_output=True,timeout=300)
 out=p.stdout+p.stderr;(folder/'log.txt').write_text(out);passed=p.returncode==0 and 'SCRIPT ERROR' not in out and 'FAIL' not in out and 'ERROR:' not in out
 print(n,'PASS' if passed else 'FAIL',out.strip().splitlines()[-1] if out.strip() else '',flush=True)
 return {'test':n,'exit':p.returncode,'passed':passed,'seconds':round(time.monotonic()-start,3),'output':out}
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as ex:rows=list(ex.map(run,tests))
(w/'results.json').write_text(json.dumps(rows,indent=2)+'\n');assert all(x['passed'] for x in rows)
print('ALL PASS',sum(int(re.findall(r'(\d+)/(\d+)',x['output'])[-1][1]) for x in rows),flush=True)
