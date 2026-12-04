/// Use --show-inst to verify that cm.mvsa01/cm.mva01s use YGPR (X*_Y) in cap
/// mode and GPR (X*) in Zyhybrid integer pointer mode (and qc.cm.mvsa01 stays GPR).
// RUN: split-file %s %t
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zcmp,+zcmt --riscv-no-aliases --show-encoding --show-inst %t/valid.s \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-CAP,CHECK-SLOT64-ASM-AND-OBJ,CHECK-SLOT64-ASM
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+zcmp,+zcmt --riscv-add-build-attributes %t/valid.s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-SLOT64-ASM-AND-OBJ
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zcmp,+zcmt --defsym=HYBRID_INT32=1 --riscv-no-aliases --show-encoding --show-inst %t/valid.s \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-INT,CHECK-SLOT32-ASM-AND-OBJ,CHECK-SLOT32-ASM
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid,+zcmp,+zcmt --defsym=HYBRID_INT32=1 --riscv-add-build-attributes %t/valid.s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-SLOT32-ASM-AND-OBJ
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zcmp,+zcmt --riscv-no-aliases --show-encoding --show-inst %t/valid.s \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-INT,CHECK-SLOT64-ASM-AND-OBJ,CHECK-SLOT64-ASM
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+zcmp,+zcmt --riscv-add-build-attributes %t/valid.s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-SLOT64-ASM-AND-OBJ
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zcmp,+zcmt --defsym=SLOT128=1 --riscv-no-aliases --show-encoding --show-inst %t/valid.s \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM,CHECK-CAP,CHECK-SLOT128-ASM-AND-OBJ,CHECK-SLOT128-ASM
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+zcmp,+zcmt --defsym=SLOT128=1 --riscv-add-build-attributes %t/valid.s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck %t/valid.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-SLOT128-ASM-AND-OBJ

// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+experimental-zyhybrid,+zce,+experimental %t/mode-switch-rv32.s -o %t/mode-switch-rv32.o
// RUN: llvm-objdump -M no-aliases -d --no-print-imm-hex --show-all-symbols %t/mode-switch-rv32.o \
// RUN:   | FileCheck %t/mode-switch-rv32.s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+experimental-zyhybrid,+zcmp,+zcmt,+experimental %t/mode-switch-rv64.s -o %t/mode-switch-rv64.o
// RUN: llvm-objdump -M no-aliases -d --no-print-imm-hex --show-all-symbols %t/mode-switch-rv64.o \
// RUN:   | FileCheck %t/mode-switch-rv64.s

// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+experimental-zyhybrid,+zce,+experimental --verify %t/invalid-rv32.s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+experimental-zyhybrid,+zcmp,+zcmt,+experimental --verify %t/invalid-rv64.s

// RUN: llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-y,+zcmp --show-inst %t/disasm.txt \
// RUN:   | FileCheck %t/disasm.txt --check-prefixes=CHECK,CHECK-CAP
// RUN: llvm-mc --disassemble --triple=riscv64 --mattr=+experimental-y,+zcmp --show-inst %t/disasm.txt \
// RUN:   | FileCheck %t/disasm.txt --check-prefixes=CHECK,CHECK-CAP
// RUN: llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-zyhybrid,+zcmp --show-inst %t/disasm.txt \
// RUN:   | FileCheck %t/disasm.txt --check-prefixes=CHECK,CHECK-INT
// RUN: llvm-mc --disassemble --triple=riscv64 --mattr=+experimental-zyhybrid,+zcmp --show-inst %t/disasm.txt \
// RUN:   | FileCheck %t/disasm.txt --check-prefixes=CHECK,CHECK-INT
// RUN: not llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-y,+zcmp %t/disasm-invalid.txt 2>&1 \
// RUN:   | FileCheck %t/disasm-invalid.txt
// RUN: not llvm-mc --disassemble --triple=riscv64 --mattr=+experimental-y,+zcmp %t/disasm-invalid.txt 2>&1 \
// RUN:   | FileCheck %t/disasm-invalid.txt

// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+xqccmp --riscv-no-aliases --show-encoding --show-inst %t/xqccmp.s \
// RUN:   | FileCheck %t/xqccmp.s --check-prefixes=CHECK-ASM-AND-OBJ,CHECK-ASM
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+xqccmp %t/xqccmp.s \
// RUN:   | llvm-objdump --mattr=+experimental-y,+xqccmp -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck %t/xqccmp.s --check-prefix=CHECK-ASM-AND-OBJ
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+xqccmp --verify %t/xqccmp-invalid.s
// RUN: llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-y,+xqccmp --show-inst %t/xqccmp-disasm.txt \
// RUN:   | FileCheck %t/xqccmp-disasm.txt
// RUN: not llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-y,+xqccmp %t/disasm-invalid.txt 2>&1 \
// RUN:   | FileCheck %t/disasm-invalid.txt

//--- valid.s
///
/// Zcmp paired moves use YGPR in RVY capability mode and GPR in RVI mode:
///

// CHECK-ASM-AND-OBJ: cm.mvsa01 s1, s0
// CHECK-ASM-SAME: # encoding: [0xa2,0xac]
// CHECK-ASM-NEXT: # <MCInst #[[#]] CM_MVSA01{{$}}
// CHECK-INT-NEXT: #  <MCOperand Reg:X9>
// CHECK-INT-NEXT: #  <MCOperand Reg:X8>>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X8_Y>>
cm.mvsa01 s1, s0

// CHECK-ASM-AND-OBJ: cm.mva01s s7, s2
// CHECK-ASM-SAME: # encoding: [0xea,0xaf]
// CHECK-ASM-NEXT: # <MCInst #[[#]] CM_MVA01S{{$}}
// CHECK-INT-NEXT: #  <MCOperand Reg:X23>
// CHECK-INT-NEXT: #  <MCOperand Reg:X18>>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X23_Y>
// CHECK-CAP-NEXT: #  <MCOperand Reg:X18_Y>>
cm.mva01s s7, s2

///
/// Zcmp push/pop uses 4-byte stack slots on RV32I, 8-byte stack slots on
/// RV64I and RV32Y, and 16-byte capability stack slots on RV64Y:
///

.ifdef HYBRID_INT32
// CHECK-SLOT32-ASM-AND-OBJ: cm.push {ra, s0-s1}, -16
// CHECK-SLOT32-ASM-SAME: # encoding: [0x62,0xb8]
cm.push {ra, s0-s1}, -16

// CHECK-SLOT32-ASM-AND-OBJ: cm.pop {ra, s0-s1}, 16
// CHECK-SLOT32-ASM-SAME: # encoding: [0x62,0xba]
cm.pop {ra, s0-s1}, 16

// CHECK-SLOT32-ASM-AND-OBJ: cm.popret {ra, s0-s11}, 64
// CHECK-SLOT32-ASM-SAME: # encoding: [0xf2,0xbe]
cm.popret {ra, s0-s11}, 64

// CHECK-SLOT32-ASM-AND-OBJ: cm.popretz {ra, s0-s11}, 64
// CHECK-SLOT32-ASM-SAME: # encoding: [0xf2,0xbc]
cm.popretz {ra, s0-s11}, 64
.else
.ifdef SLOT128
// CHECK-SLOT128-ASM-AND-OBJ: cm.push {ra, s0-s1}, -48
// CHECK-SLOT128-ASM-SAME: # encoding: [0x62,0xb8]
cm.push {ra, s0-s1}, -48

// CHECK-SLOT128-ASM-AND-OBJ: cm.pop {ra, s0-s1}, 48
// CHECK-SLOT128-ASM-SAME: # encoding: [0x62,0xba]
cm.pop {ra, s0-s1}, 48

// CHECK-SLOT128-ASM-AND-OBJ: cm.popret {ra, s0-s11}, 208
// CHECK-SLOT128-ASM-SAME: # encoding: [0xf2,0xbe]
cm.popret {ra, s0-s11}, 208

// CHECK-SLOT128-ASM-AND-OBJ: cm.popretz {ra, s0-s11}, 208
// CHECK-SLOT128-ASM-SAME: # encoding: [0xf2,0xbc]
cm.popretz {ra, s0-s11}, 208
.else
// CHECK-SLOT64-ASM-AND-OBJ: cm.push {ra, s0-s1}, -32
// CHECK-SLOT64-ASM-SAME: # encoding: [0x62,0xb8]
cm.push {ra, s0-s1}, -32

// CHECK-SLOT64-ASM-AND-OBJ: cm.pop {ra, s0-s1}, 32
// CHECK-SLOT64-ASM-SAME: # encoding: [0x62,0xba]
cm.pop {ra, s0-s1}, 32

// CHECK-SLOT64-ASM-AND-OBJ: cm.popret {ra, s0-s11}, 112
// CHECK-SLOT64-ASM-SAME: # encoding: [0xf2,0xbe]
cm.popret {ra, s0-s11}, 112

// CHECK-SLOT64-ASM-AND-OBJ: cm.popretz {ra, s0-s11}, 112
// CHECK-SLOT64-ASM-SAME: # encoding: [0xf2,0xbc]
cm.popretz {ra, s0-s11}, 112
.endif
.endif

///
/// Zcmt table jumps:
///

// CHECK-ASM-AND-OBJ: cm.jt 1
// CHECK-ASM-SAME: # encoding: [0x06,0xa0]
cm.jt 1

// CHECK-ASM-AND-OBJ: cm.jalt 32
// CHECK-ASM-SAME: # encoding: [0x82,0xa0]
cm.jalt 32

//--- mode-switch-rv32.s
/// On RV32 with Zyhybrid, switching between capability and integral pointer
/// modes changes the stack_adj_base used for assembling and disassembling
/// cm.push/cm.pop/cm.popret/cm.popretz.
// CHECK-LABEL: <$xrv32y0p911_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0_zcy0p911>:
// CHECK-NEXT:    b862 cm.push {ra, s0-s1}, -32
// CHECK-NEXT:    bef2 cm.popret {ra, s0-s11}, 112
// CHECK-NEXT:    ymodeswi
cm.push {ra, s0-s1}, -32
cm.popret {ra, s0-s11}, 112
ymodeswi

// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    b862 cm.push {ra, s0-s1}, -16
// CHECK-NEXT:    bef2 cm.popret {ra, s0-s11}, 64
// CHECK-NEXT:    ymodeswy
cm.push {ra, s0-s1}, -16
cm.popret {ra, s0-s11}, 64
ymodeswy

// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0_zcy0p911>:
// CHECK-NEXT:    ba62 cm.pop {ra, s0-s1}, 32
// CHECK-NEXT:    bcf2 cm.popretz {ra, s0-s11}, 112
cm.pop {ra, s0-s1}, 32
cm.popretz {ra, s0-s11}, 112

//--- mode-switch-rv64.s
/// On RV64 with Zyhybrid (without C/Zcy), switching between capability and
/// integral pointer modes changes stack_adj_base between 16-byte and 8-byte
/// register slots.
// CHECK-LABEL: <$xrv64y0p911_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    b862 cm.push {ra, s0-s1}, -48
// CHECK-NEXT:    bef2 cm.popret {ra, s0-s11}, 208
// CHECK-NEXT:    ymodeswi
cm.push {ra, s0-s1}, -48
cm.popret {ra, s0-s11}, 208
ymodeswi

// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    b862 cm.push {ra, s0-s1}, -32
// CHECK-NEXT:    bef2 cm.popret {ra, s0-s11}, 112
// CHECK-NEXT:    ymodeswy
cm.push {ra, s0-s1}, -32
cm.popret {ra, s0-s11}, 112
ymodeswy

// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ba62 cm.pop {ra, s0-s1}, 48
// CHECK-NEXT:    bcf2 cm.popretz {ra, s0-s11}, 208
cm.pop {ra, s0-s1}, 48
cm.popretz {ra, s0-s11}, 208

//--- invalid-rv32.s
/// In RV32Y capability mode, 3 registers require 24 bytes -> stack_adj_base=32.
cm.push {ra, s0-s1}, -16 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-80, -32]}}
cm.pop {ra, s0-s1}, 16 // expected-error:21 {{stack adjustment for register list must be a multiple of 16 bytes in the range [32, 80]}}

/// Switching to RV32I mode changes stack_adj_base for 3 registers to 16.
ymodeswi
cm.push {ra, s0-s1}, -16
cm.pop {ra, s0-s1}, 16
cm.push {ra, s0-s1}, -80 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-64, -16]}}
cm.pop {ra, s0-s1}, 80 // expected-error:21 {{stack adjustment for register list must be a multiple of 16 bytes in the range [16, 64]}}

/// Switching back to RV32Y capability mode restores stack_adj_base=32.
ymodeswy
cm.push {ra, s0-s1}, -80
cm.pop {ra, s0-s1}, 80
cm.push {ra, s0-s1}, -16 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-80, -32]}}

//--- invalid-rv64.s
/// In RV64Y capability mode, 3 registers require 48 bytes -> stack_adj_base=48,
/// and 13 registers require 208 bytes -> stack_adj_base=208.
cm.push {ra, s0-s1}, -32 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-96, -48]}}
cm.pop {ra, s0-s1}, 32 // expected-error:21 {{stack adjustment for register list must be a multiple of 16 bytes in the range [48, 96]}}
cm.push {ra, s0-s11}, -256
cm.pop {ra, s0-s11}, 256
cm.push {ra, s0-s11}, -272 // expected-error:23 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-256, -208]}}
cm.pop {ra, s0-s11}, 272 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [208, 256]}}

/// Switching to RV64I mode changes stack_adj_base for 3 registers to 32.
ymodeswi
cm.push {ra, s0-s1}, -32
cm.pop {ra, s0-s1}, 32
cm.push {ra, s0-s1}, -96 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-80, -32]}}
cm.pop {ra, s0-s1}, 96 // expected-error:21 {{stack adjustment for register list must be a multiple of 16 bytes in the range [32, 80]}}

/// Switching back to RV64Y capability mode restores stack_adj_base=48.
ymodeswy
cm.push {ra, s0-s1}, -96
cm.pop {ra, s0-s1}, 96
cm.push {ra, s0-s1}, -32 // expected-error:22 {{stack adjustment for register list must be a multiple of 16 bytes in the range [-96, -48]}}

//--- disasm.txt
## Verify disassembler selects YGPR in RVY capability mode and GPR in RVI mode.
[0xa2,0xac]
# CHECK: cm.mvsa01 s1, s0
# CHECK-SAME: # <MCInst #[[#]] CM_MVSA01{{$}}
# CHECK-CAP-NEXT: #  <MCOperand Reg:X9_Y>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X8_Y>>
# CHECK-INT-NEXT: #  <MCOperand Reg:X9>
# CHECK-INT-NEXT: #  <MCOperand Reg:X8>>

[0xea,0xaf]
# CHECK: cm.mva01s s7, s2
# CHECK-SAME: # <MCInst #[[#]] CM_MVA01S{{$}}
# CHECK-CAP-NEXT: #  <MCOperand Reg:X23_Y>
# CHECK-CAP-NEXT: #  <MCOperand Reg:X18_Y>>
# CHECK-INT-NEXT: #  <MCOperand Reg:X23>
# CHECK-INT-NEXT: #  <MCOperand Reg:X18>>

//--- disasm-invalid.txt
## Reject cm.mvsa01 / qc.cm.mvsa01 with equal registers (s0, s0).
[0x22,0xac]
# CHECK: warning: invalid instruction encoding
# CHECK-NOT: mvsa01

//--- xqccmp.s
/// Vendor Xqccmp instructions keep GPR operands and XLEN stack slots even when
/// +experimental-y is enabled.
// CHECK-ASM-AND-OBJ: qc.cm.mvsa01 s1, s0
// CHECK-ASM-SAME: # encoding: [0xa2,0xac]
// CHECK-ASM-NEXT: # <MCInst #[[#]] QC_CM_MVSA01{{$}}
// CHECK-ASM-NEXT: #  <MCOperand Reg:X9>
// CHECK-ASM-NEXT: #  <MCOperand Reg:X8>>
qc.cm.mvsa01 s1, s0

// CHECK-ASM-AND-OBJ: qc.cm.push {ra, s0-s1}, -16
// CHECK-ASM-SAME: # encoding: [0x62,0xb8]
qc.cm.push {ra, s0-s1}, -16

// CHECK-ASM-AND-OBJ: qc.cm.popret {ra, s0-s1}, 16
// CHECK-ASM-SAME: # encoding: [0x62,0xbe]
qc.cm.popret {ra, s0-s1}, 16

//--- xqccmp-invalid.s
qc.cm.mvsa01 s0, s0 // expected-error:14 {{rs1 and rs2 must be different}}

//--- xqccmp-disasm.txt
[0xa2,0xac]
# CHECK: qc.cm.mvsa01 s1, s0
# CHECK-SAME: # <MCInst #[[#]] QC_CM_MVSA01{{$}}
# CHECK-NEXT: #  <MCOperand Reg:X9>
# CHECK-NEXT: #  <MCOperand Reg:X8>>
