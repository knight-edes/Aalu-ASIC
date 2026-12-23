import os, random
import cocotb
from cocotb.triggers import Timer
from pinmap_model import inputs, outputs

@cocotb.test()
async def adapter(d):
    rng=random.Random(int(os.environ.get('PINMAP_SEED','42')))
    async def check(di, bi, data, oe, active):
        d.pin_in.value=di; d.pin_io_in.value=bi
        d.gpio_out.value=data; d.gpio_oe.value=oe; d.io_enable.value=active
        await Timer(1,unit='ns')
        assert int(d.gpio_in.value)==inputs(di,bi)
        got=tuple(int(getattr(d,k).value) for k in ('pin_out','pin_io_out','pin_io_oe'))
        assert got==outputs(data,oe,active),(di,bi,data,oe,active,got)
    # Exhaust every independent physical input vector (2^13).
    for v in range(8192):
        await check(v>>8,v&255,0xffffffff,0xffffffff,v&1)
    # Each logical bit, every data/OE combination, both gate states.
    for p in range(32):
        for active in (0,1):
            for data in (0,1):
                for oe in (0,1):
                    await check(31,255,data<<p,oe<<p,active)
    # Multi-bit combinations and arbitrary nonphysical drive attempts.
    for _ in range(5000):
        await check(rng.randrange(32),rng.randrange(256),rng.getrandbits(32),rng.getrandbits(32),rng.randrange(2))
    # Gate changes must take effect without a clock.
    for active in (1,0,1,0):
        await check(31,255,0xffffffff,0xffffffff,active)
