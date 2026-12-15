import json, os
from pathlib import Path
import cocotb
from engine_model import Engine, inputs
from test_engine import cycle
from isa_cases import cases
from isa import decode

@cocotb.test()
async def directed_isa(dut):
    hits={}; opcodes=set(); index=0
    for name,program,cfg,checks in cases():
        m=Engine(); mem=(program+[0]*64)[:64]
        await cycle(dut,m,inputs(**cfg,rst=1),mem,0)
        for j,(word,expected) in enumerate(zip(program,checks)):
            p=inputs(**cfg)
            if name.startswith('irq_'):
                _,a,b,_=decode(word)
                # Sample actual combinational IRQ before advancing the clock.
                # cycle() independently compares the RTL strobes to the model.
                assert m.evaluate(p)[0]['irq_clr' if a&2 else 'irq_set']==1<<b
            await cycle(dut,m,p,mem,j+1)
            for signal,value in expected.items():
                actual=int(getattr(dut,signal).value)
                assert actual==value, f'{name} instruction {j}: {signal} expected {value}, got {actual}'
            opcodes.add(decode(word)[0].name)
        hits[name]=1; index+=1
    path=Path(os.environ['AALU_COVERAGE_FILE']); path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(dict(passed_cases=index,planned_cases=len(list(cases())),opcode_classes=sorted(opcodes),case_hits=hits),indent=2))
