import argparse, os, sys
from datetime import datetime
from pathlib import Path
from cocotb_tools.runner import get_runner, get_results

def main():
    p=argparse.ArgumentParser(); p.add_argument('--module',choices=['all','fifo','clkdiv','edge','toolkit','engine'],default='all'); p.add_argument('--seed',type=int,default=42); p.add_argument('--cycles',type=int,default=5000); p.add_argument('--isa',action='store_true'); p.add_argument('--advanced',action='store_true'); p.add_argument('--closure',action='store_true'); p.add_argument('--engine-id',type=int,choices=range(4),default=0); a=p.parse_args()
    if sum((a.isa,a.advanced,a.closure))>1: p.error('choose one suite')
    if (a.isa or a.advanced or a.closure) and a.module!='engine': p.error('--isa requires --module engine')
    if a.engine_id and not a.closure: p.error('nonzero engine ID requires --closure')
    os.environ['AALU_ENGINE_ID']=str(a.engine_id)
    stamp=datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    if a.cycles<1: p.error('cycles must be positive')
    here=Path(__file__).resolve().parent; root=here.parent
    sys.path.insert(0,str(here))
    os.environ['AALU_SEED']=str(a.seed); os.environ['AALU_CYCLES']=str(a.cycles)
    for name in ['fifo','clkdiv','edge','toolkit','engine'] if a.module=='all' else [a.module]:
        top='aalu_'+name; build=root/'reports'/'simulation'/name/f'seed_{a.seed}_cycles_{a.cycles}_id{a.engine_id}_{stamp}'; runner=get_runner('icarus')
        runner.build(
            sources=sorted((root / 'src').glob('aalu_*.v')) if name=='engine' else [root / 'src' / f'{top}.v'],
            hdl_toplevel=top,
            build_dir=build,
            always=True,
            parameters={'ENGINE_ID':a.engine_id} if name=='engine' else {},
            timescale=("1ns", "1ps"),
            )
        os.environ['AALU_COVERAGE_FILE']=str(build/'isa_coverage.json')
        result=runner.test(hdl_toplevel=top,test_module=('test_closure' if a.closure else 'test_advanced' if a.advanced else 'test_isa' if a.isa else 'test_engine') if name=='engine' else 'test_modules',test_dir=here,build_dir=build,results_xml=str(build/'results.xml'))
        total,failed=get_results(result)
        if not total or failed: raise SystemExit(f'{top}: {failed}/{total} failed')
        print(f'{top}: PASS ({total} tests)')
if __name__=='__main__': main()
