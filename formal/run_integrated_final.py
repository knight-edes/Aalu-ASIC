"""Full RTL hierarchy, core properties only; unique report per run."""
import argparse, hashlib, shutil, subprocess
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--engines',type=int,choices=range(1,5),default=2)
    p.add_argument('--mode',choices=['bmc','cover','prove'],default='cover')
    p.add_argument('--depth',type=int,default=24)
    p.add_argument('--timeout',type=int,default=900)
    a=p.parse_args()
    if a.depth<2 or a.timeout<1: p.error('invalid depth or timeout')
    for tool in ('sby','yosys'):
        if not shutil.which(tool): p.error(tool+' not on PATH')
    root=Path(__file__).resolve().parent.parent
    out=root/'reports'/'formal'/'integrated_final'/f'{a.engines}eng'/a.mode/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    stage=out/'staged'; stage.mkdir(parents=True)
    props=root/'formal'/'aalu_core_final.vh'
    sources=sorted((root/'src').glob('aalu_*.v'))
    (out/'hashes.txt').write_text('\n'.join(f'{x.name} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+[props,Path(__file__)])+'\n')
    for src in sources:
        s=src.read_text()
        if src.name=='aalu_core.v':
            pos=s.rfind('endmodule'); assert pos>=0
            s=s[:pos]+'\n'+props.read_text()+'\n'+s[pos:]
        (stage/src.name).write_text(s)
    files=[x.name for x in sources]
    backend='abc pdr' if a.mode=='prove' else 'smtbmc boolector'
    depth='' if a.mode=='prove' else f'depth {a.depth}\n'
    cfg=f'[options]\nmode {a.mode}\n{depth}timeout {a.timeout}\n\n[engines]\n{backend}\n\n[script]\nread_verilog -formal -sv '+ ' '.join(files)+f'\nchparam -set NUM_ENGINES {a.engines} aalu_core\nprep -top aalu_core\n'+('setundef -anyseq\n' if a.mode=='prove' else '')+'\n[files]\n'+'\n'.join(files)+'\n'
    (stage/'core.sby').write_text(cfg)
    print(out,flush=True)
    with (out/'run.log').open('w') as log:
        rc=subprocess.call(['sby','-f','-d',str(out/'work'),'core.sby'],cwd=stage,stdout=log,stderr=subprocess.STDOUT)
    status=out/'work'/'status'
    verdict=status.read_text().strip() if status.exists() else 'ERROR'
    (out/'summary.txt').write_text(f'{verdict} (exit {rc})\n')
    print(verdict,flush=True)
    return 0 if rc==0 and verdict.split()[0]=='PASS' else 1
if __name__=='__main__': raise SystemExit(main())
