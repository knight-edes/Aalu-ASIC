import os, random
import cocotb
from cocotb.triggers import Timer
from model import FIFO, Divider, Edge, Toolkit

SPECS={
'fifo':(FIFO,dict(rst=1,flush=1,push=1,pop=1,wdata=16)),
'clkdiv':(Divider,dict(rst=1,en=1,restart=1,div_restart=1,div_int=16,div_frac=8)),
'edge':(Edge,dict(rst=1,pin=1,period_mode=1,read_stamp=1,mode=2)),
 'toolkit':(Toolkit,dict(rst=1,crc_init=16,crc_poly=16,crc_len_m1=4,crc_align=1,line_mode=2,stuff_limit=3,stuff_mode=1,stuff_pol=1,raw_bit=1,data_bit=1,encode_bit=1,crc_n=16,crc_en_n=1,stuff_en_n=1,line_en_n=1,run_n=4,last_n=1,err_n=1,line_n=1))}

@cocotb.test()
async def lockstep(dut):
    name=dut._name.removeprefix('aalu_'); cls,widths=SPECS[name]; model=cls(); seed=int(os.getenv('AALU_SEED','42')); rng=random.Random(seed)
    def expected(p):
        return model.outputs(p['en']) if name=='clkdiv' else model.outputs(**p) if name=='toolkit' else model.outputs()
    def check(p,cycle,phase):
        for k,v in expected(p).items():
            actual=int(getattr(dut,k).value)
            assert actual==v, f'{name} seed={seed} cycle={cycle} {phase} {k}: expected {v}, got {actual}; inputs={p}'
    for cycle in range(int(os.getenv('AALU_CYCLES','5000'))):
        p={k:rng.randrange(1<<w) for k,w in widths.items()}; p['rst']=int(cycle==0 or rng.randrange(200)==0)
        if name=='fifo':
            p['flush']=int(rng.randrange(100)==0)
            if 1<=cycle<=12: p.update(push=int(cycle<=6),pop=int(cycle>6),flush=0,rst=0,wdata=cycle)
        if name=='clkdiv':
            p.update(div_int=rng.choice([0,1,2,3,7,65535]),restart=int(rng.randrange(30)==0),div_restart=int(rng.randrange(30)==0))
            if cycle<100: p.update(div_int=3,div_frac=128,en=1,restart=0,div_restart=0,rst=int(cycle==0))
        dut.clk.value=0
        for k,v in p.items(): getattr(dut,k).value=v
        await Timer(5,unit='ns')
        if cycle: check(p,cycle,'pre')
        model.step(**p); dut.clk.value=1
        await Timer(5,unit='ns'); check(p,cycle,'post')
