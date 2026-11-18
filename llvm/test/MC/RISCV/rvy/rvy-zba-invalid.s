// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zba --defsym=RV32=1 --verify=expected,rv32 %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zba --verify=expected,rv64 %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zba --defsym=RV32=1 --verify=expected,rv32 %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zba --verify=expected,rv64 %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --defsym=NO_ZBA=1 --verify=no-zba %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid --defsym=NO_ZBA=1 --verify=no-zba %s
// RUN: llvm-mc --triple=riscv64 --mattr=+zba --defsym=NO_Y=1 --verify=no-y %s

.ifndef NO_ZBA
.ifndef NO_Y
/// Too few operands
ysh1add t0, t1 // expected-error:15 {{too few operands for instruction}}
ysh2add t0, t1 // expected-error:15 {{too few operands for instruction}}
ysh3add t0, t1 // expected-error:15 {{too few operands for instruction}}

/// Invalid operand types
ysh1add f0, t1, t2 // expected-error:9 {{register must be a GPR}}
ysh1add t0, f0, t2 // expected-error:13 {{register must be a GPR}}
ysh1add t0, t1, f0 // expected-error:17 {{register must be a GPR}}
ysh2add t0, t1, 1 // expected-error:17 {{register must be a GPR}}

/// There is no yslli.uw in RVY
yslli.uw t0, t1, 0
// rv32-error@-1:1 {{unrecognized instruction mnemonic}}
// rv64-error@-2:1 {{unrecognized instruction mnemonic, did you mean: slli.uw?}}
.endif
.endif

.ifdef RV32
/// RV64-only instructions (TODO: this should really report RV64Y instead of RV64I)
ysh4add t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
ysh1add.uw t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
ysh2add.uw t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
ysh3add.uw t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
ysh4add.uw t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
yadd.uw t0, t1, t2 // rv32-error:1 {{instruction requires the following: RV64I Base Instruction Set}}
.endif

.ifdef NO_ZBA
ysh1add t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh2add t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh3add t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh4add t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh1add.uw t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh2add.uw t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh3add.uw t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
ysh4add.uw t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
yadd.uw t0, t1, t2 // no-zba-error:1 {{instruction requires the following: 'Zba' (Address Generation Instructions)}}
.endif

.ifdef NO_Y
ysh1add t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh2add t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh3add t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh4add t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh1add.uw t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh2add.uw t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh3add.uw t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
ysh4add.uw t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
yadd.uw t0, t1, t2 // no-y-error:1 {{instruction requires the following: 'Base Y' (CHERI) or 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
.endif
