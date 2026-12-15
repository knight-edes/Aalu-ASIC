from enum import IntEnum
class Opcode(IntEnum):
    JMP=0; WAIT=1; IN=2; OUT=3; PUSH_PULL=4; MOV=5; IRQ=6; SET=7

def encode(op, f1=0, f2=0, dsf=0):
    if not (0<=op<8 and 0<=f1<8 and 0<=f2<32 and 0<=dsf<32): raise ValueError('instruction field out of range')
    return (op<<13)|(dsf<<8)|(f1<<5)|f2

def decode(word):
    return Opcode((word>>13)&7),(word>>5)&7,word&31,(word>>8)&31
