import argparse
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(); p.add_argument('--engines',type=int,choices=range(1,5),default=2); a=p.parse_args()
    from cocotb_tools.runner import get_runner,get_results
    here=Path(__file__).resolve().parent
    build=here.parent/'reports'/'simulation'/'integrated_core'/f'{a.engines}eng'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    runner=get_runner('icarus')
    runner.build(sources=sorted((here.parent/'src').glob('aalu_*.v')),hdl_toplevel='aalu_core',parameters={'NUM_ENGINES':a.engines},build_dir=build,always=True,timescale=('1ns','1ps'))
    result=runner.test(hdl_toplevel='aalu_core',test_module='test_integrated_core',test_dir=here,build_dir=build,results_xml=str(build/'results.xml'))
    total,failed=get_results(result)
    if not total or failed: raise SystemExit(f'{failed}/{total} failed')
    print(f'PASS: {total} tests, {a.engines} engines')
if __name__=='__main__': main()
