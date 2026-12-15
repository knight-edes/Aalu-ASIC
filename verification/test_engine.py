import os, random
import cocotb
from cocotb.triggers import Timer
from engine_model import Engine, inputs, WIDTHS
from isa import encode, Opcode as O

async def cycle(dut,m,p,mem,i):
    dut.clk.value=0
    for k,v in p.items(): getattr(dut,k).value=v
    dut.imem_rdata.value=0
    await Timer(2,unit='ns')
    expected=m.evaluate(p)[0]
    if i:
        for k,v in expected.items():
            assert int(getattr(dut,k).value)==v, f'cycle {i} pre {k}: expected {v}, actual {getattr(dut,k).value}; state={m.s}; inputs={p}'
    dut.imem_rdata.value=mem[expected['fetch_addr']]
    await Timer(3,unit='ns')
    m.step(p,mem); dut.clk.value=1
    await Timer(5,unit='ns')
    for k,v in dict(m.evaluate(p)[0],**{k:v for k,v in m.s.items() if k not in ('pins_out','pins_oe')}).items():
        assert int(getattr(dut,k).value)==v, f'cycle {i} post {k}: expected {v}, actual {getattr(dut,k).value}; state={m.s}; inputs={p}'

@cocotb.test()
async def directed(dut):
    m=Engine(); mem=[encode(O.JMP,0,0)]*64
    program=[encode(O.SET,1,7),encode(O.SET,2,3),encode(O.MOV,7,1),encode(O.OUT,0,3),encode(O.IN,2,4),encode(O.PUSH_PULL,0),encode(O.PUSH_PULL,4),encode(O.IRQ,0,2),encode(O.WAIT,4,0),encode(O.JMP,0,0)]
    mem[:len(program)]=program
    for i in range(40):
        p=inputs(rst=int(i==0),gpio_in=int(i>=12),tx_push=int(i==1),tx_wdata=0x1234,out_shiftdir=1)
        await cycle(dut,m,p,mem,i)
        if i==1: assert m.s['x']==7
        if i==2: assert m.s['y']==3
        if i==4: assert m.s['pins_out']==7
        if i==6: assert m.rx.outputs()['rdata']==3

@cocotb.test()
async def random_lockstep(dut):
    seed=int(os.getenv('AALU_SEED','42')); rng=random.Random(seed); m=Engine(); mem=[0]*64
    for i in range(int(os.getenv('AALU_CYCLES','5000'))):
        if i%64==0: mem[:]=[rng.randrange(65536) for _ in mem]
        p={k:rng.randrange(1<<w) for k,w in WIDTHS.items()}; p.update(rst=int(i==0 or rng.randrange(250)==0),restart=int(rng.randrange(100)==0),flush=int(rng.randrange(100)==0),div_restart=int(rng.randrange(100)==0),clkdiv_int=rng.choice([1,1,1,2,3,7]),en=int(rng.randrange(4)!=0),force_valid=int(rng.randrange(4)==0))
        await cycle(dut,m,p,mem,i)
