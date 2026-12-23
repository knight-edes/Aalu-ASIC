"""Pure Python sanity checks of the reference contract; NOT HDL verification."""
from pinmap_model import IN_PINS,OUT_PINS,IO_PINS,inputs,outputs,pinmux
assert set(IN_PINS).isdisjoint(OUT_PINS)
assert set(IN_PINS+OUT_PINS).isdisjoint(IO_PINS)
assert set(IN_PINS+OUT_PINS+IO_PINS)==set(range(20))
assert len({inputs(i>>8,i&255) for i in range(8192)})==8192
assert inputs(31,255)==0x155ff
assert outputs(0xffffffff,0xffffffff,1)==(127,255,255)
assert outputs(0xffffffff,0xffffffff,0)==(0,0,0)
for p in range(32):
    bit=1<<p
    assert outputs(bit,0,1)==(0,0,0)
    actual=outputs(bit,bit,1)
    want=(1<<OUT_PINS.index(p),0,0) if p in OUT_PINS else (0,bit,bit) if p in IO_PINS else (0,0,0)
    assert actual==want
    assert pinmux([p],[1],[1],bit,0)==(bit,bit,0,1)
    assert pinmux([p,p],[0,1],[1,1],bit,0)==(0,bit,bit,257)
print('PASS: Python mapping reference (8192 unique input vectors, all 32 logical pins)')
