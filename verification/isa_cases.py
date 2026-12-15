"""Independent architectural expectations for short instruction programs."""
from isa import encode as E, Opcode as O
from engine_model import inputs

def cases():
    # Each case: name, program, configuration, expected state after each instruction.
    for a in (1,2):
        for v in range(32):
            yield f'set_{a}_{v}', [E(O.SET,a,v)], {}, [{'x' if a==1 else 'y':v}]
    for a in (0,4):
        for base in range(8):
            for count in range(6):
                v=21; expected=sum(((v>>j)&1)<<((base+j)%8) for j in range(count))
                yield f'set_pins_{a}_{base}_{count}',[E(O.SET,a,v)],dict(set_base=base,set_count=count),[{'pins_out' if a==0 else 'pins_oe':expected}]
    for a in range(8):
        for x,y in ((0,0),(1,0),(0,1),(2,2)):
            for pin in (0,1):
                taken=(True,x==0,x!=0,y==0,y!=0,x!=y,bool(pin),True)[a]
                prog=[E(O.SET,1,x),E(O.SET,2,y),E(O.MOV,7,1),E(O.JMP,a,12)]
                yield f'jmp_{a}_{x}_{y}_{pin}',prog,dict(win_in=pin),[{}, {}, {},dict(pc=12 if taken else 4,x=(x-1)&65535 if a==2 else x,y=(y-1)&65535 if a==4 else y)]
    for direction in (0,1):
        for count in range(32):
            k=count if 1<=count<=16 else 16
            v=0xA5; masked=v&((1<<k)-1)
            yield f'in_{direction}_{count}',[E(O.IN,0,count)],dict(win_in=v,in_shiftdir=direction),[dict(isr=masked<<(16-k) if direction else masked,isr_cnt=k)]
            # MOV OSR, PINS loads 0xA5; OUT X consumes bits.
            data=masked if direction else v>>(16-k)
            yield f'out_{direction}_{count}',[E(O.MOV,7,0),E(O.OUT,1,count)],dict(win_in=v,out_shiftdir=direction),[{},dict(x=data,osr=v>>k if direction else (v<<k)&65535,osr_cnt=k)]
    for op in range(4):
        for v in (0,1,0xA5,255):
            expected=v^65535 if op==1 else int(f'{v:016b}'[::-1],2) if op==2 else v
            yield f'mov_{op}_{v}',[E(O.MOV,1,op<<3)],dict(win_in=v),[dict(x=expected)]
    for polarity in (0,1):
        for source in (0,1,2,3):
            # FLAG bit 0 is match; configure match to match/mismatch.
            cfg=dict(gpio_in=polarity,win_in=polarity,irq_flags=polarity,match_mask=1,match_val=1-polarity)
            yield f'wait_{source}_{polarity}',[E(O.WAIT,source+4*polarity,0)],cfg,[dict(pc=1)]
    for irq in range(8):
        for clear in (0,1):
            yield f'irq_{irq}_{clear}',[E(O.IRQ,2*clear,irq)],{},[dict(pc=1)]
    yield 'push_pull',[E(O.SET,1,19),E(O.MOV,6,1),E(O.PUSH_PULL,0),E(O.PUSH_PULL,4)],{},[{}, {},dict(isr=0,isr_cnt=0,rx_level=1,rx_rdata=19),dict(osr=19,osr_cnt=0)]
