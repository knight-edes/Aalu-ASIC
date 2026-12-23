"""Adapter and pinmux composition: BMC, COVER or unbounded ABC PDR."""
import argparse,hashlib,shutil,subprocess
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--target',choices=['adapter','mux'],default='adapter')
    p.add_argument('--engines',type=int,choices=range(1,5),default=2)
    p.add_argument('--mode',choices=['bmc','cover','prove'],default='prove')
    p.add_argument('--depth',type=int,default=12); p.add_argument('--timeout',type=int,default=600)
    a=p.parse_args()
    if a.depth<3 or a.timeout<1: p.error('depth >=3, timeout >=1 required')
    for tool in ('sby','yosys'):
        if not shutil.which(tool): p.error(tool+' not on PATH')
    here=Path(__file__).resolve().parent; root=here.parent
    mux=a.target=='mux'; top='pinmap_mux_top' if mux else 'pinmap_adapter_formal'
    harness=root/'verification'/'pinmap_mux_top.v' if mux else here/'pinmap_adapter_formal.v'
    sources=[root/'src'/'aalu_pinmap.v']+([root/'src'/'aalu_pinmux.v'] if mux else [])+[harness]
    props=[here/'aalu_pinmap.vh']+([here/'pinmap_mux_top.vh'] if mux else [])
    out=root/'reports'/'formal'/'pinmap'/a.target/f'{a.engines}eng'/a.mode/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    stage=out/'staged'; stage.mkdir(parents=True)
    (out/'hashes.txt').write_text('\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+props+[Path(__file__)])+'\n')
    (out/'configuration.txt').write_text(str(vars(a))+'\n')
    for src in sources:
        s=src.read_text()
        if src==harness:
            pos=s.rfind('endmodule'); assert pos>=0
            s=s[:pos]+'\nwire f_map_enable = '+('io_enable && !rst' if mux else 'io_enable')+';\n'+'\n'.join(x.read_text() for x in props)+'\n'+s[pos:]
        (stage/src.name).write_text(s)
    files=[x.name for x in sources]; backend='abc pdr' if a.mode=='prove' else 'smtbmc boolector'
    depth='' if a.mode=='prove' else f'depth {a.depth}\n'
    param=f'chparam -set NUM_ENGINES {a.engines} {top}\n' if mux else ''
    cfg=f'[options]\nmode {a.mode}\n{depth}timeout {a.timeout}\n\n[engines]\n{backend}\n\n[script]\nread_verilog -formal -sv '+ ' '.join(files)+'\n'+param+f'prep -top {top}\n'+('setundef -anyseq\n' if a.mode=='prove' else '')+'\n[files]\n'+'\n'.join(files)+'\n'
    (stage/'pinmap.sby').write_text(cfg)
    print(out,flush=True)
    with (out/'run.log').open('w') as log:
        rc=subprocess.call(['sby','-f','-d',str(out/'work'),'pinmap.sby'],cwd=stage,stdout=log,stderr=subprocess.STDOUT)
    status=out/'work'/'status'; verdict=status.read_text().strip() if status.exists() else 'ERROR'
    (out/'summary.txt').write_text(f'{verdict} (exit {rc})\n')
    print(verdict,flush=True)
    return 0 if rc==0 and verdict.split()[0]=='PASS' else 1
if __name__=='__main__': raise SystemExit(main())
