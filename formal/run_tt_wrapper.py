"""Formal safety and reset/reselection reachability on the actual wrapper."""
import argparse, hashlib, shutil, subprocess
from pathlib import Path
from datetime import datetime

def main():
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('--mode',choices=['bmc','cover','prove'],default='prove'); p.add_argument('--depth',type=int,default=20); p.add_argument('--timeout',type=int,default=900); a=p.parse_args()
    if a.depth<4 or a.timeout<1: p.error('depth >=4 and timeout >=1 required')
    for tool in ('sby','yosys'):
        if not shutil.which(tool): p.error(tool+' not on PATH')
    root=Path(__file__).resolve().parents[1]; top='tt_um_aalu'; wrapper=root/'src'/f'{top}.v'; props=root/'formal'/f'{top}.vh'
    sources=sorted((root/'src').glob('aalu_*.v'))+[wrapper]
    out=root/'reports'/'formal'/'tt_wrapper'/a.mode/datetime.now().strftime('%Y%m%d_%H%M%S_%f'); stage=out/'staged'; stage.mkdir(parents=True)
    (out/'hashes.txt').write_text('\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+[props,Path(__file__)])+'\n')
    (out/'configuration.txt').write_text(str(vars(a))+'\n')
    for x in sources:
        s=x.read_text()
        if x==wrapper:
            i=s.rfind('endmodule'); assert i>=0; s=s[:i]+'\n'+props.read_text()+'\n'+s[i:]
        (stage/x.name).write_text(s)
    files=[x.name for x in sources]; depth='' if a.mode=='prove' else f'depth {a.depth}\n'; backend='abc pdr' if a.mode=='prove' else 'smtbmc boolector'
    cfg=f'[options]\nmode {a.mode}\n{depth}timeout {a.timeout}\n\n[engines]\n{backend}\n\n[script]\nread_verilog -formal -sv '+ ' '.join(files)+f'\nprep -top {top} -flatten\nasync2sync\n'+('setundef -anyseq\n' if a.mode=='prove' else '')+'\n[files]\n'+'\n'.join(files)+'\n'
    (stage/'wrapper.sby').write_text(cfg); print(out,flush=True)
    with (out/'run.log').open('w') as log: rc=subprocess.call(['sby','-f','-d',str(out/'work'),'wrapper.sby'],cwd=stage,stdout=log,stderr=subprocess.STDOUT)
    status=out/'work'/'status'; verdict=status.read_text().strip() if status.exists() else 'ERROR'; (out/'summary.txt').write_text(f'{verdict} (exit {rc})\n'); print(verdict)
    return int(rc!=0 or not verdict.startswith('PASS'))
if __name__=='__main__': raise SystemExit(main())
