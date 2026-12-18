import os
import cocotb
from cocotb.triggers import Timer
from test_spi import init
from spi_master import SPI

@cocotb.test()
async def integrated(d):
    d.gpio_in.value=0
    await init(d); s=SPI(d)
    assert await s.read(0)==(0xAA10,0)
    assert await s.read(1)==(0x0100,0)
    cap,status=await s.read(2); assert status==0
    n=cap&7; assert n==int(os.environ["SPI_ENGINES"])
    assert await s.write(0,0)==1
    assert await s.read(0xBF)==(0,1)
    # Shared echo program: PULL BLOCK, MOV ISR OSR, PUSH BLOCK.
    for i,v in enumerate([0x80A0,0xA0C7,0x8020]):
        assert await s.write(0xC0+i,v)==0
    for e in range(n):
        b=0x20+32*e
        assert await s.write(b+2,2<<5)==0
        for k in range(4): assert await s.write(b+0x13,0x1000*(e+1)+k)==0
        assert await s.write(b+0x13,0)==1
    assert await s.write(4,(1<<n)-1)==0
    assert await s.write(3,(1<<n)-1)==0
    await Timer(10000,unit='ns')
    for e in range(n):
        b=0x20+32*e
        for k in range(4): assert await s.read(b+0x14)==(0x1000*(e+1)+k,0)
        assert await s.read(b+0x14)==(0,1)
