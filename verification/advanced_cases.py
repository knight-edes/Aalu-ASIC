from isa import encode as I, Opcode as O

def cases():
    # Each step is (input overrides, independent post-edge expectations).
    for source in range(2):
        for pol in range(2):
            key='gpio_in' if source==0 else 'win_in'
            yield f'wait_{source}_{pol}', [I(O.WAIT,source+4*pol,0,16),I(O.SET,1,9)], dict(sideset_count=1), [({key:1-pol},{'pc':0,'pins_out':1}),({key:pol},{'pc':1}),({}, {'x':9})]
    yield 'autopush_full', [I(O.IN,0,1)], dict(wrap_top=0,autopush=1,push_thresh=1), [({'win_in':1},{'rx_level':i,'isr_cnt':0}) for i in range(1,5)]+[({'win_in':0},{'rx_level':4,'isr_cnt':0}),({'rx_pop':1},{'rx_level':3}),({'win_in':0},{'rx_level':4})]
    yield 'autopull_empty', [I(O.OUT,1,4)], dict(wrap_top=0,autopull=1,pull_thresh=4,out_shiftdir=1), [({}, {'x':0,'osr_cnt':16}),({'tx_push':1,'tx_wdata':0x1234},{'tx_level':1,'osr_cnt':16}),({}, {'x':4,'osr':0x123,'tx_level':0,'osr_cnt':4}),({}, {'x':4,'osr_cnt':4})]
    yield 'irq_handshake',[I(O.IRQ,1,2),I(O.SET,1,7)],{},[({}, {'irq_hold':1,'pc':0}),({'irq_flags':4},{'irq_hold':1,'pc':0}),({}, {'irq_hold':0,'pc':1}),({}, {'x':7})]
    yield 'delay',[I(O.SET,1,3,2),I(O.SET,1,9)],{},[({}, {'x':3,'delay_cnt':2}),({}, {'x':3,'delay_cnt':1}),({}, {'x':3,'delay_cnt':0}),({}, {'x':9})]
    yield 'forced_disabled',[0],dict(en=0),[({'force_valid':1,'force_instr':I(O.SET,1,12)},{'exec_pend':1}),({}, {'x':12,'exec_pend':0,'pc':0})]
    yield 'redirect',[I(O.SET,1,3),I(O.MOV,5,1),0,I(O.SET,2,11)],{},[({}, {'x':3}),({}, {'pc':3,'refetch':1}),({}, {'pc':3,'refetch':0}),({}, {'y':11})]
    yield 'restart_flush',[I(O.SET,0,7),I(O.SET,1,5)],{},[({'tx_push':1,'tx_wdata':99},{'pins_out':7,'tx_level':1}),({}, {'x':5}),({'restart':1},{'x':0,'pins_out':7,'tx_level':1}),({'flush':1},{'tx_level':0,'pc':0}),({'rst':1},{'pins_out':0})]
    # CRC-8/SMBUS: polynomial 0x07, init 0, MSB-first ASCII 123456789.
    bits=[(b>>i)&1 for b in b'123456789' for i in range(7,-1,-1)]
    yield 'crc8_known_answer',[I(O.SET,5,9),I(O.IN,0,1),I(O.MOV,1,4)],dict(crc_len_m1=7,crc_poly=7,wrap_bottom=1,wrap_top=1),[({}, {'pc':1})]+[({'win_in':b,**({'wrap_top':31} if j==71 else {})},{}) for j,b in enumerate(bits)]+[({}, {'x':0xF4})]
    yield 'stuff_rx',[I(O.SET,5,18),I(O.IN,0,1)],dict(wrap_bottom=1,wrap_top=1,stuff_mode=1,stuff_limit=3),[({}, {})]+[({'win_in':1},{'isr_cnt':i}) for i in range(1,4)]+[({'win_in':0},{'isr_cnt':3,'isr':7}),({'win_in':1},{'isr_cnt':4,'isr':15})]
    yield 'nrzi_rx',[I(O.SET,5,20),I(O.IN,0,1)],dict(wrap_bottom=1,wrap_top=1,line_mode=1),[({}, {})]+[({'win_in':v},{'isr':e}) for v,e in [(1,1),(0,2),(0,5),(1,10)]]
