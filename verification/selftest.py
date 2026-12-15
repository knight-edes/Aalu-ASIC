from model import FIFO, Divider, Edge, Toolkit
f=FIFO();
for i in range(4): f.step(push=1,wdata=i+10)
f.step(push=1,pop=1,wdata=99); assert list(f.q)==[11,12,13]
f.step(flush=1); assert f.outputs()['rdata']==0
f.step(push=1,pop=1,wdata=8); assert list(f.q)==[8]
d=Divider(); d.step(1,1,0,0,3,128); ticks=[]
for i in range(1,15):
    if d.outputs(1)['tick']: ticks.append(i)
    d.step(0,1,0,0,3,128)
assert ticks==[3,7,10,14],ticks
e=Edge(); e.step(1,0,0,0,3); e.step(0,0,0,0,3); e.step(0,1,1,1,3); assert e.outputs()==dict(stamp=1,flag=1); e.step(0,1,1,1,3); assert not e.flag
print('Model self-tests PASS')
