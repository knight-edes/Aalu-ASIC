import os,json
from pathlib import Path
import cocotb
from cocotb.triggers import Timer
from engine_model import Engine,inputs
from closure_cases import cases
from test_engine import cycle

@cocotb.test()
async def closure(dut):
    eid=int(os.environ['AALU_ENGINE_ID']); planned=list(cases()); hits=[]
    path=Path(os.environ['AALU_COVERAGE_FILE']).with_name('closure_coverage.json')
    try:
        for name,program,cfg,steps in planned:
            m=Engine(engine_id=eid); mem=(program+[0]*64)[:64]
            await cycle(dut,m,inputs(**cfg,rst=1),mem,0)
            for j,(over,checks,extra) in enumerate(steps,1):
                p=inputs(**(cfg|over))
                if 'relative' in extra:
                    k,idx=extra['relative']; expected=1<<((idx&4)|(((idx&3)+eid)&3))
                    dut.clk.value=0
                    for key,v in p.items(): getattr(dut,key).value=v
                    await Timer(2,unit='ns')
                    assert int(getattr(dut,k).value)==expected,(name,eid,k,expected)
                await cycle(dut,m,p,mem,j)
                for k,v in checks.items(): assert int(getattr(dut,k).value)==v,(name,j,k,v)
                if 'tstat_mask' in extra:
                    mask,v=extra['tstat_mask']; assert int(dut.tstat.value)&mask==v,(name,j,mask,v)
            hits.append(name)
    finally:
        path.write_text(json.dumps(dict(engine_id=eid,planned=len(planned),passed=len(hits),hits=hits,missing=[x[0] for x in planned if x[0] not in hits]),indent=2))
