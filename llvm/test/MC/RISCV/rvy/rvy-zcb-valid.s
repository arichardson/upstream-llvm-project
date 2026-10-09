// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zcb --riscv-no-aliases --show-encoding --show-inst < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-CAP %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+zcb --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-ASM-AND-OBJ %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zcb --riscv-no-aliases --show-encoding --show-inst < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-INT %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid,+zcb --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-ASM-AND-OBJ %s

// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zcb --riscv-no-aliases --show-encoding --show-inst < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-CAP %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+zcb --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-ASM-AND-OBJ %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zcb --riscv-no-aliases --show-encoding --show-inst < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-INT %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+zcb --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-ASM-AND-OBJ %s

///
/// Zcb loads and stores (with explicit and omitted offsets). We use --show-inst
/// because X* and X*_Y print identically in assembly and we need to verify that
/// RegClassByHwMode selected the right base pointer register enum.
///

// CHECK-ASM-AND-OBJ: c.lbu s0, 0(s1)
// CHECK-ASM-SAME: # encoding: [0x80,0x80]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LBU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
c.lbu s0, (s1)

// CHECK-ASM-AND-OBJ: c.lbu s0, 3(s1)
// CHECK-ASM-SAME: # encoding: [0xe0,0x80]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LBU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:3>>
c.lbu s0, 3(s1)

// CHECK-ASM-AND-OBJ: c.lhu s0, 0(s1)
// CHECK-ASM-SAME: # encoding: [0x80,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LHU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
c.lhu s0, (s1)

// CHECK-ASM-AND-OBJ: c.lhu s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xa0,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LHU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
c.lhu s0, 2(s1)

// CHECK-ASM-AND-OBJ: c.lh s0, 0(s1)
// CHECK-ASM-SAME: # encoding: [0xc0,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
c.lh s0, (s1)

// CHECK-ASM-AND-OBJ: c.lh s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xe0,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
c.lh s0, 2(s1)

// CHECK-ASM-AND-OBJ: c.sb s0, 0(s1)
// CHECK-ASM-SAME: # encoding: [0x80,0x88]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SB{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
c.sb s0, (s1)

// CHECK-ASM-AND-OBJ: c.sb s0, 3(s1)
// CHECK-ASM-SAME: # encoding: [0xe0,0x88]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SB{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:3>>
c.sb s0, 3(s1)

// CHECK-ASM-AND-OBJ: c.sh s0, 0(s1)
// CHECK-ASM-SAME: # encoding: [0x80,0x8c]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
c.sh s0, (s1)

// CHECK-ASM-AND-OBJ: c.sh s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xa0,0x8c]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
c.sh s0, 2(s1)

///
/// Compression of 32-bit loads/stores to Zcb compressed instructions:
///

// CHECK-ASM-AND-OBJ: c.lbu s0, 1(s1)
// CHECK-ASM-SAME: # encoding: [0xc0,0x80]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LBU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:1>>
lbu s0, 1(s1)

// CHECK-ASM-AND-OBJ: c.lhu s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xa0,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LHU{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
lhu s0, 2(s1)

// CHECK-ASM-AND-OBJ: c.lh s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xe0,0x84]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_LH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
lh s0, 2(s1)

// CHECK-ASM-AND-OBJ: c.sb s0, 1(s1)
// CHECK-ASM-SAME: # encoding: [0xc0,0x88]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SB{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:1>>
sb s0, 1(s1)

// CHECK-ASM-AND-OBJ: c.sh s0, 2(s1)
// CHECK-ASM-SAME: # encoding: [0xa0,0x8c]
// CHECK-ASM-NEXT: # <MCInst #[[#]] C_SH{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-ASM-NEXT: #  <MCOperand Imm:2>>
sh s0, 2(s1)
