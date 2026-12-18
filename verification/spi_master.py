from cocotb.triggers import Timer

class SPI:
    def __init__(self,dut,half_ns=100):
        self.d=dut; self.half=half_ns
    async def frame(self,data,bits=None,extra=0):
        d=self.d; h=self.half
        d.spi_sclk.value=0; d.spi_cs_n.value=1
        await Timer(200,unit='ns')
        d.spi_cs_n.value=0
        await Timer(200,unit='ns')
        stream=[(b>>i)&1 for b in data for i in range(7,-1,-1)]
        stream=stream[:bits]+[0]*extra if bits is not None else stream+[0]*extra
        result=[]
        for b in stream:
            d.spi_mosi.value=b
            await Timer(h,unit='ns')
            d.spi_sclk.value=1
            result.append(int(d.spi_miso.value))
            assert int(d.spi_miso_oe.value)==1
            await Timer(h,unit='ns')
            d.spi_sclk.value=0
        await Timer(200,unit='ns')
        d.spi_cs_n.value=1
        await Timer(200,unit='ns')
        assert int(d.spi_miso_oe.value)==0
        return bytes(sum(result[j+i]<<(7-i) for i in range(8)) for j in range(0,len(result)-7,8))
    async def read(self,addr):
        r=await self.frame([2,addr,0,0,0]); return int.from_bytes(r[2:4],'big'),r[4]
    async def write(self,addr,value):
        r=await self.frame([1,addr,value>>8,value&255,0]); return r[4]
