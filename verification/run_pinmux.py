import argparse
from pathlib import Path
from datetime import datetime
from cocotb_tools.runner import get_runner,get_results

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--engines",type=int,choices=range(1,5),default=2)
    a=p.parse_args()
    here=Path(__file__).resolve().parent
    root=here.parent
    build=root/'reports'/'simulation'/'pinmux'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    runner=get_runner('icarus')
    runner.build(sources=[root/'src'/'aalu_pinmux.v'],hdl_toplevel='aalu_pinmux',build_dir=build,parameters={"NUM_ENGINES":a.engines},always=True,timescale=('1ns','1ps'))
    result=runner.test(hdl_toplevel='aalu_pinmux',test_module='test_pinmux',test_dir=here,build_dir=build,results_xml=str(build/'results.xml'))
    total,failed=get_results(result)
    if not total or failed: raise SystemExit(f'pinmux: {failed}/{total} failed')
    print(f'pinmux: PASS ({total} tests)')
if __name__=='__main__': main()
