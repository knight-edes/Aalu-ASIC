import json, os, random
from pathlib import Path
from collections import Counter
import cocotb
from engine_model import Engine, inputs
from isa import decode, encode, Opcode as O
from advanced_cases import cases
from test_engine import cycle

@cocotb.test()
async def advanced_directed(dut):
    planned=list(cases()); hits=[]
    path=Path(os.environ['AALU_COVERAGE_FILE']).with_name('advanced_coverage.json')
    try:
        for name,program,cfg,steps in planned:
            m=Engine(); mem=(program+[0]*64)[:64]
            await cycle(dut,m,inputs(**cfg,rst=1),mem,0)
            for j,(over,checks) in enumerate(steps,1):
                await cycle(dut,m,inputs(**(cfg|over)),mem,j)
                for k,v in checks.items():
                    actual=int(getattr(dut,k).value)
                    assert actual==v,f'{name} cycle {j}: {k}: {actual} != {v}'
            hits.append(name)
    finally:
        path.write_text(json.dumps(dict(planned=len(planned),passed=len(hits),hits=hits,missing=[x[0] for x in planned if x[0] not in hits]),indent=2))

@cocotb.test()
async def sustained_random(dut):
    rng=random.Random(int(os.getenv('AALU_SEED','42'))); counts=Counter(); m=Engine()
    path=Path(os.environ['AALU_COVERAGE_FILE']).with_name('sustained_coverage.json')
    try:
        for i in range(int(os.getenv('AALU_CYCLES','5000'))):
            if i%128==0:
                cfg=dict(clkdiv_int=rng.choice([1,1,2,3]),clkdiv_frac=rng.choice([0,128]),wrap_top=31,autopush=rng.randrange(2),autopull=rng.randrange(2),push_thresh=rng.choice([1,4,8,0]),pull_thresh=rng.choice([1,4,8,0]),in_shiftdir=rng.randrange(2),out_shiftdir=rng.randrange(2),sideset_count=rng.randrange(3),line_mode=rng.randrange(3),stuff_limit=rng.randrange(8),stuff_mode=rng.randrange(2))
                mem=[encode(rng.randrange(8),rng.randrange(8),rng.randrange(32),rng.randrange(4)) for _ in range(64)]
            p=inputs(**cfg,rst=int(i%128==0),win_in=rng.randrange(256),gpio_in=rng.getrandbits(32),irq_flags=rng.randrange(256),tx_push=int(rng.random()<.3),tx_wdata=rng.randrange(65536),rx_pop=int(rng.random()<.3),force_valid=int(rng.random()<.04),force_instr=rng.randrange(65536))
            # Count actual pre-edge RTL execution signals after prior cycle only via model prediction;
            # classify attempts, not completion (PC equality is ambiguous).
            active=not p['rst'] and ((m.div.outputs(p['en'])['tick'] and not m.s['delay_cnt'] and not m.s['refetch']) or (not p['en'] and m.s['exec_pend']))
            op,a,b,_=decode(m.s['ir'])
            await cycle(dut,m,p,mem,i)
            counts['cycles']+=1
            if active: counts[f'attempt:{op.name}:{a}']+=1
            counts[f'rx_level:{len(m.rx.q)}']+=1; counts[f'tx_level:{len(m.tx.q)}']+=1
    finally:
        path.write_text(json.dumps(dict(seed=os.getenv('AALU_SEED','42'),model_predicted_attempts_and_observed_levels=dict(counts)),indent=2))
