import os
import random
from collections import deque
import cocotb
from cocotb.triggers import Timer
from test_integrated_core import Host, ins

@cocotb.test()
async def sustained_echo(d):
    h = Host(d)
    await h.reset()
    n = (await h.read(2)) & 7
    mask = (1 << n) - 1
    rng = random.Random(int(os.environ.get('AALU_SEED', '42')))
    cycles = int(os.environ.get('AALU_CYCLES', '100000'))
    queues = [deque() for _ in range(n)]
    sent = [0]*n; received = [0]*n
    full = [0]*n; empty = [0]*n
    for e in range(n):
        b = 32*(e+1)
        for i,w in enumerate([ins(4,5), ins(5,6,7), ins(4,1)]):
            await h.write(0xc0+16*e+i,w)
        await h.write(b+8,16*e)
        await h.write(b+2,2<<5)
        await h.write(b,1+e)
        await h.write(b+1,37+53*e)
    await h.write(4,mask); await h.write(5,mask)

    async def transaction(e, write):
        b=32*(e+1); value=rng.randrange(65536)
        d.clk.value=0; d.host_addr.value=b+(0x13 if write else 0x14)
        d.host_wdata.value=value; d.host_wr_en.value=int(write); d.host_rd_en.value=int(not write)
        await Timer(5,unit='ns')
        # Observe real pre-edge FIFO occupancy, not the DUT error response.
        level=(int((d.tx_level if write else d.rx_level).value)>>(3*e))&7
        assert level<=4
        reject=level==4 if write else level==0
        assert int(d.host_ready.value)==1
        assert int(d.host_error.value)==reject
        if reject:
            (full if write else empty)[e]+=1
            if not write: assert int(d.host_rdata.value)==0
        elif write:
            queues[e].append(value); sent[e]+=1
        else:
            assert queues[e], ('unexpected RX',e)
            assert int(d.host_rdata.value)==queues[e].popleft(), ('data mismatch',e)
            received[e]+=1
        d.clk.value=1; await Timer(5,unit='ns'); d.clk.value=0

    # Force both boundary conditions before randomized traffic.
    for e in range(n):
        await transaction(e,False)
        for _ in range(5): await transaction(e,True)
    await h.write(3,mask)
    for i in range(cycles):
        e=rng.randrange(n); choice=rng.randrange(100)
        if choice<48: await transaction(e,True)
        elif choice<94: await transaction(e,False)
        elif choice<97: await h.cycle(0,wr=1,rd=1,error=1)
        else: await h.read(0xa0,error=1)
        assert all(len(q)<=9 for q in queues), 'too many outstanding words'
    # Drain all accepted words, with a bounded progress requirement.
    for _ in range(512):
        if not any(queues): break
        for e in range(n): await transaction(e,False)
    assert not any(queues), 'drain timeout'
    assert sent==received
    assert all(x>0 for x in sent+full+empty)
    d._log.info('seed=%s cycles=%d sent=%s received=%s full=%s empty=%s',os.environ.get('AALU_SEED'),cycles,sent,received,full,empty)

@cocotb.test()
async def commands_and_reset(d):
    h=Host(d); await h.reset(); n=(await h.read(2))&7
    for i in range(64): await h.write(0xc0+i,ins(0,0,0))
    await h.write(4,(1<<n)-1)
    for e in range(n):
        b=32*(e+1)
        await h.write(b+9,(29+8*e)%32)
        await h.write(b+0x15,ins(7,4,31)); await h.idle(3)
        await h.write(b+0x15,ins(7,0,e+1)); await h.idle(3)
        await h.write(b+0x15,ins(7,5,7)); await h.idle(3)
        assert (await h.read(b+0x18))&0xe0==0xe0
        await h.write(b+0x13,0x1234+e)
    expected_oe=sum(1<<((29+8*e+k)%32) for e in range(n) for k in range(5))
    expected_out=sum(1<<((29+8*e+k)%32) for e in range(n) for k in range(5) if (e+1)>>k&1)
    assert int(d.gpio_oe.value)==expected_oe
    assert int(d.gpio_out.value)==expected_out
    for e in range(n):
        b=32*(e+1)
        await h.write(4,1<<e)
        assert (await h.read(b+0x18))&0xe0==0
        assert (await h.read(b+0x17))&7==1
        await h.write(6,1<<e)
        assert (await h.read(b+0x17))&63==0
    assert int(d.gpio_oe.value)==expected_oe
    await h.reset()
    assert int(d.gpio_oe.value)==0
    assert await h.read(3)==0
