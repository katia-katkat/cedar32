import random
import cocotb
from cocotb import test
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer

OP = {"add": 0, "sub": 1, "sll": 2, "slt": 3, "sltu": 4, "xor": 5, "srl": 6, "sra": 7, "or": 8, "and": 9}
MASK = 0xffffffff
def r(f7, rs2, rs1, f3, rd, opc=0x33): return (f7<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|opc
def i(imm, rs1, f3, rd, opc=0x13): return ((imm&0xfff)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|opc
def b(imm, rs2, rs1, f3):
    return (((imm>>12)&1)<<31)|(((imm>>5)&0x3f)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(((imm>>1)&0xf)<<8)|(((imm>>11)&1)<<7)|0x63
def u(imm, rd, opc): return (imm&0xfffff000)|(rd<<7)|opc
def j(imm, rd): return (((imm>>20)&1)<<31)|(((imm>>1)&0x3ff)<<21)|(((imm>>11)&1)<<20)|(((imm>>12)&0xff)<<12)|(rd<<7)|0x6f
def sext(x, bits): return x-(1<<bits) if x&(1<<(bits-1)) else x
def alu(op,a,b):
    a &= MASK; b &= MASK; sh=b&31
    values={0:(a+b)&MASK,1:(a-b)&MASK,2:(a<<sh)&MASK,3:int(sext(a,32)<sext(b,32)),4:int(a<b),5:a^b,6:a>>sh,7:(sext(a,32)>>sh)&MASK,8:a|b,9:a&b}
    return values[op]&MASK

async def run(dut, program, cycles):
    async def drive_memory():
        while True:
            addr=int(dut.imem_addr.value); dut.imem_rdata.value=program.get(addr, 0x00000013)
            await FallingEdge(dut.clk)
    dut.reset.value=1
    await RisingEdge(dut.clk)
    # Let reset update PC before memory first converts its address to Python.
    await Timer(1, units="ns")
    cocotb.start_soon(drive_memory())
    dut.reset.value=0
    for _ in range(cycles): await RisingEdge(dut.clk)

@test()
async def directed_datapath_and_control(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    p={0:i(-1,0,0,1),4:i(1,0,0,2),8:r(0,2,1,0,3),12:r(0x20,2,1,0,4),16:r(0,2,4,5,5),20:r(0x20,1,4,5,6),24:b(8,0,3,0),28:i(99,0,0,7),32:u(0x12345000,8,0x37),36:j(8,9),40:i(77,0,0,10),44:i(5,0,0,11)}
    await run(dut,p,16)
    expected={1:MASK,2:1,3:0,4:MASK-1,5:(MASK-1)>>1,6:MASK,7:0,8:0x12345000,9:40,10:0,11:5}
    for reg, value in expected.items():
        actual=int(dut.dut.rf.regs[reg].value)
        assert actual==value, f"x{reg}: expected 0x{value:08x}, got 0x{actual:08x}"

@test()
async def randomized_alu_program(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    rng=random.Random(0xC0C07B)
    p={0:i(0,0,0,1),4:i(0,0,0,2)}; expected={}; pc=8
    # Each operation uses registers whose values are made with 12-bit immediates; checking trace/result exposes wrapping and shifts.
    cases=[]
    for n in range(18):
        a=rng.randrange(-2048,2048); bval=rng.randrange(-2048,2048); op=rng.randrange(10); rd=3+(n%20)
        p[pc]=i(a,0,0,1); p[pc+4]=i(bval,0,0,2)
        f3=[0,0,1,2,3,4,5,5,6,7][op]; f7=0x20 if op in (1,7) else 0
        p[pc+8]=r(f7,2,1,f3,rd); expected[rd]=alu(op,a,bval); cases.append((op,a,bval,rd)); pc+=12
    await run(dut,p,len(p)+4)
    for rd, want in expected.items():
        actual=int(dut.dut.rf.regs[rd].value)
        assert actual==want, f"seed=0xC0C07B x{rd}: expected {want:#010x}, got {actual:#010x}"
