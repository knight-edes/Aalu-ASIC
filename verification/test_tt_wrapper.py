"""Only public Tiny Tapeout ports are used to drive and check the DUT."""
import os, random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, FallingEdge
from isa import encode
from pinmap_model import inputs, outputs

class Board:
    def __init__(self,d): self.d=d; self.ui=1
    def spi(self,cs=1,sclk=0,mosi=0):
        self.ui=(self.ui&0xf8)|cs|(sclk<<1)|(mosi<<2); self.d.ui_in.value=self.ui
    def pins(self,di,bi):
        self.ui=(self.ui&7)|(di<<3); self.d.ui_in.value=self.ui; self.d.uio_in.value=bi
    async def init(self):
        d=self.d; d.ena.value=0; d.rst_n.value=0; self.pins(0,0); self.spi()
        cocotb.start_soon(Clock(d.clk,16.666,unit='ns').start())
        await Timer(200,unit='ns'); self.safe(); d.ena.value=1; d.rst_n.value=1
        await Timer(300,unit='ns'); self.safe()
    def physical(self):
        d=self.d
        return (int(d.uo_out.value)>>1,int(d.uio_out.value),int(d.uio_oe.value))
    def safe(self):
        assert self.physical()==(0,0,0)
        assert int(self.d.uo_out.value)&1==0
    async def bits(self,stream,low=100,high=100):
        result=[]
        for bit in stream:
            self.spi(0,0,bit); await Timer(low,unit='ns')
            result.append(int(self.d.uo_out.value)&1)
            self.spi(0,1,bit); await Timer(high,unit='ns'); self.spi(0,0,bit)
        return result
    async def frame(self,cmd,addr=0,value=0,low=100,high=100,extra=0):
        self.spi(); await Timer(200,unit='ns'); self.spi(0); await Timer(200,unit='ns')
        data=[cmd,addr,value>>8,value&255,0]
        r=await self.bits([x>>j&1 for x in data for j in range(7,-1,-1)]+[0]*extra,low,high)
        await Timer(200,unit='ns'); self.spi(); await Timer(200,unit='ns')
        assert int(self.d.uo_out.value)&1==0
        assert not any(r[40:])
        return bytes(sum(r[k+j]<<(7-j) for j in range(8)) for k in range(0,40,8))
    async def read(self,a,**kw):
        r=await self.frame(2,a,**kw); return int.from_bytes(r[2:4],'big'),r[4]
    async def write(self,a,v,**kw):
        r=await self.frame(1,a,v,**kw); assert r[:4]==bytes(4); return r[4]
    async def wr(self,a,v): assert await self.write(a,v)==0,(a,v)
    async def rd(self,a):
        v,s=await self.read(a); assert s==0,(a,s); return v
    async def rd32(self,a): return (await self.rd(a))|((await self.rd(a+1))<<16)
    async def identity(self):
        assert await self.rd(0)==0xaa10; assert await self.rd(1)==0x0100
        assert await self.rd(2)==0x2b22; assert await self.rd(3)==0
    async def load(self,program):
        await self.wr(3,0)
        for i in range(64): await self.wr(0xc0+i,program[i] if i<len(program) else 0)
        await self.wr(4,3)
    async def force(self,e,op,f1=0,f2=0,dsf=0):
        await self.wr(0x20+32*e+21,encode(op,f1,f2,dsf))
    async def check(self,data,oe,conflict=0):
        assert self.physical()==outputs(data,oe,1),(self.physical(),data,oe)
        assert await self.rd32(0x0c)==data
        assert await self.rd32(0x0e)==oe
        assert await self.rd32(0x10)==conflict

@cocotb.test()
async def spi_program_and_fifo(d):
    b=Board(d); await b.init(); await b.identity()
    assert await b.write(0,0)==1; assert await b.read(0xbf)==(0,1)
    assert (await b.frame(0,extra=16))==bytes(5)
    assert (await b.frame(0xff))[-1]==2
    await b.load([encode(4,5),encode(5,6,7),encode(4,1)])
    rng=random.Random(int(os.environ['TT_SEED'])); expected=[]
    for e in range(2):
        a=0x20+32*e; await b.wr(a+2,2<<5)
        words=[rng.randrange(65536) for _ in range(4)]; expected.append(words)
        for w in words: await b.wr(a+19,w)
        assert await b.write(a+19,0)==1
    await b.wr(4,3); await b.wr(3,3); await Timer(10000,unit='ns')
    for e in range(2):
        a=0x20+32*e
        for w in expected[e]: assert await b.read(a+20,extra=16)==(w,0)
        assert await b.read(a+20)==(0,1)
    for low,high in [(100,100),(100,150),(150,100),(200,100)]:
        for phase in range(17):
            await Timer(phase+1,unit='ns'); assert await b.read(0,low=low,high=high)==(0xaa10,0)

@cocotb.test()
async def physical_mapping(d):
    b=Board(d); await b.init(); await b.load([])
    for di,bi in [(0,0),(31,255)]+[(1<<i,0) for i in range(5)]+[(0,1<<i) for i in range(8)]:
        b.pins(di,bi); await Timer(100,unit='ns'); assert await b.rd32(0x0a)==inputs(di,bi)
    for e in range(2):
        a=0x20+32*e; await b.wr(a+5,8)
        for p in range(32):
            await b.wr(a+9,p); await b.force(e,7,0,1); await b.force(e,7,4,1)
            await b.check(1<<p,1<<p)
            await b.force(e,7,0,0); await b.check(0,1<<p)
            await b.force(e,7,4,0); await b.check(0,0)
    for p in (0,9):
        for e in range(2):
            await b.wr(0x29+32*e,p); await b.force(e,7,0,e); await b.force(e,7,4,1)
        await b.check(0,1<<p,1<<p)
        await b.force(0,7,4,0); await b.check(1<<p,1<<p)
        await b.force(1,7,4,0); await b.check(0,0)
    program=[encode(7,0,4),encode(1,4,8),encode(7,4,5),encode(1,0,8),encode(7,4,0),encode(0,0,1)]
    await b.load(program); b.pins(0,0); await b.wr(0x29,7); await b.wr(0x25,3<<3)
    await b.wr(4,1); await b.wr(3,1); await Timer(500,unit='ns'); await b.check(0,0)
    for _ in range(3):
        b.pins(1,0); await Timer(500,unit='ns'); await b.check(1<<9,(1<<7)|(1<<9))
        b.pins(0,0); await Timer(500,unit='ns'); await b.check(0,0)

@cocotb.test()
async def reset_and_reselection(d):
    b=Board(d); await b.init()
    for signal in (d.rst_n,d.ena):
        for short in (False,True):
            await b.load([]); await b.wr(0x29,7); await b.wr(0x25,3<<3)
            await b.force(0,7,0,5); await b.force(0,7,4,5)
            await b.check((1<<7)|(1<<9),(1<<7)|(1<<9))
            await b.wr(0x20,19); await b.wr(0x33,0x1234)
            # A short pulse fully between rising edges exercises async capture.
            await FallingEdge(d.clk); await Timer(1,unit='ns'); signal.value=0
            await Timer(1,unit='ns'); b.safe()
            if not short: await Timer(200,unit='ns')
            signal.value=1; await Timer(1,unit='ns'); b.safe()
            await Timer(300,unit='ns'); b.safe(); await b.identity()
            assert await b.rd(0x20)==1; assert await b.rd(0x37)&7==0
            await b.check(0,0)
        # Interrupt an incomplete write, keep CS low across reset, then send
        # a complete malicious-looking write while disarmed. No effect.
        b.spi(); await Timer(200,unit='ns'); b.spi(0); await Timer(200,unit='ns')
        await b.bits([1>>j&1 for j in range(7,-1,-1)]+[0]*8)
        signal.value=0; await Timer(200,unit='ns'); b.safe()
        signal.value=1; await Timer(300,unit='ns'); b.safe()
        r=await b.bits([x>>j&1 for x in [1,3,0,3,0] for j in range(7,-1,-1)])
        assert not any(r); b.safe(); b.spi(); await Timer(300,unit='ns')
        await b.identity(); await b.check(0,0)
