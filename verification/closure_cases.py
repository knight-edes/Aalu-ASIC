from isa import encode as I, Opcode as O

def cases():
    bits=[(b>>i)&1 for b in b'123456789' for i in range(7,-1,-1)]
    for init,answer in [(0,0x31c3),(65535,0x29b1)]:
        yield f'crc16_{init}',[I(O.SET,5,9),I(O.IN,0,1),I(O.MOV,1,4)],dict(crc_poly=0x1021,crc_init=init,wrap_bottom=1,wrap_top=1),[({}, {}, {})]+[({'win_in':b,**({'wrap_top':31} if j==71 else {})},{},{}) for j,b in enumerate(bits)]+[({}, {'x':answer},{})]
    yield 'nested_exec',[I(O.PUSH_PULL,5),I(O.MOV,1,7),I(O.MOV,4,1)],{},[({'tx_push':1,'tx_wdata':I(O.MOV,4,2)},{'pc':0},{}),({}, {'pc':1},{}),({}, {'pc':2},{}),({}, {'exec_pend':1,'pc':3},{}),({}, {'exec_pend':1,'pc':3,'ir':0},{}),({}, {'exec_pend':0,'pc':0},{})]
    for mode,levels in [(1,[1,0,0,1]),(2,[0,0,1,1])]:
        yield f'nrzi_tx_{mode}',[I(O.SET,1,5),I(O.MOV,7,1),I(O.SET,5,20),I(O.OUT,0,1)],dict(wrap_bottom=3,wrap_top=3,out_shiftdir=1,line_mode=mode),[({}, {}, {})]*3+[({}, {'pins_out':v,'osr_cnt':j+1},{}) for j,v in enumerate(levels)]
    yield 'stuff_tx',[I(O.SET,1,15),I(O.MOV,7,1),I(O.SET,5,18),I(O.OUT,0,1)],dict(wrap_bottom=3,wrap_top=3,out_shiftdir=1,stuff_mode=1,stuff_limit=3),[({}, {}, {})]*3+[({}, {'pins_out':v,'osr_cnt':c},{}) for v,c in [(1,1),(1,2),(1,3),(0,3),(1,4)]]
    yield 'stuff_error',[I(O.SET,5,18),I(O.IN,0,1),I(O.SET,5,18)],dict(wrap_bottom=1,wrap_top=1,stuff_mode=1,stuff_limit=3),[({}, {}, {})]+[({'win_in':1},{'isr_cnt':j},{}) for j in range(1,4)]+[({'win_in':1,'wrap_top':31},{'isr_cnt':3},{'tstat_mask':(4,4)}),({}, {},{'tstat_mask':(4,0)})]
    yield 'edge_read',[I(O.WAIT,4,0),I(O.IN,5,16)],dict(edge_mode=1),[({}, {'pc':0},{}),({'win_in':1},{'pc':0},{'tstat_mask':(8,8)}),({'gpio_in':1},{'pc':1},{}),({}, {'isr':1},{'tstat_mask':(8,0)})]
    for opt in (0,1):
        for enable in (0,1):
            ds=(16 if enable else 0)|8
            yield f'sideset_{opt}_{enable}',[I(O.SET,0,31,ds)],dict(side_en=opt,sideset_count=2,set_count=5),[({}, {'pins_out':(29 if not opt and not enable else 31)}, {})]
    for idx in range(8):
        yield f'relative_irq_{idx}',[I(O.IRQ,0,16|idx),I(O.IRQ,2,16|idx)],{},[({}, {},{'relative':('irq_set',idx)}),({}, {},{'relative':('irq_clr',idx)})]
