import argparse, os, hashlib
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(); p.add_argument('--integrated',action='store_true'); p.add_argument('--engines',type=int,choices=range(1,5),default=2); p.add_argument('--seed',type=int,default=42); a=p.parse_args()
    from cocotb_tools.runner import get_runner,get_results
    here=Path(__file__).resolve().parent; root=here.parent
    top='spi_core_top' if a.integrated else 'aalu_spi'
    sources=sorted((root/'src').glob('aalu_*.v'))+[here/'spi_core_top.v'] if a.integrated else [root/'src/aalu_spi.v']
    out=root/'reports/simulation/spi_final'/top/f'{a.engines}eng'/datetime.now().strftime('%Y%m%d_%H%M%S_%f'); out.mkdir(parents=True)
    test='test_spi_integrated_final' if a.integrated else 'test_spi_final'
    (out/'configuration.txt').write_text(str(vars(a))+'\n'+'\n'.join(f'{x.name} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+[here/'spi_master.py',here/'test_spi.py',here/'test_spi_final.py',here/'test_spi_integrated_final.py',Path(__file__)]))
    os.environ['SPI_SEED']=str(a.seed); os.environ['SPI_ENGINES']=str(a.engines)
    runner=get_runner('icarus'); runner.build(sources=sources,hdl_toplevel=top,parameters={'NUM_ENGINES':a.engines} if a.integrated else {},build_dir=out,always=True,timescale=('1ns','1ps'))
    result=runner.test(hdl_toplevel=top,test_module=test,test_dir=here,build_dir=out,results_xml=str(out/'results.xml'))
    total,failed=get_results(result)
    if not total or failed: raise SystemExit(f'{failed}/{total} failed')
    print(f'PASS: {total} tests')
if __name__=='__main__': main()
