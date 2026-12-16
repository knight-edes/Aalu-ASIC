import random
import cocotb
from cocotb.triggers import Timer

def pack(v,w): return sum(x << (i*w) for i,x in enumerate(v))

def reference(bases, data, enables, sample, reset):
    out = oe = conflict = local = 0
    for e,b in enumerate(bases):
        for j in range(8):
            p = (b+j)%32
            local |= ((sample>>p)&1) << (8*e+j)
            if not reset and (enables[e]>>j)&1:
                bit = 1<<p
                if oe & bit: conflict |= bit
                else:
                    oe |= bit
                    out |= ((data[e]>>j)&1)<<p
    return out,oe,conflict,local

@cocotb.test()
async def pinmux(d):
    rng=random.Random(42)
    s1=s2=0
    d.clk.value=0
    async def case(bases,data,enables,raw,reset=False):
        nonlocal s1,s2
        d.rst.value=int(reset)
        d.win_base.value=pack(bases,5)
        d.engine_out.value=pack(data,8)
        d.engine_oe.value=pack(enables,8)
        d.gpio_in.value=raw
        await Timer(5,unit='ns')
        def check():
            expected=reference(bases,data,enables,s2,reset)
            actual=tuple(int(getattr(d,k).value) for k in ('gpio_out','gpio_oe','contention','engine_in'))
            assert actual==expected,(bases,data,enables,actual,expected)
            assert int(d.gpio_sync.value)==s2
        # Initial synchronizer state is undefined until first reset edge.
        if not reset: check()
        else: assert int(d.gpio_oe.value)==0
        d.clk.value=1
        s1,s2=(0,0) if reset else (raw,s1)
        await Timer(5,unit='ns')
        check()
        d.clk.value=0
        await Timer(1,unit='ns')
    await case([0]*4,[255]*4,[255]*4,0,True)
    for e in range(4):
        for b in range(32):
            for j in range(8):
                bases=[b]*4; data=[0]*4; enables=[0]*4
                data[e]=enables[e]=1<<j
                await case(bases,data,enables,1<<((b+j)%32))
    for b in range(32):
        for mask in range(16):
            await case([b]*4,[0x55,0xaa,0x33,0xcc],[255 if mask>>e&1 else 0 for e in range(4)],rng.getrandbits(32))
    for n in range(5000):
        await case([rng.randrange(32) for _ in range(4)], [rng.randrange(256) for _ in range(4)], [rng.randrange(256) for _ in range(4)],rng.getrandbits(32),n%127==0)
