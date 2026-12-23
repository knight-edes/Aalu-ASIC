"""Functional gate-netlist smoke test; no SDF or electrical timing claims."""
import cocotb
from cocotb.triggers import Timer
from test_tt_wrapper import Board
from isa import encode
from pinmap_model import inputs

@cocotb.test()
async def gate_smoke(dut):
    b = Board(dut)
    await b.init()
    await b.identity()
    assert await b.read(0xbf) == (0, 1)
    assert await b.write(0, 0) == 1
    await b.load([encode(4, 5), encode(5, 6, 7), encode(4, 1)])
    patterns = ([0, 0xffff, 0x1234, 0xa659], [0x8000, 1, 0x55aa, 0xaa55])
    for e, words in enumerate(patterns):
        a = 0x20 + 32*e
        await b.wr(a+2, 2<<5)
        for word in words:
            await b.wr(a+19, word)
        assert await b.write(a+19, 0) == 1
    await b.wr(4, 3)
    await b.wr(3, 3)
    await Timer(10000, unit='ns')
    for e, words in enumerate(patterns):
        for word in words:
            assert await b.read(0x34+32*e) == (word, 0)
        assert await b.read(0x34+32*e) == (0, 1)
    await b.wr(3, 0)
    await b.load([])
    for di, bi in [(0,0),(31,255),(0x15,0xa5),(0x0a,0x5a)]:
        b.pins(di, bi)
        await Timer(200, unit='ns')
        assert await b.rd32(0x0a) == inputs(di, bi)
    # Exercise bidirectional IO7 and dedicated OUT0 in one window.
    await b.wr(0x29, 7)
    await b.wr(0x25, 3<<3)
    await b.force(0, 7, 0, 5)
    await b.force(0, 7, 4, 5)
    await b.check((1<<7)|(1<<9), (1<<7)|(1<<9))
    await b.force(0, 7, 4, 0)
    await b.check(0, 0)
    # Confirm active drive is cleared after reselection with a long pulse.
    await b.force(0, 7, 4, 5)
    await b.check((1<<7)|(1<<9), (1<<7)|(1<<9))
    dut.ena.value = 0
    await Timer(200, unit='ns')
    b.safe()
    dut.ena.value = 1
    await Timer(300, unit='ns')
    b.safe()
    await b.identity()
    await b.check(0,0)
