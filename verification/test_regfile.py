import random
import cocotb
from cocotb.triggers import Timer
from register_spec import REGS, MASKS

@cocotb.test()
async def transactions(d):
    n=len(d.engine_en); rng=random.Random(42)
    spec={a:(r,fs) for a,_,r,fs in REGS}
    cfg=[{a:r for a,_,r,_ in REGS} for _ in range(n)]
    en=0
    def put(k,v): getattr(d,k).value=v
    def get(k): return int(getattr(d,k).value)
    async def cycle(addr=0,w=0,rd=0,wr=0,rst=0,levels=None):
        nonlocal en,cfg
        tx,rx=levels or ([rng.randrange(5) for _ in range(n)],[rng.randrange(5) for _ in range(n)])
        pack=lambda xs,b:sum(x<<(b*i) for i,x in enumerate(xs))
        heads=[rng.randrange(65536) for _ in range(n)]; pcs=[rng.randrange(32) for _ in range(n)]; ts=[rng.randrange(256) for _ in range(n)]
        g={k:rng.getrandbits(b) for k,b in [('irq_flags',8),('gpio_sync',32),('gpio_out',32),('gpio_oe',32),('contention',32)]}
        for k,v in dict(clk=0,rst=rst,host_addr=addr,host_wdata=w,host_rd_en=rd,host_wr_en=wr,tx_level=pack(tx,3),rx_level=pack(rx,3),rx_rdata=pack(heads,16),pc_out=pack(pcs,5),tstat=pack(ts,8),**g).items(): put(k,v)
        err=data=0; cmd={k:0 for k in ['engine_restart','div_restart','fifo_flush','host_irq_set','host_irq_clr','imem_wr_en','tx_push','rx_pop','force_valid','tx_wdata','force_instr']}
        if not rst and (rd or wr):
            err=1
            if rd != wr:
                glob={0:0xaa10,1:0x100,2:0x2b20+n,3:en,7:g['irq_flags']}
                for a,k in [(10,'gpio_sync'),(12,'gpio_out'),(14,'gpio_oe'),(16,'contention')]: glob[a]=g[k]&65535; glob[a+1]=g[k]>>16
                if addr in glob and rd: err=0; data=glob[addr]
                elif addr==3 and wr: err=0; en=w&((1<<n)-1)
                elif addr in (4,5,6,8,9) and wr:
                    err=0; cmd[{4:'engine_restart',5:'div_restart',6:'fifo_flush',8:'host_irq_set',9:'host_irq_clr'}[addr]]=w&((1<<n)-1 if addr<8 else 255)
                elif addr>=192 and wr: err=0; cmd['imem_wr_en']=1
                elif 32<=addr<32*(n+1):
                    e=addr//32-1; a=addr%32
                    if a in spec:
                        err=0
                        if rd: data=cfg[e][a]
                        else: cfg[e][a]=w&MASKS[a]
                    elif a==19 and wr and tx[e]<4: err=0; cmd['tx_push']=1<<e; cmd['tx_wdata']=w<<(16*e)
                    elif a==20 and rd and rx[e]>0: err=0; data=heads[e]; cmd['rx_pop']=1<<e
                    elif a==21 and wr: err=0; cmd['force_valid']=1<<e; cmd['force_instr']=w<<(16*e)
                    elif a==22 and rd: err=0; data=pcs[e]
                    elif a==23 and rd: err=0; data=tx[e]|(rx[e]<<3)|((tx[e]==0)<<6)|((tx[e]>=4)<<7)|((rx[e]==0)<<8)|((rx[e]>=4)<<9)
                    elif a==24 and rd: err=0; data=ts[e]
        if rst: en=0; cfg=[{a:r for a,_,r,_ in REGS} for _ in range(n)]
        await Timer(5,unit='ns')
        for k,v in dict(host_ready=1-rst,host_error=err,host_rdata=data,imem_wr_addr=addr&63,imem_wr_data=w,**cmd).items(): assert get(k)==v,(hex(addr),rd,wr,k,get(k),v)
        put('clk',1); await Timer(5,unit='ns')
        assert get('engine_en')==en
        for a,_,_,fs in REGS:
            for f,b,l in fs:
                expected=pack([(c[a]>>l)&((1<<b)-1) for c in cfg],b)
                assert get(f)==expected,(f,get(f),expected)
    await cycle(rst=1)
    for a in range(256): await cycle(a,rd=1)
    for a in range(256):
        await cycle(a,65535,wr=1); await cycle(a,rd=1); await cycle(a,0,wr=1); await cycle(a,rd=1); await cycle(a,65535,rd=1,wr=1)
    for e in range(n):
        for level in range(5):
            await cycle(32*(e+1)+19,0x1234,wr=1,levels=([level]*n,[level]*n))
            await cycle(32*(e+1)+20,rd=1,levels=([level]*n,[level]*n))
    for i in range(5000): await cycle(rng.randrange(256),rng.randrange(65536),rng.randrange(2),rng.randrange(2),int(i%127==0))
