from collections import deque

class FIFO:
    def __init__(self, depth=4, width=16):
        self.q=deque(); self.depth=depth; self.mask=(1<<width)-1
    def outputs(self):
        return dict(level=len(self.q), empty=int(not self.q), full=int(len(self.q)==self.depth), rdata=self.q[0] if self.q else 0)
    def step(self, rst=0, flush=0, push=0, pop=0, wdata=0):
        if rst or flush: self.q.clear(); return
        accept=push and len(self.q)<self.depth
        if pop and self.q: self.q.popleft()
        if accept: self.q.append(wdata & self.mask)

class Divider:
    def __init__(self): self.count=0; self.acc=0; self.ready=False
    def outputs(self,en): return dict(tick=int(en and self.ready))
    def step(self,rst,en,restart,div_restart,div_int,div_frac):
        if rst or div_restart: self.count=self.acc=0
        elif not restart and en:
            if self.ready: self.count=0; self.acc=(self.acc+div_frac)%256
            else: self.count=(self.count+1)%131072
        period=(div_int or 65536)+(self.acc+div_frac)//256
        self.ready=self.count>=period-1

class Edge:
    def __init__(self): self.counter=self.prev=self.stamp=self.flag=0
    def outputs(self): return dict(stamp=self.stamp,flag=self.flag)
    def step(self,rst,pin,period_mode,read_stamp,mode):
        if rst: self.__init__(); return
        hit=pin!=self.prev and (mode==3 or mode==(1 if pin else 2))
        if hit: self.stamp=self.counter; self.flag=1
        elif read_stamp: self.flag=0
        self.counter=1 if hit and period_mode else (self.counter+1)%65536
        self.prev=pin

class Toolkit:
    def __init__(self): self.s=dict(crc=0,crc_en=0,stuff_en=0,line_en=0,run=0,last_bit=1,stuff_err=0,line_st=1)
    def outputs(self,**p):
        s=self.s; n=p['crc_len_m1']+1; mask=(1<<n)-1; limit=p['stuff_limit'] or 8
        bit=p['data_bit']; mode=p['line_mode']; line=s['line_st']; raw=p['raw_bit']; enc=p['encode_bit']
        feedback=((s['crc']>>(n-1))&1)^bit
        equal=p['stuff_mode']; match=bit==(s['last_bit'] if equal else p['stuff_pol'])
        return dict(s,crc_mask=mask,crc_read=(s['crc']<<(16-n) if p['crc_align'] else s['crc'])&65535,crc_next_bit=((s['crc']<<1)^(p['crc_poly'] if feedback else 0))&mask,stuff_lim=limit,stuff_slot=int(s['stuff_en'] and s['run']==limit),stuff_bit=1-(s['last_bit'] if equal else p['stuff_pol']),data_run=(s['run']+1 if match else int(equal))%16,decoded_bit=int(raw==line) if s['line_en'] and mode==1 else int(raw!=line) if s['line_en'] and mode==2 else raw,encoded_bit=line^(1-enc) if s['line_en'] and mode==1 else line^enc if s['line_en'] and mode==2 else enc)
    def step(self,**p):
        if p['rst']:
            self.__init__(); self.s['crc']=p['crc_init']&((1<<(p['crc_len_m1']+1))-1)
        else:
            self.s=dict(zip(self.s,(p[k] for k in ['crc_n','crc_en_n','stuff_en_n','line_en_n','run_n','last_n','err_n','line_n'])))
