import cocotb
from cocotb.triggers import Timer


def ins(op, f1=0, f2=0):
    return (op << 13) | (f1 << 5) | f2


class Host:
    def __init__(self, d):
        self.d = d

    async def cycle(self, addr=0, data=0, wr=0, rd=0, error=0):
        d = self.d
        d.clk.value = 0
        d.host_addr.value = addr
        d.host_wdata.value = data
        d.host_wr_en.value = wr
        d.host_rd_en.value = rd
        await Timer(5, unit='ns')
        assert int(d.host_ready.value) == (not int(d.rst.value))
        assert int(d.host_error.value) == error, hex(addr)
        result = int(d.host_rdata.value)
        d.clk.value = 1
        await Timer(5, unit='ns')
        d.clk.value = 0
        return result

    async def write(self, a, v, error=0):
        await self.cycle(a, v, wr=1, error=error)

    async def read(self, a, error=0):
        return await self.cycle(a, rd=1, error=error)

    async def idle(self, n):
        for _ in range(n):
            await self.cycle()

    async def reset(self):
        self.d.gpio_in.value = 0
        self.d.rst.value = 1
        await self.idle(2)
        self.d.rst.value = 0
        await self.idle(1)


@cocotb.test()
async def concurrent_fifo_irq_gpio(d):
    h = Host(d)
    await h.reset()
    n = (await h.read(2)) & 7
    assert 1 <= n <= 4
    mask = (1 << n) - 1
    assert await h.read(0) == 0xAA10
    assert await h.read(3) == 0
    # Each engine: set OE, set distinct pins, pull, copy OSR to ISR,
    # push, set relative IRQ, then wrap to blocking pull.
    for e in range(n):
        b = 32 * (e+1)
        program = [ins(7,4,31), ins(7,0,e+1), ins(4,5),
                   ins(5,6,7), ins(4,1), ins(6,0,16)]
        for i,w in enumerate(program):
            await h.write(0xc0+16*e+i,w)
        await h.write(b+8,16*e)
        await h.write(b+9,8*e)
        await h.write(b+2,(5<<5)|2)
        for i in range(4):
            await h.write(b+0x13,0x1000*(e+1)+i)
        await h.write(b+0x13,0xdead,error=1)
    await h.write(4,mask)
    await h.write(5,mask)
    await h.write(3,mask)
    await h.idle(100)
    assert await h.read(7) == mask
    expected_out = sum((e+1)<<(8*e) for e in range(n))
    expected_oe = sum(31<<(8*e) for e in range(n))
    assert int(d.gpio_out.value)==expected_out
    assert int(d.gpio_oe.value)==expected_oe
    for e in range(n):
        b=32*(e+1)
        stat=await h.read(b+0x17)
        assert stat & 0x3f == 32, (e,stat)
        for i in range(4):
            assert await h.read(b+0x14)==0x1000*(e+1)+i
        assert await h.read(b+0x14,error=1)==0
    await h.write(3,0)
    assert int(d.gpio_oe.value)==expected_oe
    await h.write(9,mask)
    assert await h.read(7)==0
    if n>1:
        await h.write(0x49,0)  # deliberately overlap E1 with E0
        assert await h.read(0x10)==31
        assert int(d.gpio_out.value)&255==1
    await h.reset()
    assert int(d.gpio_oe.value)==0
    assert await h.read(7)==0


@cocotb.test()
async def synchronized_wait_and_irq(d):
    h=Host(d)
    await h.reset()
    n=(await h.read(2))&7
    # E0 waits for global GPIO 31, then sets IRQ 0 and parks.
    for i,w in enumerate([ins(1,4,31),ins(6,0,0),ins(0,0,2)]):
        await h.write(0xc0+i,w)
    await h.write(0x22,2<<5)
    if n>1:
        # E1 waits for IRQ 0 (consumes it), then sets IRQ 1 and parks.
        for i,w in enumerate([ins(1,6,0),ins(6,0,1),ins(0,0,2)]):
            await h.write(0xd0+i,w)
        await h.write(0x48,16)
        await h.write(0x42,2<<5)
    mask=3 if n>1 else 1
    await h.write(4,mask)
    await h.write(3,mask)
    await h.idle(12)
    assert await h.read(7)==0
    d.gpio_in.value=1<<31
    await h.idle(12)
    assert await h.read(7)==(2 if n>1 else 1)
    assert await h.read(0x0b)==0x8000
