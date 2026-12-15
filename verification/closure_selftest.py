from closure_cases import cases
from engine_model import Engine,inputs
for eid in range(4):
    for name,prog,cfg,steps in cases():
        m=Engine(engine_id=eid); mem=(prog+[0]*64)[:64]; m.step(inputs(**cfg,rst=1),mem)
        for j,(over,checks,extra) in enumerate(steps):
            p=inputs(**(cfg|over)); pre=m.step(p,mem); post=m.evaluate(p)[0]; state=m.s|post
            for k,v in checks.items(): assert state[k]==v,(eid,name,j,k,state[k],v)
            if 'tstat_mask' in extra:
                mask,v=extra['tstat_mask']; assert post['tstat']&mask==v,(eid,name,j)
            if 'relative' in extra:
                k,idx=extra['relative']; assert pre[k]==1<<((idx&4)|(((idx&3)+eid)&3)),(eid,name,j)
print(f'PASS: {len(list(cases()))} scenarios x 4 engine IDs')
