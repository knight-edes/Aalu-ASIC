import random
import cocotb
from test_integrated_core import Host, ins
from register_spec import REGS, MASKS
from engine_model import Engine, inputs

async def setup(d):
    h=Host(d); await h.reset(); n=(await h.read(2))&7
    for i in range(64): await h.write(192+i,0)
    await h.write(4,(1<<n)-1)
    return h,n

async def force(h,e,w):
    await h.write(32*(e+1)+21,w); await h.idle(2)

async def result(h,e,source):
    await force(h,e,ins(5,6,source)); await force(h,e,ins(4,1))
    return await h.read(32*(e+1)+20)

@cocotb.test()
async def fractional_timing(d):
    h,n=await setup(d)
    for e in range(n):
        b=32*(e+1); await h.write(192+16*e,ins(7,0,1)); await h.write(193+16*e,ins(7,0,0))
        await h.write(b+8,16*e); await h.write(b+9,8*e); await h.write(b+2,32)
        await h.write(b,2+e); await h.write(b+1,37+53*e)
        await force(h,e,ins(7,4,1))
    await h.write(4,(1<<n)-1); await h.write(5,(1<<n)-1); await h.write(3,(1<<n)-1)
    last=0; times=[[] for _ in range(n)]
    for t in range(1800):
        await h.idle(1); now=int(d.gpio_out.value)
        for e in range(n):
            if (now^last)&(1<<(8*e)): times[e].append(t)
        last=now
    for e,ts in enumerate(times):
        assert len(ts)>257
        gaps=[b-a for a,b in zip(ts,ts[1:])]
        assert set(gaps)=={2+e,3+e},(e,set(gaps))
        assert all(ts[i+256]-ts[i]==256*(2+e)+37+53*e for i in range(len(ts)-256))

@cocotb.test()
async def concurrent_toolkits(d):
    h,n=await setup(d)
    for e in range(n):
        b=32*(e+1); await h.write(b+9,8*e); await h.write(b+10,15 if e%2 else 7)
        await h.write(b+11,0x1021 if e%2 else 7); await h.write(b+12,0xffff if e%2 else 0)
        await force(h,e,ins(7,5,9))
    for byte in b'123456789':
        for k in range(7,-1,-1):
            d.gpio_in.value=sum(((byte>>k)&1)<<(8*e) for e in range(n)); await h.idle(3)
            for e in range(n): await force(h,e,ins(2,0,1))
    for e in range(n): assert await result(h,e,4)==(0x29b1 if e%2 else 0xf4)
    for e in range(n):
        b=32*(e+1); await h.write(4,1<<e); await h.write(b+13,1); await h.write(b+3,8)
        await force(h,e,ins(7,4,1)); await force(h,e,ins(7,1,5)); await force(h,e,ins(5,7,1)); await force(h,e,ins(7,5,20))
    for expected in [1,0,0,1]:
        for e in range(n): await force(h,e,ins(3,0,1))
        assert int(d.gpio_out.value)==sum(expected<<(8*e) for e in range(n))
    for e in range(n):
        b=32*(e+1); await h.write(4,1<<e); await h.write(b+14,11); await force(h,e,ins(7,1,15)); await force(h,e,ins(5,7,1)); await force(h,e,ins(7,5,18))
    for expected in [1,1,1,0,1]:
        for e in range(n): await force(h,e,ins(3,0,1))
        assert int(d.gpio_out.value)==sum(expected<<(8*e) for e in range(n))
    for e in range(n): await h.write(4,1<<e); await force(h,e,ins(7,5,18))
    for bit in [1,1,1,0,1]:
        d.gpio_in.value=sum(bit<<(8*e) for e in range(n)); await h.idle(3)
        for e in range(n): await force(h,e,ins(2,0,1))
    for e in range(n):
        await force(h,e,ins(4,1)); assert await h.read(32*(e+1)+20)==15
        assert not (await h.read(32*(e+1)+24)&4)
    for e in range(n): await h.write(4,1<<e); await force(h,e,ins(7,5,18))
    d.gpio_in.value=0xffffffff; await h.idle(3)
    for _ in range(4):
        for e in range(n): await force(h,e,ins(2,0,1))
    for e in range(n): assert await h.read(32*(e+1)+24)&4
    # NRZI receive, independent of output loopback.
    for e in range(n): await h.write(4,1<<e); await force(h,e,ins(7,5,20))
    for bit in [1,0,0,1]:
        d.gpio_in.value=sum(bit<<(8*e) for e in range(n)); await h.idle(3)
        for e in range(n): await force(h,e,ins(2,0,1))
    for e in range(n): await force(h,e,ins(4,1)); assert await h.read(32*(e+1)+20)==10

@cocotb.test()
async def edge_period(d):
    h,n=await setup(d)
    for e in range(n): await h.write(32*(e+1)+9,8*e); await h.write(32*(e+1)+15,40)
    d.gpio_in.value=0; await h.idle(5)
    d.gpio_in.value=0xffffffff; await h.idle(7)
    d.gpio_in.value=0; await h.idle(13)
    d.gpio_in.value=0xffffffff; await h.idle(4)
    for e in range(n):
        b=32*(e+1); assert await h.read(b+24)&8
        await force(h,e,ins(2,5,16)); await force(h,e,ins(4,1)); assert await h.read(b+20)==20
        assert not (await h.read(b+24)&8)

@cocotb.test()
async def exhaustive_host_transactions(d):
    h,n=await setup(d); spec={a:r for a,_,r,_ in REGS}
    for a in range(256):
        local=32<=a<32*(n+1); off=a%32
        readable=a in (0,1,2,3,7,10,11,12,13,14,15,16,17) or local and off in (*spec,22,23,24)
        writable=a in (3,4,5,6,8,9) or a>=192 or local and off in (*spec,19,21)
        await h.read(a,error=int(not readable)); await h.cycle(a,65535,wr=1,rd=1,error=1)
        # Keep engines disabled and forced instruction harmless.
        value=0 if a==3 or local and off==21 else 0xffff
        await h.write(a,value,error=int(not writable))
        if local and off in spec:
            assert await h.read(a)==value&MASKS[off]
            await h.write(a,spec[off])
        if local and off==19: await h.write(6,1<<(a//32-1))
    await h.reset()

@cocotb.test()
async def irq_gpio_and_interruptions(d):
    h,n=await setup(d)
    for e in range(n):
        await h.write(32*(e+1)+9,29); await force(h,e,ins(7,4,1)); await force(h,e,ins(7,0,e%2))
    assert int(d.gpio_oe.value)==1<<29; assert int(d.gpio_out.value)==0
    assert await h.read(17)==(0x2000 if n>1 else 0)
    for e in range(n):
        await force(h,e,ins(7,4,0))
        assert int(d.gpio_oe.value)==(1<<29 if e+1<n else 0)
        assert int(d.gpio_out.value)==((1<<29) if e+1<n and (e+1)%2 else 0)
    await h.write(0x35,ins(6,0,0)); await h.write(9,1); assert await h.read(7)&1
    await h.write(0x35,ins(6,2,0)); await h.write(8,1); assert await h.read(7)&1
    # Pending blocking PULL can be replaced by a forced SET while disabled.
    await h.write(0x35,ins(4,5)); await h.write(0x35,ins(7,0,1)); await h.idle(3)
    await force(h,0,ins(7,4,1)); assert int(d.gpio_out.value)&(1<<29)
    for e in range(n): await h.write(32*(e+1)+19,0x1234)
    await h.write(3,(1<<n)-1); await h.reset()
    assert int(d.gpio_oe.value)==0; assert await h.read(7)==0
    for e in range(n): assert (await h.read(32*(e+1)+23))&63==0

@cocotb.test()
async def integrated_lockstep(d):
    import os
    from cocotb.triggers import Timer
    h,n=await setup(d); mask=(1<<n)-1
    memory=[0]*64
    for e in range(n):
        program=[ins(4,5),ins(5,6,7),ins(4,1),ins(6,0,16)]
        for i,w in enumerate(program): memory[16*e+i]=w; await h.write(192+16*e+i,w)
    # Model begins from a reset with fully initialized memory.
    await h.reset()
    models=[Engine(e) for e in range(n)]
    cfg=[inputs(en=0) for _ in range(n)]
    for m in models:
        m.step(inputs(rst=1,en=0),memory); m.step(inputs(rst=1,en=0),memory); m.step(inputs(en=0),memory)
    irq=0; en=0; sync1=sync2=0
    async def cycle(addr=0,w=0,wr=0,rd=0,gpio=0):
        nonlocal irq,en,sync1,sync2
        d.clk.value=0; d.host_addr.value=addr; d.host_wdata.value=w; d.host_wr_en.value=wr; d.host_rd_en.value=rd; d.gpio_in.value=gpio
        ps=[]; outputs=[]; err=0; data=0
        for e,m in enumerate(models):
            b=32*(e+1); p=cfg[e].copy(); p.update(en=(en>>e)&1,irq_flags=irq,gpio_in=sync2,win_in=sync2&255)
            p.update(restart=int(wr and addr==4 and bool(w&(1<<e))),div_restart=int(wr and addr==5 and bool(w&(1<<e))),flush=int(wr and addr==6 and bool(w&(1<<e))))
            if wr and addr==b+19:
                err=int(m.tx.outputs()['full']); p.update(tx_push=1-err,tx_wdata=w)
            if rd and addr==b+20:
                err=int(m.rx.outputs()['empty']); p['rx_pop']=1-err; data=m.rx.outputs()['rdata']
            ps.append(p); outputs.append(m.evaluate(p)[0])
        if rd and addr==7: data=irq
        await Timer(5,unit='ns')
        assert int(d.host_error.value)==err; assert int(d.host_rdata.value)==data
        for key,width in [('pc_out',5),('fetch_addr',6),('tx_level',3),('rx_level',3),('rx_rdata',16),('tstat',8),('irq_set',8),('irq_clr',8)]:
            actual={'irq_set':'engine_set','irq_clr':'engine_clr'}.get(key,key)
            expected=sum(o[key]<<(width*e) for e,o in enumerate(outputs))
            assert int(getattr(d,actual).value)==expected,(key,addr,expected,int(getattr(d,actual).value))
        assert int(d.irq_flags.value)==irq; assert int(d.gpio_sync.value)==sync2
        sets=w&255 if wr and addr==8 else 0; clears=w&255 if wr and addr==9 else 0
        for m,p,o in zip(models,ps,outputs): m.step(p,memory); sets|=o['irq_set']; clears|=o['irq_clr']
        irq=(irq&~clears)|sets; sync1,sync2=gpio,sync1
        if wr and addr==3: en=w&mask
        for e in range(n):
            if wr and addr==32*(e+1)+8: cfg[e]['progbase']=w
            if wr and addr==32*(e+1)+2: cfg[e]['wrap_top']=w>>5
            if wr and addr==32*(e+1): cfg[e]['clkdiv_int']=w
            if wr and addr==32*(e+1)+1: cfg[e]['clkdiv_frac']=w
        d.clk.value=1; await Timer(5,unit='ns'); d.clk.value=0
    for e in range(n):
        b=32*(e+1)
        for a,w in [(b+8,16*e),(b+2,96),(b,1+e),(b+1,37+53*e)]: await cycle(a,w,wr=1)
    await cycle(4,mask,wr=1); await cycle(5,mask,wr=1); await cycle(3,mask,wr=1)
    rng=random.Random(int(os.environ.get('AALU_SEED','42')))
    for _ in range(int(os.environ.get('AALU_CYCLES','10000'))):
        e=rng.randrange(n); b=32*(e+1); k=rng.randrange(10); g=rng.getrandbits(32)
        if k<4: await cycle(b+19,rng.randrange(65536),wr=1,gpio=g)
        elif k<8: await cycle(b+20,rd=1,gpio=g)
        elif k==8: await cycle(9,rng.randrange(256),wr=1,gpio=g)
        else: await cycle(7,rd=1,gpio=g)
