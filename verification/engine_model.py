"""Cycle model for the 16-bit Aalu engine. evaluate() is side-effect free."""
from model import FIFO, Divider, Edge, Toolkit
from isa import decode, Opcode as O
MASK=65535
WIDTHS=dict(rst=1,en=1,restart=1,div_restart=1,flush=1,clkdiv_int=16,clkdiv_frac=8,wrap_bottom=5,wrap_top=5,side_en=1,side_pindir=1,jmp_sel=3,status_sel=1,autopush=1,autopull=1,in_shiftdir=1,out_shiftdir=1,push_thresh=4,pull_thresh=4,status_n=3,out_base=3,out_count=4,set_base=3,set_count=3,sideset_base=3,sideset_count=3,in_base=3,jmp_pin=3,progbase=6,crc_len_m1=4,crc_align=1,line_mode=2,stuff_limit=3,stuff_mode=1,stuff_pol=1,edge_pin=3,edge_period=1,edge_mode=2,crc_poly=16,crc_init=16,match_val=16,match_mask=16,force_valid=1,force_instr=16,tx_push=1,tx_wdata=16,rx_pop=1,win_in=8,gpio_in=32,irq_flags=8)
def inputs(**kw):
    p=dict.fromkeys(WIDTHS,0); p.update(en=1,clkdiv_int=1,wrap_top=31,out_count=8,set_count=5,crc_len_m1=15); p.update(kw); return p

def bit(v,i): return (v>>i)&1

def pins(old,data,base,count):
    for i in range(count):
        m=1<<((base+i)%8); old=(old&~m)|(bit(data,i)*m)
    return old

class Engine:
    def __init__(self,engine_id=0,depth=4):
        self.engine_id=engine_id; self.tx=FIFO(depth); self.rx=FIFO(depth); self.div=Divider(); self.edge=Edge(); self.tool=Toolkit(); self.s=self.reset_state(); self.s.update(ir=0,pins_out=0,pins_oe=0)
    @staticmethod
    def reset_state(): return dict(pc=0,refetch=0,x=0,y=0,isr=0,osr=0,isr_cnt=0,osr_cnt=16,delay_cnt=0,exec_pend=0,irq_hold=0)
    def evaluate(self,p):
        s=self.s; n=s.copy(); t=self.tool.s.copy(); tx=self.tx.outputs(); rx=self.rx.outputs(); op,a,b,ds=decode(s['ir']); k=b if 1<=b<=16 else 16; x,y,isr,osr=(s[z] for z in ('x','y','isr','osr')); push_thr=p['push_thresh'] or 16; pull_thr=p['pull_thresh'] or 16
        rot=((p['win_in']>>p['in_base'])|(p['win_in']<<(8-p['in_base'])))&255; raw=rot&1
        si=op==O.IN and a==0 and k==1 and any(t[z] for z in ('crc_en','stuff_en','line_en')); so=op==O.OUT and a==0 and k==1 and any(t[z] for z in ('crc_en','stuff_en','line_en'))
        tp={z:p[z] for z in ('crc_len_m1','crc_align','crc_poly','line_mode','stuff_limit','stuff_mode','stuff_pol')}; tp.update(raw_bit=raw,data_bit=0,encode_bit=0); q=self.tool.outputs(**tp)
        source=tx['rdata'] if p['autopull'] and s['osr_cnt']>=pull_thr else osr; db=q['decoded_bit'] if si else bit(source,0 if p['out_shiftdir'] else 15); tp.update(data_bit=db,encode_bit=q['stuff_bit'] if q['stuff_slot'] else db); q=self.tool.outputs(**tp)
        flags=int(((isr^p['match_val'])&p['match_mask'])==0)|(q['stuff_slot']<<1)|(t['stuff_err']<<2)|(self.edge.flag<<3)|(int(t['crc']==0)<<4)
        irq=(b&4)|(((b&3)+self.engine_id)&3) if b&16 else b&7
        tick=self.div.outputs(p['en'])['tick']; active=not(p['rst'] or p['restart'] or p['flush']) and ((tick and not s['delay_cnt'] and not s['refetch']) or (not p['en'] and s['exec_pend']))
        n['delay_cnt']=max(0,s['delay_cnt']-tick); n['refetch']=0; stall=False; jump=False; redirect=False; target=b; load=None; pop=push=read=irq_set=irq_clr=0; val=0
        def stream_data():
            if t['stuff_en']: t.update(run=q['data_run'],last_bit=db)
            if t['crc_en']: t['crc']=q['crc_next_bit']
        if active:
            if op==O.JMP:
                jump=[True,x==0,x!=0,y==0,y!=0,x!=y,bit(flags,p['jmp_sel']-1) if p['jmp_sel'] else bit(p['win_in'],p['jmp_pin']),s['osr_cnt']<pull_thr][a]
                if a==2: n['x']=(x-1)&MASK
                if a==4: n['y']=(y-1)&MASK
            elif op==O.WAIT:
                observed=[bit(p['gpio_in'],b),bit(rot,b&7),bit(p['irq_flags'],irq),bit(flags,b&7)][a&3]; stall=observed!=(a>>2)
                if not stall and a==6: irq_clr=1<<irq
            elif op==O.IN:
                if si and q['stuff_slot']:
                    t.update(stuff_err=int(t['stuff_err'] or db!=q['stuff_bit']),run=1 if p['stuff_mode'] else int(db==p['stuff_pol']),last_bit=db)
                    if t['line_en']: t['line_st']=raw
                else:
                    v=[db if si else rot,x,y,0,q['crc_read'],self.edge.stamp,isr,osr][a]&((1<<k)-1); count=min(16,s['isr_cnt']+k); sh=((isr>>k)|(v<<(16-k))) if p['in_shiftdir'] else ((isr<<k)|v)&MASK
                    auto=p['autopush'] and count>=push_thr; stall=bool(auto and rx['full'])
                    if not stall:
                        if auto: push=1; val=sh; n.update(isr=0,isr_cnt=0)
                        else: n.update(isr=sh,isr_cnt=count)
                        read=int(a==5)
                        if si:
                            stream_data()
                            if t['line_en']: t['line_st']=raw
            elif op==O.OUT:
                if so and q['stuff_slot']:
                    t.update(run=int(p['stuff_mode']),last_bit=q['stuff_bit']); lvl=q['encoded_bit']; n['pins_out']=pins(s['pins_out'],lvl,p['out_base'],1)
                    if t['line_en']: t['line_st']=lvl
                else:
                    auto=p['autopull'] and s['osr_cnt']>=pull_thr; stall=bool(auto and tx['empty'])
                    if not stall:
                        pop=int(bool(auto)); v=source; data=v&((1<<k)-1) if p['out_shiftdir'] else v>>(16-k); sh=v>>k if p['out_shiftdir'] else (v<<k)&MASK; n.update(osr=sh,osr_cnt=min(16,(0 if auto else s['osr_cnt'])+k))
                        if so:
                            stream_data(); lvl=q['encoded_bit']; n['pins_out']=pins(s['pins_out'],lvl,p['out_base'],1)
                            if t['line_en']: t['line_st']=lvl
                        elif a in (0,4):
                            key='pins_out' if a==0 else 'pins_oe'; n[key]=pins(s[key],data,p['out_base'],min(8,p['out_count']))
                        elif a in (1,2): n['x' if a==1 else 'y']=data
                        elif a==5: redirect=True; target=data&31
                        elif a==6: n.update(isr=data,isr_cnt=k)
                        elif a==7: load=data
            elif op==O.PUSH_PULL:
                pull=bool(a&4); count=s['osr_cnt'] if pull else s['isr_cnt']; threshold=pull_thr if pull else push_thr
                if not(a&2 and count<threshold):
                    blocked=tx['empty'] if pull else rx['full']; stall=bool(blocked and a&1)
                    if not stall:
                        if pull: n.update(osr=x if blocked else tx['rdata'],osr_cnt=0); pop=int(not blocked)
                        else: n.update(isr=0,isr_cnt=0); push=int(not blocked); val=isr
            elif op==O.MOV:
                v=[rot,x,y,0,q['crc_read'],MASK if (rx if p['status_sel'] else tx)['level']<p['status_n'] else 0,isr,osr][b&7]
                if b>>3==1: v^=MASK
                elif b>>3==2: v=int(f'{v:016b}'[::-1],2)
                if a==0: n['pins_out']=pins(s['pins_out'],v,p['out_base'],min(8,p['out_count']))
                elif a in (1,2): n['x' if a==1 else 'y']=v
                elif a==3: t['crc']=v&q['crc_mask']
                elif a==4: load=v
                elif a==5: redirect=True; target=v&31
                elif a==6: n.update(isr=v,isr_cnt=0)
                elif a==7: n.update(osr=v,osr_cnt=0)
            elif op==O.IRQ:
                if a&2: irq_clr=1<<irq
                elif not s['irq_hold']:
                    irq_set=1<<irq
                    if a&1: n['irq_hold']=1; stall=True
                elif bit(p['irq_flags'],irq): stall=True
                else: n['irq_hold']=0
            elif op==O.SET:
                if a in (0,4):
                    key='pins_out' if a==0 else 'pins_oe'; n[key]=pins(s[key],b,p['set_base'],min(5,p['set_count']))
                elif a in (1,2): n['x' if a==1 else 'y']=b
                elif a==5:
                    t.update(crc_en=bit(b,0),stuff_en=bit(b,1),line_en=bit(b,2))
                    if b&8: t['crc']=p['crc_init']&q['crc_mask']
                    if b&16: t.update(run=0,last_bit=1,stuff_err=0,line_st=1)
            ss=min(5,p['sideset_count']); rawss=ds>>(5-ss)
            if ss and (not p['side_en'] or bit(rawss,ss-1)):
                key='pins_oe' if p['side_pindir'] else 'pins_out'; n[key]=pins(n[key],rawss,p['sideset_base'],ss-p['side_en'])
            if not stall: n.update(delay_cnt=0 if load is not None else ds&((1<<(5-ss))-1),exec_pend=int(load is not None))
        complete=active and not stall; pc=s['pc']
        if complete and not redirect:
            if jump: pc=target
            elif not s['exec_pend']: pc=p['wrap_bottom'] if pc==p['wrap_top'] else (pc+1)&31
        n.update(pc=target if complete and redirect else pc,refetch=int(complete and redirect))
        if p['force_valid']: load=p['force_instr']; n['exec_pend']=1
        fetch=(p['progbase']+(0 if p['rst'] or p['restart'] else s['pc'] if s['refetch'] else pc))&63
        outputs=dict(fetch_addr=fetch,irq_set=irq_set,irq_clr=irq_clr,pc_out=s['pc'],pins_out=s['pins_out'],pins_oe=s['pins_oe'],rx_rdata=rx['rdata'],tx_level=tx['level'],rx_level=rx['level'],tstat=flags|(self.tool.s['crc_en']<<5)|(self.tool.s['stuff_en']<<6)|(self.tool.s['line_en']<<7))
        return outputs,n,t,load,push,pop,val,read
    def step(self,p,memory):
        o,n,t,load,push,pop,val,read=self.evaluate(p); reset=p['rst'] or p['restart']; word=memory[o['fetch_addr']]
        n['ir']=word if reset else load if load is not None else self.s['ir'] if n['exec_pend'] else word
        if reset: n.update(self.reset_state()); n.update(pins_out=0 if p['rst'] else self.s['pins_out'],pins_oe=0 if p['rst'] else self.s['pins_oe'])
        self.s=n; self.tx.step(p['rst'],p['flush'],p['tx_push'],pop,p['tx_wdata']); self.rx.step(p['rst'],p['flush'],push,p['rx_pop'],val)
        self.div.step(p['rst'],p['en'],p['restart'],p['div_restart'],p['clkdiv_int'],p['clkdiv_frac']); self.edge.step(reset,bit(p['win_in'],p['edge_pin']),p['edge_period'],read,p['edge_mode'])
        if reset: self.tool.step(rst=1,crc_init=p['crc_init'],crc_len_m1=p['crc_len_m1'])
        else: self.tool.s=t
        return o
