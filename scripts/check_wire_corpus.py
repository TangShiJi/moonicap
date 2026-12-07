"""Check independently specified raw wire fixtures, not encoder roundtrips."""
import argparse
import json
from pathlib import Path
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument('--cli', required=True)
parser.add_argument('--report', default='_build/wire-acceptance.json')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
cli = str(Path(args.cli).resolve())
results = []
for case in json.loads((root/'fixtures/wire-acceptance.json').read_text(encoding='utf-8')):
    run = subprocess.run([cli,'decode',case['base64']],capture_output=True,timeout=10)
    output = run.stdout.decode(errors='replace')
    fields = dict(line.split('=',1) for line in output.splitlines() if '=' in line)
    passed = run.returncode == case['exit']
    for key in ['status','body','method']:
        if key in case:
            passed &= fields.get(key) == str(case[key])
    results.append({**case,'actual_exit':run.returncode,'passed':passed,'output':output})
report = {'cases':len(results),'failures':sum(not row['passed'] for row in results),'results':results}
path=Path(args.report).resolve()
path.parent.mkdir(parents=True,exist_ok=True)
path.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:v for k,v in report.items() if k!='results'}))
raise SystemExit(bool(report['failures']))
