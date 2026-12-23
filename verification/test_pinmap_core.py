import os,random
import cocotb
from cocotb.triggers import Timer
from test_integrated_core import Host,ins
from pinmap_model import IN_PINS,OUT_PINS,inputs,outputs

async def setup(d):
    h=Host(d); d.pin_in.value=0; d.pin_io_in.value=0; d.io_enable.value=1
    d.rst.value=1; await h.idle(2); d.rst.value=0; await h.idle(3)
    n=(await h.read(2))&7; assert n==int(os.environ['PINMAP_ENGINES'])
    for a in range(64): await h.write(0xc0+a,0) # defined instruction fetches
    await h.write(4,(1<<n)-1)
    return h,n

async def force(h,e,w):
    await h.write(32*(e+1)+21,w); await h.idle(2)

async def read32(h,a):
    return (await h.read(a)) | ((await h.read(a+1))<<16)

async def check(d,h,data,oe,active=1,conflict=0):
    assert await read32(h,0x0c)==data
    assert await read32(h,0x0e)==oe
    assert await read32(h,0x10)==conflict
    got=tuple(int(getattr(d,k).value) for k in ('pin_out','pin_io_out','pin_io_oe'))
    assert got==outputs(data,oe,active),(data,oe,active,got)

@cocotb.test()
async def input_windows(d):
    h,n=await setup(d); rng=random.Random(int(os.environ['PINMAP_SEED']))
    # All physical input bits independently, no output readback or reserved aliases.
    for di,bi in [(0,0),(31,255)]+[(1<<p,0) for p in range(5)]+[(0,1<<p) for p in range(8)]:
        d.pin_in.value=di; d.pin_io_in.value=bi; await h.idle(3)
        assert await read32(h,0x0a)==inputs(di,bi)
    # Every window of every engine, using real MOV ISR,PINS and PUSH.
    for e in range(n):
        b=32*(e+1)
        for base in range(32):
            await h.write(b+9,base)
            for di,bi in [(31,255),(rng.randrange(32),rng.randrange(256))]:
                d.pin_in.value=di; d.pin_io_in.value=bi; await h.idle(3)
                raw=inputs(di,bi); expected=sum(((raw>>((base+j)%32))&1)<<j for j in range(8))
                await force(h,e,ins(5,6,0)); await force(h,e,ins(4,1))
                assert await h.read(b+20)==expected,(e,base,di,bi,expected)

@cocotb.test()
async def drive_release_and_priority(d):
    h,n=await setup(d)
    # Test each logical pin through every engine. Release before remap.
    for e in range(n):
        b=32*(e+1); await h.write(b+5,8) # SET_BASE=0, SET_COUNT=1
        for p in range(32):
            await h.write(b+9,p)
            await force(h,e,ins(7,0,1)); await check(d,h,0,0)
            await force(h,e,ins(7,4,1)); await check(d,h,1<<p,1<<p)
            # Input sense is physical, independent of the internal output latch.
            d.pin_io_in.value=0; d.pin_in.value=31; await h.idle(3)
            assert await read32(h,0x0a)==inputs(31,0)
            await force(h,e,ins(7,0,0)); await check(d,h,0,1<<p)
            await force(h,e,ins(7,4,0)); await check(d,h,0,0)
    # Real engine contention on a bidirectional pad AND a dedicated output.
    for p in (0,9,8,31):
        for e in range(n):
            await h.write(32*(e+1)+9,p)
            await force(h,e,ins(7,0,e&1)); await force(h,e,ins(7,4,1))
        await check(d,h,0,1<<p,conflict=(1<<p if n>1 else 0))
        for e in range(n):
            await force(h,e,ins(7,4,0))
            remaining=n-e-1
            await check(d,h,((e+1)&1)<<p if remaining else 0,1<<p if remaining else 0,conflict=1<<p if remaining>1 else 0)
    # Drive one bidirectional and one dedicated output using two local bits
    # in the same window (logical 7 and 9). Verify physical gate and reset.
    await h.write(0x29,7); await h.write(0x25,3<<3)
    await force(h,0,ins(7,0,5)); await force(h,0,ins(7,4,5))
    mask=(1<<7)|(1<<9); await check(d,h,mask,mask)
    d.io_enable.value=0; await Timer(1,unit='ns')
    assert int(d.pin_io_oe.value)==int(d.pin_io_out.value)==int(d.pin_out.value)==0
    await check(d,h,mask,mask,active=0)
    d.io_enable.value=1; await check(d,h,mask,mask)
    d.rst.value=1; await Timer(1,unit='ns')
    assert int(d.pin_io_oe.value)==int(d.pin_io_out.value)==int(d.pin_out.value)==0
    await h.idle(2); d.rst.value=0; await h.idle(3)
    await check(d,h,0,0)

@cocotb.test()
async def running_program_and_direction_instructions(d):
    h,n=await setup(d)
    # Mixed-direction window: local 0 -> bidir 7, local 1 -> IN0,
    # local 2 -> OUT0. Open-drain data latch stays zero on local 0.
    program=[ins(7,0,4),ins(1,4,8),ins(7,4,5),ins(1,0,8),ins(7,4,0),ins(0,0,1)]
    for i,w in enumerate(program): await h.write(0xc0+i,w)
    await h.write(0x29,7); await h.write(0x25,3<<3)
    await h.write(4,1); await h.write(3,1); await h.idle(16)
    await check(d,h,0,0)
    for _ in range(3):
        d.pin_in.value=1; await h.idle(16)
        await check(d,h,1<<9,(1<<7)|(1<<9))
        d.pin_in.value=0; await h.idle(16)
        await check(d,h,0,0)
    await h.write(3,0)
    # Independent direction instructions on a bidirectional pad.
    await h.write(0x29,0); await h.write(0x25,8)
    await h.write(0x24,1<<3); await h.write(0x23,8) # OUT_COUNT=1, shift right
    await force(h,0,ins(7,0,1))
    await force(h,0,ins(7,1,1)); await force(h,0,ins(5,7,1))
    await force(h,0,ins(3,4,1)); await check(d,h,1,1) # OUT PINDIRS
    await force(h,0,ins(3,4,1)); await check(d,h,0,0)
    await h.write(0x26,0x88) # one mandatory side-set bit, direction mode
    await force(h,0,ins(0)|0x1000); await check(d,h,1,1)
    await force(h,0,ins(0)); await check(d,h,0,0)
