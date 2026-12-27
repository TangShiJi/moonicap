"""TCP host; all ICAP state transitions and emitted bytes come from ClientSession.

The small test transcript is replayed in a CLI subprocess after each socket read.
This is a bounded test adapter, not a production large-file transport.
"""
import argparse
import base64
import json
import socket
import subprocess
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument('--cli', required=True)
p.add_argument('--host', default='127.0.0.1')
p.add_argument('--port', type=int, default=1344)
p.add_argument('--service', default='echo')
a = p.parse_args()
cli = str(Path(a.cli).resolve())
uri = f'icap://{a.host}:{a.port}/{a.service}'
body = bytes(range(256))*4 + b'\0\xff\r\nend'


def b64(data):
    return base64.b64encode(data).decode()


def step(method, preview, received):
    r = subprocess.run([cli,'transaction',method,uri,b64(body),str(preview) if preview is not None else '-',b64(received)],capture_output=True,timeout=10)
    assert r.returncode == 0, (r.stdout, r.stderr)
    return dict(line.split('=',1) for line in r.stdout.decode().splitlines())


results = []
for method in ['REQMOD','RESPMOD']:
    for preview in [None, 0, 3, len(body)]:
        received = b''
        sends = 0
        state = step(method, preview, received)
        with socket.create_connection((a.host,a.port),timeout=5) as conn:
            conn.sendall(base64.b64decode(state['initial'],validate=True))
            for _ in range(256):
                data = conn.recv(4096)
                assert data, 'truncated TCP response'
                received += data
                state = step(method, preview, received)
                if 'send' in state and sends == 0:
                    conn.sendall(base64.b64decode(state['send'],validate=True))
                    sends += 1
                if 'result' in state:
                    assert state['result'] in ['unchanged','adapted'], state
                    if state['result'] == 'adapted':
                        assert base64.b64decode(state['body'],validate=True) == body
                    break
            else:
                raise AssertionError('receive budget exceeded')
        results.append({'method':method,'preview':preview,'result':state['result'],'continuations':sends,'binary_bytes':len(body)})
Path('_build/cicap-session-interop.json').write_text(json.dumps({'cases':len(results),'results':results},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'session_cases':len(results),'passed':len(results)}))
