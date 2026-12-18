import os, random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge, FallingEdge
from spi_master import SPI

async def init(d):
    d.rst.value=1; d.spi_cs_n.value=1; d.spi_sclk.value=0; d.spi_mosi.value=0
    cocotb.start_soon(Clock(d.clk,16.666,unit='ns').start())
    await Timer(200,unit='ns'); d.rst.value=0; await Timer(200,unit='ns')

@cocotb.test()
async def standalone(d):
    d.host_ready.value=1; d.host_error.value=0; d.host_rdata.value=0xABCD
    await init(d)
    events=[]
    async def monitor():
        while True:
            await RisingEdge(d.clk)
            r=int(d.host_rd_en.value); w=int(d.host_wr_en.value)
            assert not(r and w)
            if r or w: events.append((r,w,int(d.host_addr.value),int(d.host_wdata.value)))
    cocotb.start_soon(monitor())
    rng=random.Random(int(os.getenv('SPI_SEED','42')))
    for half in (500,200,100):
        s=SPI(d,half)
        for _ in range(30):
            await Timer(rng.randrange(1,18),unit='ns')
            a=rng.randrange(256); v=rng.randrange(65536); before=len(events)
            assert await s.write(a,v)==0
            assert events[before:]==[(0,1,a,v)]
            before=len(events); assert await s.read(a)==(0xABCD,0)
            assert len(events)==before+1 and events[-1][:3]==(1,0,a)
        for cmd in (0,3,255):
            before=len(events); r=await s.frame([cmd,0,0,0,0],extra=16)
            assert r[:5]==bytes([0,0,0,0,0 if cmd==0 else 2]); assert len(events)==before
        for bits in range(40):
            before=len(events); await s.frame([1,4,0x12,0x34,0],bits=bits)
            assert len(events)==before+(bits>=32)
            before=len(events); await s.frame([2,4,0,0,0],bits=bits)
            assert len(events)==before+(bits>=16)
        d.host_error.value=1
        assert await s.read(0)==(0,1); assert await s.write(0,0)==1
        d.host_error.value=0; d.host_ready.value=0; before=len(events)
        assert await s.read(0)==(0,3); assert await s.write(0,0)==3; assert len(events)==before
        d.host_ready.value=1
