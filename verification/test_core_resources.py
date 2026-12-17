import random
import cocotb
from cocotb.triggers import Timer

async def tick(d):
    d.clk.value = 0
    await Timer(5, unit='ns')
    d.clk.value = 1
    await Timer(5, unit='ns')
    d.clk.value = 0
    await Timer(1, unit='ns')

def pack(values, width):
    return sum(v << (width*i) for i,v in enumerate(values))

@cocotb.test()
async def resources(d):
    rng = random.Random(42)
    d.clk.value = 0
    if hasattr(d, 'fetch_addr'):
        engines = len(d.fetch_addr)//6
        mem = [rng.randrange(65536) for _ in range(64)]
        d.fetch_addr.value = 0
        for a,v in enumerate(mem):
            d.wr_en.value = 1
            d.wr_addr.value = a
            d.wr_data.value = v
            await tick(d)
        for n in range(4096):
            addresses = [n//64,n%64,(n//64+17)%64,(n%64+31)%64]
            addresses = addresses[:engines]
            if n%7 == 0: addresses = [n%64]*engines
            d.fetch_addr.value = pack(addresses,6)
            d.wr_en.value = int(n%3==0)
            a = addresses[n%engines] if n%2==0 else rng.randrange(64)
            v = rng.randrange(65536)
            d.wr_addr.value = a
            d.wr_data.value = v
            await Timer(2,unit='ns')
            assert int(d.fetch_data.value)==pack([mem[x] for x in addresses],16), f'pre {n}'
            await tick(d)
            if n%3==0: mem[a]=v
            assert int(d.fetch_data.value)==pack([mem[x] for x in addresses],16), f'post {n}'
    else:
        engines = len(d.engine_set)//8
        flags=0
        for n in range(5000):
            reset = n==0 or n%127==0
            sets=[rng.randrange(256) for _ in range(engines+1)]
            clears=[rng.randrange(256) for _ in range(engines+1)]
            if n%4==0: sets=[0]*(engines+1)
            if n%4==1: clears=[0]*(engines+1)
            d.rst.value=int(reset)
            d.engine_set.value=pack(sets[:engines],8)
            d.engine_clr.value=pack(clears[:engines],8)
            d.host_set.value=sets[engines]
            d.host_clr.value=clears[engines]
            await tick(d)
            flags=sum((not reset and (any(s&(1<<b) for s in sets) or (bool(flags&(1<<b)) and not any(c&(1<<b) for c in clears))))<<b for b in range(8))
            assert int(d.flags.value)==flags, f'IRQ cycle {n}'
