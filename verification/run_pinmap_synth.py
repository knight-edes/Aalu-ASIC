"""Generic synthesis and structural checks with source hashes."""
import argparse,hashlib,shutil,subprocess
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--target',choices=['adapter','mux','core'],default='adapter')
    p.add_argument('--engines',type=int,choices=range(1,5),default=2)
    a=p.parse_args()
    if not shutil.which('yosys'): p.error('yosys not on PATH')
    here=Path(__file__).resolve().parent; root=here.parent; src=root/'src'
    top={'adapter':'aalu_pinmap','mux':'pinmap_mux_top','core':'pinmap_core_top'}[a.target]
    sources=[src/'aalu_pinmap.v']
    if a.target=='mux': sources+=[src/'aalu_pinmux.v',here/'pinmap_mux_top.v']
    if a.target=='core': sources=sorted(src.glob('aalu_*.v'))+[here/'pinmap_core_top.v']
    out=root/'reports'/'synthesis'/'pinmap'/a.target/f'{a.engines}eng'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    out.mkdir(parents=True)
    rel=[x.relative_to(root).as_posix() for x in sources]
    (out/'hashes.txt').write_text('\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+[Path(__file__)])+'\n')
    script='read_verilog '+' '.join(rel)+'\n'
    if a.target!='adapter': script+=f'chparam -set NUM_ENGINES {a.engines} {top}\n'
    script+=f'hierarchy -check -top {top}\nsynth -top {top} -flatten\ncheck -assert\nstat\n'
    (out/'script.ys').write_text(script)
    with (out/'synthesis.log').open('w') as log:
        rc=subprocess.call(['yosys','-s',str(out/'script.ys')],cwd=root,stdout=log,stderr=subprocess.STDOUT)
    (out/'summary.txt').write_text(f'{"PASS" if rc==0 else "ERROR"} (exit {rc})\n')
    print(out,flush=True)
    return rc
if __name__=='__main__': raise SystemExit(main())
