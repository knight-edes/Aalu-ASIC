from engine_model import Engine, inputs
from isa import encode, decode, Opcode as O
for w in range(65536): assert encode(*decode(w))==w
m=Engine(); mem=[encode(O.JMP)]*64; mem[:6]=[encode(O.SET,1,7),encode(O.SET,2,3),encode(O.MOV,7,1),encode(O.OUT,0,3),encode(O.IN,2,4),encode(O.PUSH_PULL)]
m.step(inputs(rst=1),mem)
for i in range(6): m.step(inputs(out_shiftdir=1),mem)
assert m.s['x']==7 and m.s['y']==3 and m.s['pins_out']==7 and m.rx.outputs()['rdata']==3
import random
from engine_model import WIDTHS
r=random.Random(42)
for i in range(10000):
    p={k:r.randrange(1<<w) for k,w in WIDTHS.items()}; p.update(rst=int(i%250==0),restart=0,flush=0,clkdiv_int=1); mem=[r.randrange(65536) for _ in mem]; m.step(p,mem)
    assert 0<=m.s['pc']<32 and 0<=m.s['isr_cnt']<=16 and 0<=m.s['osr_cnt']<=16
print('Engine model self-tests PASS')
