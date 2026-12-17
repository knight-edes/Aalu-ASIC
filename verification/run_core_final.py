import argparse
import os
import hashlib
import json
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(); p.add_argument('--engines',type=int,choices=range(1,5),default=2); p.add_argument('--seed',type=int,default=42); p.add_argument('--cycles',type=int,default=100000); a=p.parse_args(); assert a.cycles>0
    from cocotb_tools.runner import get_runner,get_results
    here=Path(__file__).resolve().parent
    build=here.parent/'reports'/'simulation'/'core_final'/f'{a.engines}eng'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    build.mkdir(parents=True,exist_ok=True)
    files=sorted((here.parent/'src').glob('aalu_*.v'))+[here/x for x in ('test_core_final.py','test_integrated_core.py','register_spec.py','engine_model.py','model.py','isa.py')]+[Path(__file__)]
    (build/'configuration.json').write_text(json.dumps({'engines':a.engines,'seed':a.seed,'cycles':a.cycles,'sha256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in files}},indent=2))
    runner=get_runner('icarus')
    runner.build(sources=sorted((here.parent/'src').glob('aalu_*.v')),hdl_toplevel='aalu_core',parameters={'NUM_ENGINES':a.engines},build_dir=build,always=True,timescale=('1ns','1ps'))
    result=runner.test(hdl_toplevel='aalu_core',test_module='test_core_final',extra_env={'AALU_SEED':str(a.seed),'AALU_CYCLES':str(a.cycles)},test_dir=here,build_dir=build,results_xml=str(build/'results.xml'))
    total,failed=get_results(result)
    if not total or failed: raise SystemExit(f'{failed}/{total} failed')
    print(f'PASS: {total} tests, {a.engines} engines')
if __name__=='__main__': main()
