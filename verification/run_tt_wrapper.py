"""Run production-wrapper simulation or generic synthesis, recording hashes."""
import argparse, hashlib, os, shutil, subprocess
from datetime import datetime
from pathlib import Path

def main():
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('--seed',type=int,default=42); p.add_argument('--synth',action='store_true'); a=p.parse_args()
    root=Path(__file__).resolve().parents[1]; here=root/'verification'; top='tt_um_aalu'
    sources=sorted((root/'src').glob('aalu_*.v'))+[root/'src'/f'{top}.v']
    extra=[Path(__file__)]+([] if a.synth else [here/'test_tt_wrapper.py',here/'isa.py',here/'pinmap_model.py'])
    out=root/'reports'/('synthesis' if a.synth else 'simulation')/'tt_wrapper'/datetime.now().strftime('%Y%m%d_%H%M%S_%f'); out.mkdir(parents=True)
    (out/'configuration.txt').write_text(str(vars(a))+'\n')
    (out/'hashes.txt').write_text('\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+extra)+'\n')
    print(out,flush=True)
    if a.synth:
        if not shutil.which('yosys'): p.error('yosys not on PATH')
        script='read_verilog '+' '.join(x.relative_to(root).as_posix() for x in sources)+f'\nhierarchy -check -top {top}\nsynth -top {top} -flatten\ncheck -assert\nstat\n'
        (out/'script.ys').write_text(script)
        with (out/'synthesis.log').open('w') as log: rc=subprocess.call(['yosys','-s',str(out/'script.ys')],cwd=root,stdout=log,stderr=subprocess.STDOUT)
        (out/'summary.txt').write_text(f'{"PASS" if rc==0 else "ERROR"} (exit {rc})\n'); return rc
    from cocotb_tools.runner import get_runner,get_results
    os.environ['TT_SEED']=str(a.seed)
    r=get_runner('icarus'); r.build(sources=sources,hdl_toplevel=top,build_dir=out,always=True,timescale=('1ns','1ps'))
    result=r.test(hdl_toplevel=top,test_module='test_tt_wrapper',test_dir=here,build_dir=out,results_xml=str(out/'results.xml'))
    total,failed=get_results(result); print(f'{total} tests, {failed} failures')
    return int(total!=3 or failed!=0)
if __name__=='__main__': raise SystemExit(main())
