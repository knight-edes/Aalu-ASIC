"""Run from any directory; requires Python 3, SBY, Yosys and Boolector on PATH."""
import argparse, pathlib, shutil, subprocess, sys, hashlib
root=pathlib.Path(__file__).resolve().parent.parent
ap=argparse.ArgumentParser(); ap.add_argument('--mode',choices=['bmc','prove','cover'],default='bmc'); ap.add_argument('--depth',type=int,default=24); ap.add_argument('--module',default='all',choices=['all','fifo','clkdiv','edge','toolkit','engine']); ap.add_argument('--solver',default='boolector'); a=ap.parse_args()
if a.depth<2: ap.error('depth must be >=2')
if not shutil.which('sby'): sys.exit('sby not on PATH; activate OSS CAD Suite or use WSL')
names=['fifo','clkdiv','edge','toolkit','engine']; out=root/'reports'/'formal'/a.mode; out.mkdir(parents=True,exist_ok=True)
# Fresh staged copies; production RTL is never edited.
stage=out/'staged'; stage.mkdir(exist_ok=True)
for n in names:
 name='aalu_'+n; src=root/'src'/(name+'.v'); data=src.read_bytes(); s=data.decode(); pos=s.rfind('endmodule'); assert pos>=0
 (stage/(name+'.v')).write_text(s[:pos]+'\n`ifdef FORMAL\n'+(root/'formal'/(name+'.vh')).read_text()+'`endif\n'+s[pos:]); print(name,hashlib.sha256(data).hexdigest())
results=[]
for n in names if a.module=='all' else [a.module]:
 top='aalu_'+n; files=['aalu_'+x+'.v' for x in names] if n=='engine' else [top+'.v']
 # Engine proof includes child assertions, but initial reset assumptions are identical.
 cfg=stage/(top+'.sby'); cfg.write_text(f'[options]\nmode {a.mode}\ndepth {a.depth}\n\n[engines]\nsmtbmc {a.solver}\n\n[script]\nread_verilog -formal -sv '+ ' '.join(files)+f'\nprep -top {top}\n\n[files]\n'+'\n'.join(files)+'\n')
 work=out/top
 with (out/(top+'.log')).open('w') as log:
  rc=subprocess.call(['sby','-f','-d',str(work),cfg.name],cwd=stage,stdout=log,stderr=subprocess.STDOUT)
 status=(work/'status').read_text().strip() if (work/'status').exists() else 'ERROR'; results.append(f'{top}: {status} (exit {rc})'); print(results[-1])
(out/'summary.txt').write_text('\n'.join(results)+'\n'); sys.exit(0 if all(': PASS' in x for x in results) else 1)
