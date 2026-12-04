// RUN: llvm-mc --verify=expected,rv32 --triple=riscv32 --mattr=+experimental-zyhybrid,+c,+d,+experimental < %s
// RUN: llvm-mc --verify=expected,rv64 --triple=riscv64 --mattr=+experimental-zyhybrid,+c,+d,+experimental --defsym=RV64=1 < %s

ymodew x0, a0, a0 // expected-error:8 {{register must be a GPR excluding zero (x0)}}
ymodew f0, a0, a0 // expected-error:8 {{register must be a GPR excluding zero (x0)}}
yadd f0, a0, a0 // expected-error:6 {{register must be a GPR}}

/// Capability pointer mode disables Zcd on RV64 and Zcf on RV32 (Zcd remains
/// valid on RV32Y). Both are restored in RVI compatibility mode.
/// Mode-dependent CSRs (such as sepc) are XLEN in RVI compatibility mode and
/// YLEN in capability pointer mode, while ddc is always YLEN.
c.fld fa0, 0(a0)
.ifndef RV64
c.flw fa0, 0(a0)
.endif
csrw ddc, null
csrw sepc, null
// expected-error@-1:1 {{invalid instruction, any one of the following would fix this:}}
// expected-note@-2:12 {{register must be a GPR}}
// expected-note@-3:6 {{operand must be a YLEN system register}}
// expected-note@-4:12 {{immediate must be an integer in the range [0, 31]}}

ymodeswy
c.fld fa0, 0(a0) // rv64-error:1 {{instruction requires the following: 'C' (Compressed Instructions) and 'D' (Double-Precision Floating-Point) or 'Zcd' (Compressed Double-Precision Floating-Point Instructions)}}
.ifndef RV64
c.flw fa0, 0(a0) // rv32-error:1 {{instruction requires the following: 'C' (Compressed Instructions) and 'F' (Single-Precision Floating-Point) or 'Zcf' (Compressed Single-Precision Floating-Point Instructions)}}
.endif
csrw ddc, null
csrw sepc, null

ymodeswi
c.fld fa0, 0(a0)
.ifndef RV64
c.flw fa0, 0(a0)
.endif
csrw ddc, null
csrw sepc, null
// expected-error@-1:1 {{invalid instruction, any one of the following would fix this:}}
// expected-note@-2:12 {{register must be a GPR}}
// expected-note@-3:6 {{operand must be a YLEN system register}}
// expected-note@-4:12 {{immediate must be an integer in the range [0, 31]}}

/// Without C, Zce, or Zcy, Zcmp/Zcmt remain valid in capability pointer mode on
/// both RV32Y and RV64Y (and Zclsd remains valid on RV32Y), while c.ly requires
/// Zcy, and ymodeswy + ymodeswi does not implicitly enable C or Zcd/Zcf.
.ifdef RV64
.option arch, rv64i_d_zca_zcmp_zcmt_zyhybrid0p911
.else
.option arch, rv32i_f_zca_zcb_zcmp_zcmt_zclsd_zyhybrid0p911
.endif
cm.push {ra}, -16
cm.jt 0
c.ld a0, 0(a1)

ymodeswy
cm.push {ra}, -16
cm.jt 0
c.ld a0, 0(a1)
c.ly a0, 0(a1)
// expected-error@-1:1 {{invalid instruction, any one of the following would fix this:}}
// rv32-note@-2:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions)}}
// rv32-note@-3:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions), RV64I Base Instruction Set}}
// rv64-note@-4:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions), RV32I Base Instruction Set}}
// rv64-note@-5:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions)}}

ymodeswi
cm.push {ra}, -16
cm.jt 0
c.ld a0, 0(a1)
.ifdef RV64
c.fld fa0, 0(a0) // rv64-error:1 {{instruction requires the following: 'C' (Compressed Instructions) and 'D' (Double-Precision Floating-Point) or 'Zcd' (Compressed Double-Precision Floating-Point Instructions)}}
.else
c.flw fa0, 0(a0) // rv32-error:1 {{instruction requires the following: 'C' (Compressed Instructions) and 'F' (Single-Precision Floating-Point) or 'Zcf' (Compressed Single-Precision Floating-Point Instructions)}}
.endif

/// When C (and thus Zcy) is enabled, Zcmp/Zcmt (RV64) and Zclsd (RV32) are
/// suspended in capability pointer mode and restored on ymodeswi.
.ifdef RV64
.option arch, rv64i_zce_zyhybrid0p911
cm.push {ra}, -16
cm.jt 0
ymodeswy
cm.push {ra}, -16 // rv64-error:1 {{instruction requires the following: 'Zcmp' (sequenced instructions for code-size reduction)}}
cm.jt 0 // rv64-error:1 {{instruction requires the following: 'Zcmt' (table jump instructions for code-size reduction)}}
ymodeswi
cm.push {ra}, -16
cm.jt 0
.else
.option arch, rv32i_c_zclsd_zyhybrid0p911
c.ld a0, 0(a1)
ymodeswy
c.ld a0, 0(a1)
// rv32-error@-1:1 {{invalid instruction, any one of the following would fix this:}}
// rv32-note@-2:1 {{instruction requires the following: RV64I Base Instruction Set}}
// rv32-note@-3:1 {{instruction requires the following: 'Zclsd' (Compressed Load/Store pair instructions)}}
ymodeswi
c.ld a0, 0(a1)
.endif

/// Only standard extensions are suspended, other conflicts are reported.
.ifdef RV64
.option arch, rv64i_c_zyhybrid0p911
.option arch, +xqccmp
ymodeswy // rv64-error:1 {{'xqccmp' and 'zcy' extensions are incompatible}}
.endif

.option arch, -zyhybrid
ymoder a0, a1 // expected-error:1 {{instruction requires the following: 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ymodew a0, a1, a2 // expected-error:1 {{instruction requires the following: 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ymodeswy // expected-error:1 {{instruction requires the following: 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ymodeswi // expected-error:1 {{instruction requires the following: 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
