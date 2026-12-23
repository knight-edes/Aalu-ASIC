"""Run isolated adapter, composed pinmux or real core, with fresh reports."""
import argparse, hashlib, os
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--target',choices=['adapter','mux','core'],default='adapter')
    p.add_argument('--engines',type=int,choices=range(1,5),default=2)
    p.add_argument('--seed',type=int,default=42)
    a=p.parse_args()
    from cocotb_tools.runner import get_runner,get_results
    here=Path(__file__).resolve().parent; root=here.parent; src=root/'src'
    top={'adapter':'aalu_pinmap','mux':'pinmap_mux_top','core':'pinmap_core_top'}[a.target]
    sources=[src/'aalu_pinmap.v']
    if a.target=='mux': sources+=[src/'aalu_pinmux.v',here/'pinmap_mux_top.v']
    if a.target=='core': sources=sorted(src.glob('aalu_*.v'))+[here/'pinmap_core_top.v']
    test='test_pinmap_'+a.target
    dependencies=[here/(test+'.py'),here/'pinmap_model.py',Path(__file__)]
    if a.target=='core': dependencies+=[here/'test_integrated_core.py']
    out=root/'reports'/'simulation'/'pinmap'/a.target/f'{a.engines}eng'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    out.mkdir(parents=True)
    (out/'configuration.txt').write_text(str(vars(a))+'\n'+'\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+dependencies)+'\n')
    os.environ['PINMAP_SEED']=str(a.seed); os.environ['PINMAP_ENGINES']=str(a.engines)
    runner=get_runner('icarus')
    runner.build(sources=sources,hdl_toplevel=top,parameters={} if a.target=='adapter' else {'NUM_ENGINES':a.engines},build_dir=out,always=True,timescale=('1ns','1ps'))
    result=runner.test(hdl_toplevel=top,test_module=test,test_dir=here,build_dir=out,results_xml=str(out/'results.xml'))
    total,failed=get_results(result)
    expected=3 if a.target=='core' else 1
    # Also reject skipped tests and unexpected test discovery.
    import xml.etree.ElementTree as ET
    cases=list(ET.parse(result).iter('testcase'))
    if total!=expected or failed or len(cases)!=expected or any(c.find('skipped') is not None or c.find('error') is not None or c.find('failure') is not None for c in cases):
        raise SystemExit(f'FAIL: {failed}/{total}; expected {expected} unskipped tests')
    print(f'PASS: {total} tests; {out}')
if __name__=='__main__': main()
