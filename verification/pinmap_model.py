"""Independent board-pin numbering reference, not derived from RTL."""
IN_PINS = (8, 10, 12, 14, 16)
OUT_PINS = (9, 11, 13, 15, 17, 18, 19)
IO_PINS = tuple(range(8))

def scatter(bits, pins):
    return sum(((bits >> i) & 1) << p for i, p in enumerate(pins))

def gather(bits, pins):
    return sum(((bits >> p) & 1) << i for i, p in enumerate(pins))

def inputs(dedicated, bidirectional):
    return scatter(dedicated, IN_PINS) | scatter(bidirectional, IO_PINS)

def outputs(data, oe, active):
    if not active:
        return 0, 0, 0
    driven = data & oe
    return gather(driven, OUT_PINS), gather(driven, IO_PINS), gather(oe, IO_PINS)

def pinmux(bases, data, enables, sample, reset):
    out = oe = contention = local = 0
    for e,b in enumerate(bases):
        for j in range(8):
            p = (b+j)%32
            local |= ((sample >> p)&1) << (8*e+j)
            if not reset and (enables[e] >> j)&1:
                bit=1<<p
                if oe & bit: contention |= bit
                else:
                    oe |= bit
                    out |= ((data[e]>>j)&1)<<p
    return out, oe, contention, local

def pack(values, width):
    return sum(x << (i*width) for i,x in enumerate(values))
