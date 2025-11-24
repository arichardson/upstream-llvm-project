# RUN: split-file %s %t
# RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y --riscv-no-aliases --show-encoding --show-inst < %t/valid.s \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM,CHECK-CAP %t/valid.s
# RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid --riscv-no-aliases --show-encoding --show-inst < %t/valid.s \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM,CHECK-INT %t/valid.s
# RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --riscv-no-aliases --show-encoding --show-inst < %t/valid.s \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM,CHECK-CAP %t/valid.s
# RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid --riscv-no-aliases --show-encoding --show-inst < %t/valid.s \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM,CHECK-INT %t/valid.s
# RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y < %t/valid.s \
# RUN:   | llvm-objdump --mattr=+experimental-y -M no-aliases -d -r --no-print-imm-hex - \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-OBJ %t/valid.s
# RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y < %t/valid.s \
# RUN:   | llvm-objdump --mattr=+experimental-y -M no-aliases -d -r --no-print-imm-hex - \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-OBJ %t/valid.s
# RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid < %t/valid.s \
# RUN:   | llvm-objdump --mattr=+experimental-zyhybrid -M no-aliases -d -r --no-print-imm-hex - \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-OBJ %t/valid.s
# RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid < %t/valid.s \
# RUN:   | llvm-objdump --mattr=+experimental-zyhybrid -M no-aliases -d -r --no-print-imm-hex - \
# RUN:   | FileCheck --check-prefixes=CHECK,CHECK-OBJ %t/valid.s
# RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y < %t/valid.s \
# RUN:   | llvm-objdump --mattr=+experimental-y -d -r --no-print-imm-hex - \
# RUN:   | FileCheck --check-prefix=CHECK-ALIAS %t/valid.s
# RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --verify %t/invalid.s
# RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid --verify %t/invalid.s
# RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+xqcilb < %t/xqcilb.s \
# RUN:   | llvm-objdump --mattr=+experimental-y,+xqcilb -d - \
# RUN:   | FileCheck %t/xqcilb.s

//--- valid.s
## We use --show-inst because X* and X*_Y print identically in assembly and we
## need to verify that RegClassByHwMode selected the right register enum.

# CHECK: jalr a0, 0(a1)
# CHECK-ASM-SAME: # encoding: [0x67,0x85,0x05,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X11>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X11_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
jalr a0, a1, 0
# CHECK-NEXT: jalr a0, 10(a1)
# CHECK-ASM-SAME: # encoding: [0x67,0x85,0xa5,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X11>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X11_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:10>>
jalr a0, a1, 10
# CHECK-NEXT: jalr zero, 0(a0)
# CHECK-ALIAS: jr a0
# CHECK-ASM-SAME: # encoding: [0x67,0x00,0x05,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X0>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X0_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
jr a0
# CHECK-NEXT: jalr zero, 4(a0)
# CHECK-ALIAS: jr 4(a0)
# CHECK-ASM-SAME: # encoding: [0x67,0x00,0x45,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X0>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X0_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:4>>
jr 4(a0)
# CHECK-NEXT: jalr ra, 0(a0)
# CHECK-ALIAS: jalr a0
# CHECK-ASM-SAME: # encoding: [0xe7,0x00,0x05,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X1>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X1_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
jalr a0
# CHECK-NEXT: jalr ra, 4(a0)
# CHECK-ALIAS: jalr 4(a0)
# CHECK-ASM-SAME: # encoding: [0xe7,0x00,0x45,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X1>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X1_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:4>>
jalr 4(a0)
# CHECK-NEXT: jalr a0, 0(a1)
# CHECK-ASM-SAME: # encoding: [0x67,0x85,0x05,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X11>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X11_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
jalr a0, a1
# CHECK-NEXT: jalr zero, 0(ra)
# CHECK-ALIAS: ret
# CHECK-ASM-SAME: # encoding: [0x67,0x80,0x00,0x00]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JALR{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X0>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X0_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X1>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X1_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>>
ret
# CHECK-ASM-NEXT: jalr t0, 0(a0), %tlsdesc_call(sym)
# CHECK-ASM-SAME: # encoding: [0xe7,0x02,0x05,0x00]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: %tlsdesc_call(sym), relocation type: 65
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoTLSDESCCall{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X5>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X5_Y>
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:0>
# CHECK-ASM-NEXT: #  <MCOperand Expr:%tlsdesc_call(sym)>>
# CHECK-OBJ-NEXT: jalr t0, 0(a0)
# CHECK-OBJ-NEXT: R_RISCV_TLSDESC_CALL sym
jalr t0, 0(a0), %tlsdesc_call(sym)
# CHECK-ASM-NEXT: call sym
# CHECK-ASM-SAME: # encoding: [0x97'A',A,A,A,0xe7'A',0x80'A',A,A]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: sym, kind: fixup_riscv_call_plt
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoCALL{{$}}
# CHECK-ASM-NEXT: #  <MCOperand Expr:sym>>
# CHECK-OBJ-NEXT: auipc ra, 0
# CHECK-OBJ-NEXT: R_RISCV_CALL_PLT sym
# CHECK-OBJ-NEXT: jalr ra, 0(ra)
call sym
# CHECK-ASM-NEXT: tail sym
# CHECK-ASM-SAME: # encoding: [0x17'A',0x03'A',A,A,0x67'A',A,0x03'A',A]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: sym, kind: fixup_riscv_call_plt
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoTAIL{{$}}
# CHECK-ASM-NEXT: #  <MCOperand Expr:sym>>
# CHECK-OBJ-NEXT: auipc t1, 0
# CHECK-OBJ-NEXT: R_RISCV_CALL_PLT sym
# CHECK-OBJ-NEXT: jalr zero, 0(t1)
tail sym
# CHECK-ASM-NEXT: call a0, sym
# CHECK-ASM-SAME: # encoding: [0x17'A',0x05'A',A,A,0x67'A',0x05'A',0x05'A',A]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: sym, kind: fixup_riscv_call_plt
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoCALLReg{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Expr:sym>>
# CHECK-OBJ-NEXT: auipc a0, 0
# CHECK-OBJ-NEXT: R_RISCV_CALL_PLT sym
# CHECK-OBJ-NEXT: jalr a0, 0(a0)
call a0, sym
# CHECK-ASM-NEXT: tail sym, t2
# CHECK-ASM-SAME: # encoding: [0x97'A',0x03'A',A,A,0x67'A',0x80'A',0x03'A',A]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: sym, kind: fixup_riscv_call_plt
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoTAILReg{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X7>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X7_Y>
# CHECK-ASM-NEXT: #  <MCOperand Expr:sym>>
# CHECK-OBJ-NEXT: auipc t2, 0
# CHECK-OBJ-NEXT: R_RISCV_CALL_PLT sym
# CHECK-OBJ-NEXT: jalr zero, 0(t2)
tail sym, t2
# CHECK-ASM-NEXT: jump sym, t2
# CHECK-ASM-SAME: # encoding: [0x97'A',0x03'A',A,A,0x67'A',0x80'A',0x03'A',A]
# CHECK-ASM-NEXT: #   fixup A - offset: 0, value: sym, kind: fixup_riscv_call_plt
# CHECK-ASM-NEXT: # <MCInst #[[#]] PseudoJump{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X7>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X7_Y>
# CHECK-ASM-NEXT: #  <MCOperand Expr:sym>>
# CHECK-OBJ-NEXT: auipc t2, 0
# CHECK-OBJ-NEXT: R_RISCV_CALL_PLT sym
# CHECK-OBJ-NEXT: jalr zero, 0(t2)
jump sym, t2
# CHECK-ASM-NEXT: jal a0, 256
# CHECK-ASM-SAME: # encoding: [0x6f,0x05,0x00,0x10]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JAL{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X10>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X10_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:256>>
# CHECK-OBJ-NEXT: jal a0, 0x14c
jal a0, 256
# CHECK-ASM-NEXT: jal ra, 256
# CHECK-ALIAS: jal 0x150
# CHECK-ASM-SAME: # encoding: [0xef,0x00,0x00,0x10]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JAL{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X1>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X1_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:256>>
# CHECK-OBJ-NEXT: jal ra, 0x150
jal 256
# CHECK-ASM-NEXT: jal zero, 256
# CHECK-ALIAS: j 0x154
# CHECK-ASM-SAME: # encoding: [0x6f,0x00,0x00,0x10]
# CHECK-ASM-NEXT: # <MCInst #[[#]] JAL{{$}}
# CHECK-INT-NEXT: #  <MCOperand Reg:X0>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X0_Y>
# CHECK-ASM-NEXT: #  <MCOperand Imm:256>>
# CHECK-OBJ-NEXT: jal zero, 0x154
j 256
# CHECK-EMPTY:

.data
sym:
.4byte 0

//--- invalid.s
jalr a1, 0(a0), %tlsdesc_call(sym) # expected-error:12 {{the output operand must be t0/x5 when using %tlsdesc_call specifier}}

//--- xqcilb.s
# CHECK: qc.e.j {{0x[0-9a-f]+}} <far>
# CHECK-NEXT: qc.e.jal {{0x[0-9a-f]+}} <far>
j far
jal far
.space 0x200000
far:
ret
