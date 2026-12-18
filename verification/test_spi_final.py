import os, random
import cocotb
from cocotb.triggers import Timer, RisingEdge
from test_spi import init

async def wait(ns):
    await Timer(ns, unit='ns')

@cocotb.test()
async def final_spi(d):
    d.host_ready.value=1; d.host_error.value=0; d.host_rdata.value=0
    await init(d)
    events=[]
    async def monitor():
        while True:
            await RisingEdge(d.clk)
            r=int(d.host_rd_en.value); w=int(d.host_wr_en.value)
            assert not (r and w)
            if r or w: events.append((r,w,int(d.host_addr.value),int(d.host_wdata.value)))
    cocotb.start_soon(monitor())
    rng=random.Random(int(os.getenv('SPI_SEED','42')))
    async def frame(cmd, addr=0x35, value=0xA659, low=100, high=100,
                    phase=0, extra=0, reset_at=None, hook=None):
        d.spi_cs_n.value=1; d.spi_sclk.value=0
        await wait(200+phase)
        d.spi_cs_n.value=0; await wait(200)
        stream=[(b>>i)&1 for b in [cmd,addr,value>>8,value&255,0] for i in range(7,-1,-1)]+[0]*extra
        result=[]
        for k in range(len(stream)+1):
            if k==reset_at:
                d.rst.value=1; await wait(200)
                assert int(d.spi_miso_oe.value)==0
                d.rst.value=0; await wait(200)
                # Continue clocking while selected: must remain disarmed.
                before=len(events)
                for bit in stream[k:]:
                    d.spi_mosi.value=bit; await wait(low)
                    d.spi_sclk.value=1; await wait(high)
                    assert int(d.spi_miso_oe.value)==0
                    d.spi_sclk.value=0
                await wait(200); assert len(events)==before
                break
            if k==len(stream): break
            if hook: hook(k)
            d.spi_mosi.value=stream[k]; await wait(low)
            assert int(d.spi_miso_oe.value)==1
            result.append(int(d.spi_miso.value))
            d.spi_sclk.value=1; await wait(high); d.spi_sclk.value=0
        await wait(200); d.spi_cs_n.value=1; await wait(200)
        assert int(d.spi_miso_oe.value)==0
        return bytes(sum(result[j+i]<<(7-i) for i in range(8)) for j in range(0,len(result)-7,8))
    for cmd in (1,2):
        for k in range(41):
            before=len(events)
            await frame(cmd,reset_at=k)
            assert len(events)==before+(k >= (32 if cmd==1 else 16)), (cmd,k,events[before:])
            before=len(events); assert await frame(1)==bytes(5)
            assert events[before:]==[(0,1,0x35,0xA659)]
    values=[0,65535]+[1<<i for i in range(16)]+[65535^(1<<i) for i in range(16)]+[rng.randrange(65536) for _ in range(128)]
    for v in values:
        d.host_rdata.value=v; before=len(events)
        assert await frame(2,extra=16)==bytes([0,0,v>>8,v&255,0,0,0])
        assert len(events)==before+1 and events[-1][:3]==(1,0,0x35)
    before=len(events); assert await frame(1,extra=16)==bytes(7)
    assert events[before:]==[(0,1,0x35,0xA659)]
    # Change host inputs before the acceptance bit and after acceptance.
    for cmd,boundary in [(2,16),(1,32)]:
        for ready,error in [(0,0),(1,1),(1,0)]:
            d.host_ready.value=1-ready; d.host_error.value=1-error; d.host_rdata.value=0xD39A
            def hook(k):
                if k==boundary-1:
                    d.host_ready.value=ready; d.host_error.value=error
                if k==boundary:
                    d.host_ready.value=1-ready; d.host_error.value=1-error; d.host_rdata.value=0x2468
            before=len(events); r=await frame(cmd,hook=hook)
            assert r[4]==(3 if not ready else 1 if error else 0)
            assert len(events)==before+ready
            if cmd==2: assert r[2:4]==(b'\xd3\x9a' if ready and not error else b'\x00\x00')
    d.host_ready.value=1; d.host_error.value=0; d.host_rdata.value=0x81FE
    # Explicit alignment to a system-clock edge; phase offsets in ns.
    for low,high in [(100,100),(100,150),(150,100),(100,200),(200,100)]:
        for phase in range(17):
            await RisingEdge(d.clk)
            before=len(events); assert await frame(2,low=low,high=high,phase=phase)==bytes([0,0,0x81,0xFE,0])
            assert len(events)==before+1
            await RisingEdge(d.clk)
            before=len(events); assert await frame(1,low=low,high=high,phase=phase)==bytes(5)
            assert events[before:]==[(0,1,0x35,0xA659)]
