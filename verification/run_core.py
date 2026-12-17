import argparse
from datetime import datetime
from pathlib import Path
from cocotb_tools.runner import get_runner, get_results

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--module',choices=['all','imem','irq'],default='all')
    p.add_argument("--engines",type=int,choices=range(1,5),default=2)
    a=p.parse_args()
    here=Path(__file__).resolve().parent
    for name in (['imem','irq'] if a.module=='all' else [a.module]):
        top='aalu_'+name
        build=here.parent/'reports'/'simulation'/name/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
        runner=get_runner('icarus')
        runner.build(sources=[here.parent/'src'/f'{top}.v'],hdl_toplevel=top,build_dir=build,parameters={"NUM_ENGINES":a.engines},always=True,timescale=('1ns','1ps'))
        result=runner.test(hdl_toplevel=top,test_module='test_core_resources',test_dir=here,build_dir=build,results_xml=str(build/'results.xml'))
        total,failed=get_results(result)
        if not total or failed: raise SystemExit(f'{top}: {failed}/{total} failed')
        print(f'{top}: PASS ({total} tests)')
if __name__=='__main__': main()
