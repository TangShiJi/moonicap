"""Black-box CLI contracts, including actual ClientSession transitions."""
import argparse
import base64
import json
import subprocess
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument('--cli', required=True)
a = p.parse_args()
cli = str(Path(a.cli).resolve())
checks = []


def call(args, code=0):
    r = subprocess.run([cli] + args, capture_output=True, timeout=10)
    assert r.returncode == code, (args, r.returncode, r.stdout, r.stderr)
    assert b'PanicError' not in r.stderr and b'abort' not in r.stderr
    checks.append({'command': args[0] if args else '(empty)', 'exit': code})
    return r.stdout.decode().strip()


def b64(data):
    return base64.b64encode(data).decode()


for args in [[], ['options', 'bad'], ['preview','REQMOD','icap://a/s','YQ=='],
             ['request','REQMOD','icap://a/s','YQ==','extra'],
             ['preview','REQMOD','icap://a/s','YQ==',''],
             ['request','WRONG','icap://a/s','YQ=='], ['decode','%%%']]:
    call(args, 2)
loose = b'ICAP/1.0 204 No Content\r\nISTag: "v1"\r\n\r\n'
call(['decode', b64(loose)])
call(['decode-required', b64(loose)], 2)
strict = b'ICAP/1.0 204 No Content\r\nISTag: "v1"\r\nEncapsulated: null-body=0\r\n\r\n'
call(['decode-required', b64(strict)])
prefix = ['transaction','REQMOD','icap://a/s',b64(b'abcdef'),'3']
out = call(prefix + [''])
assert 'initial=' in out and 'result=' not in out
cont = b'ICAP/1.0 100 Continue\r\n\r\n'
out = call(prefix + [b64(cont)])
assert 'send='+b64(b'3\r\ndef\r\n0\r\n\r\n') in out
out = call(prefix + [b64(strict)])
assert 'result=unchanged' in out
adapted = b'ICAP/1.0 200 OK\r\nISTag: "v1"\r\nEncapsulated: res-body=0\r\n\r\n6\r\nabcdef\r\n0\r\n\r\n'
out = call(['transaction','RESPMOD','icap://a/s',b64(b'abcdef'),'3',b64(cont+adapted)])
assert 'result=adapted' in out and 'body='+b64(b'abcdef') in out
call(prefix + [b64(cont+strict)], 2)
call(prefix + [b64(cont+cont)], 2)
call(['transaction','REQMOD','icap://a/s',b64(b'a'),'3',b64(cont)], 2)
report = {'checks': len(checks), 'passed': len(checks), 'results': checks}
Path('_build/cli-contract.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'checks':len(checks),'passed':len(checks)}))
