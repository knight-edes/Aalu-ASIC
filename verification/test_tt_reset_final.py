"""Reset closure for tt_um_aalu: public SPI/pins plus rst/io_enable probes.
Assumes the original two-rising-edge reset release contract.
"""
import cocotb
from cocotb.triggers import Timer, RisingEdge, FallingEdge
from test_tt_wrapper import Board

HALF_PS = 8333
SETTLE_PS = 100

async def settle():
    await Timer(SETTLE_PS, unit='ps')

class ControlledClock:
    def __init__(self, d):
        self.d = d
        self.task = None

    async def _run(self):
        while True:
            await Timer(HALF_PS, unit='ps')
            self.d.clk.value = 1 - int(self.d.clk.value)

    def start(self):
        assert self.task is None
        self.task = cocotb.start_soon(self._run())

    async def stop(self, level):
        await (RisingEdge(self.d.clk) if level else FallingEdge(self.d.clk))
        await settle()
        self.task.cancel()
        self.task = None
        assert int(self.d.clk.value) == level

async def boot(d):
    b = Board(d)
    d.clk.value = 0
    d.ena.value = 0
    d.rst_n.value = 0
    b.pins(0, 0)
    b.spi()
    clk = ControlledClock(d)
    clk.start()
    await Timer(200, unit='ns')
    b.safe()
    d.ena.value = 1
    d.rst_n.value = 1
    await Timer(300, unit='ns')
    await b.identity()
    # RTL IMEM has no reset; initialize it once. This is not a test of
    # physical memory retention across power gating.
    await b.load([])
    return b, clk


def state(b, active):
    # Internal probes deliberately check release latency even after GPIO
    # state has cleared. These names are in the original wrapper.
    assert int(b.d.rst.value) == int(not active), 'unexpected internal rst'
    assert int(b.d.io_enable.value) == int(active), 'unexpected io_enable'
    b.safe()

async def prepare(b):
    # All engine instructions are real host SPI writes. Dirty both engines
    # before every pulse; JMP 0 runs without changing the prepared state.
    for e, base, value, width in ((0, 7, 5, 3), (1, 0, 1, 1)):
        a = 0x20 + 32*e
        await b.wr(a+9, base)
        await b.wr(a+5, width << 3)
        await b.wr(a, 19+e)
        await b.force(e, 7, 0, value)
        await b.force(e, 7, 4, value)
        await b.wr(a+19, 0x1234+e)
        await b.force(e, 7, 1, 7)
        await b.force(e, 5, 6, 1)  # MOV ISR, X
        await b.force(e, 4, 1)     # PUSH BLOCK
        assert await b.rd(a+23) & 0x3f == 9, 'TX/RX not primed'
    await b.wr(8, 0x5a)
    await b.wr(3, 3)
    assert await b.rd(3) == 3
    assert await b.rd(7) == 0x5a
    await b.check(0x281, 0x281)
    assert b.physical() == (1, 0x81, 0x81)

async def release_edges(b):
    # Called just after the last external control is released (or before
    # the stopped clock resumes). No rising edge has yet occurred.
    state(b, False)
    await RisingEdge(b.d.clk)
    await settle()
    state(b, False)
    await RisingEdge(b.d.clk)
    await settle()
    state(b, True)
    await Timer(300, unit='ns')
    state(b, True)

async def check_clean(b):
    await b.identity()  # includes ENGINE_EN == 0
    assert await b.rd(7) == 0
    await b.check(0, 0)
    for e in range(2):
        a = 0x20 + 32*e
        assert await b.rd(a) == 1
        assert await b.rd(a+9) == 0
        assert await b.rd(a+23) & 0x3f == 0
        assert await b.read(a+20) == (0, 1)
    # A fresh SPI write/read proves the core is operational, not stuck reset.
    await b.wr(0x20, 7)
    assert await b.rd(0x20) == 7
    await b.wr(0x20, 1)

@cocotb.test()
async def stopped_clock_reset(d):
    b, clk = await boot(d)
    for name in ('rst_n', 'ena'):
        for level in (0, 1):
            for width in (1, 200):
                d._log.info('stopped: %s clk=%d pulse=%dns', name, level, width)
                await prepare(b)
                await clk.stop(level)
                signal = getattr(d, name)
                signal.value = 0
                await settle()
                state(b, False)
                await Timer(width*1000-SETTLE_PS, unit='ps')
                signal.value = 1
                await settle()
                state(b, False)
                await Timer(200, unit='ns')
                assert int(d.clk.value) == level
                state(b, False)
                clk.start()
                await release_edges(b)
                await check_clean(b)
    d._log.info('PASS: 8 stopped-clock cases')

@cocotb.test()
async def reset_phase_sweep(d):
    b, clk = await boot(d)
    for name in ('rst_n', 'ena'):
        for phase in range(17):
            for width in (1, 2, 5, 10, 20):
                d._log.info('phase: %s offset=%dps pulse=%dns', name, 100+phase*1000, width)
                await prepare(b)
                await RisingEdge(d.clk)
                await Timer(100+phase*1000, unit='ps')
                signal = getattr(d, name)
                signal.value = 0
                await settle()
                state(b, False)
                await Timer(width*1000-SETTLE_PS, unit='ps')
                state(b, False)
                signal.value = 1
                await settle()
                await release_edges(b)
                await check_clean(b)
    d._log.info('PASS: 170 reset phase/pulse combinations')

@cocotb.test()
async def overlapping_controls(d):
    b, clk = await boot(d)
    for first in ('rst_n', 'ena'):
        second = 'ena' if first == 'rst_n' else 'rst_n'
        for release_first in (first, second):
            release_last = second if release_first == first else first
            for stopped in (False, True):
                d._log.info('overlap: assert %s first, release %s first, stopped=%s', first, release_first, stopped)
                await prepare(b)
                if stopped:
                    await clk.stop(0)
                else:
                    await FallingEdge(d.clk)
                    await settle()
                getattr(d, first).value = 0
                await settle()
                state(b, False)
                await Timer(10, unit='ns')
                getattr(d, second).value = 0
                await settle()
                state(b, False)
                await Timer(50, unit='ns')
                getattr(d, release_first).value = 1
                await settle()
                state(b, False)
                await Timer(100, unit='ns')
                state(b, False)
                # Place last release away from a clock edge.
                if not stopped:
                    await FallingEdge(d.clk)
                    await settle()
                getattr(d, release_last).value = 1
                await settle()
                state(b, False)
                if stopped:
                    await Timer(200, unit='ns')
                    state(b, False)
                    clk.start()
                await release_edges(b)
                await check_clean(b)
    d._log.info('PASS: 8 overlapping-control cases')
