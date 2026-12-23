import os,random
import cocotb
from cocotb.triggers import Timer
from pinmap_model import inputs,outputs,pinmux,pack

@cocotb.test()
async def physical_pinmux(d):
    n=int(os.environ['PINMAP_ENGINES']); assert len(d.win_base)==5*n
    rng=random.Random(int(os.environ['PINMAP_SEED']))
    s1=s2=0; d.clk.value=0
    async def case(bases,data,enables,di,bi,rst=0,active=1,initial=False):
        nonlocal s1,s2
        d.rst.value=rst; d.io_enable.value=active
        d.win_base.value=pack(bases,5); d.engine_out.value=pack(data,8); d.engine_oe.value=pack(enables,8)
        d.pin_in.value=di; d.pin_io_in.value=bi
        raw=inputs(di,bi)
        def check():
            assert int(d.gpio_in.value)==raw
            assert int(d.gpio_sync.value)==s2
            out,oe,con,local=pinmux(bases,data,enables,s2,rst)
            assert tuple(int(getattr(d,k).value) for k in ('gpio_out','gpio_oe','contention','engine_in'))==(out,oe,con,local)
            assert tuple(int(getattr(d,k).value) for k in ('pin_out','pin_io_out','pin_io_oe'))==outputs(out,oe,active and not rst)
        await Timer(5,unit='ns')
        if not initial: check()
        else: assert int(d.pin_io_oe.value)==0 and int(d.pin_out.value)==0
        d.clk.value=1
        s1,s2=(0,0) if rst else (raw,s1)
        await Timer(5,unit='ns'); check()
        d.clk.value=0; await Timer(1,unit='ns')
    await case([0]*n,[255]*n,[255]*n,31,255,rst=1,initial=True)
    # Each local pin at each base for each engine (including wrap 31 -> 0).
    for e in range(n):
        for base in range(32):
            for j in range(8):
                data=[0]*n; en=[0]*n; data[e]=en[e]=1<<j
                await case([base]*n,data,en,rng.randrange(32),rng.randrange(256))
    # Every subset of drivers, at every base, opposite data values.
    for base in range(32):
        for mask in range(1<<n):
            await case([base]*n,[0x55,0xaa,0x33,0xcc][:n],[255 if mask>>e&1 else 0 for e in range(n)],31,255)
    for i in range(5000):
        await case([rng.randrange(32) for _ in range(n)], [rng.randrange(256) for _ in range(n)],
                   [rng.randrange(256) for _ in range(n)],rng.randrange(32),rng.randrange(256),rst=int(i%127==0),active=rng.randrange(2))
