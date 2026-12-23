"""Preflight against the frozen wrapper archive. Hashes normalize CRLF to LF."""
from pathlib import Path
import hashlib, json, re, sys
import yaml

ROOT = Path(__file__).resolve().parents[1]
def read(p): return (ROOT / p).read_bytes()
def require(ok, msg):
    if not ok: raise ValueError(msg)
def main():
    manifest = dict((p, h) for h,p in (line.split() for line in read('physical/rtl.sha256').decode().splitlines()))
    require(len(manifest)==13, 'Expected 13 frozen sources')
    actual = {p.relative_to(ROOT).as_posix() for p in (ROOT/'src').glob('*.v')}
    require(actual==set(manifest), f'Unexpected RTL file set: {actual ^ set(manifest)}')
    for p,h in manifest.items():
        require(hashlib.sha256(read(p).replace(b'\r\n',b'\n')).hexdigest()==h, f'RTL differs: {p}')
    info = yaml.safe_load(read('info.yaml'))
    ref = yaml.safe_load(read('physical/info.reference.yaml'))
    project = info['project']
    for key in ('language','clock_hz','tiles','top_module'):
        require(project[key]==ref['project'][key], f'Unexpected project.{key}')
    require(info['yaml_version']==6, 'Wrong yaml version')
    require(info['pinout']==ref['pinout'], 'Pinout differs from archived specification')
    require(sorted('src/'+p for p in project['source_files'])==sorted(manifest), 'Source list mismatch')
    make = read('test/Makefile').decode()
    require(sorted('src/'+p for p in re.search(r'^PROJECT_SOURCES\s*:?=\s*(.*)$', make, re.M).group(1).split())==sorted(manifest), 'Makefile source list mismatch')
    config=json.loads(read('src/config.json'))
    require(config['CLOCK_PORT']=='clk' and abs(config['CLOCK_PERIOD']-1e9/project['clock_hz'])<1e-6, 'Clock mismatch')
    require(config['RUN_LINTER']==1 and config['RUN_CTS']==1, 'Lint/CTS must remain enabled')
    require('PNR_SDC_FILE' not in config and 'SIGNOFF_SDC_FILE' not in config, 'Custom SDC requires review')
    for p in ('docs/info.md','test/tb.v','test/test_gate.py','verification/test_tt_wrapper.py','verification/isa.py','verification/pinmap_model.py','.github/workflows/gds.yaml','.github/workflows/test.yaml'):
        require((ROOT/p).is_file(), f'Missing {p}')
    if not (ROOT/'LICENSE').is_file():
        print('WARNING: LICENSE not found; choose/confirm an open-source license before submission.')
    print('PASS: 13 frozen RTL hashes, pinout, clock, metadata and file lists')
if __name__=='__main__':
    try: main()
    except (ValueError, KeyError, OSError, AttributeError) as e:
        print(f'FAIL: {e}',file=sys.stderr); sys.exit(1)
