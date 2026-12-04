// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INST,CHECK-ENC %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d - \
// RUN:   | FileCheck --check-prefix=CHECK-INST-ALIAS %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INST,CHECK-ENC %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d - \
// RUN:   | FileCheck --check-prefix=CHECK-INST-ALIAS %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid --defsym=ZYHYBRID=1 --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INST,CHECK-ENC,CHECK-ZYHYBRID-INST,CHECK-ZYHYBRID-ENC %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid --defsym=ZYHYBRID=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d - \
// RUN:   | FileCheck --check-prefixes=CHECK-INST-ALIAS,CHECK-ZYHYBRID-ALIAS %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid --defsym=ZYHYBRID=1 --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INST,CHECK-ENC,CHECK-ZYHYBRID-INST,CHECK-ZYHYBRID-ENC %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid --defsym=ZYHYBRID=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d - \
// RUN:   | FileCheck --check-prefixes=CHECK-INST-ALIAS,CHECK-ZYHYBRID-ALIAS %s
// RUN: llvm-mc --triple=riscv32 --defsym=ZYHYBRID=1 --verify=expected,no-zyhybrid %s
// RUN: llvm-mc --triple=riscv64 --defsym=ZYHYBRID=1 --verify=expected,no-zyhybrid %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y --defsym=ZYHYBRID=1 --verify=no-zyhybrid %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --defsym=ZYHYBRID=1 --verify=no-zyhybrid %s

///
/// Unprivileged RVY / Zyhybrid CSRs:
///

/// ddc (0x03F) - Zyhybrid only
.ifdef ZYHYBRID
// CHECK-ZYHYBRID-INST: csrrs t1, ddc, zero
// CHECK-ZYHYBRID-ENC: encoding: [0x73,0x23,0xf0,0x03]
// CHECK-ZYHYBRID-ALIAS: csrr t1, ddc
// CHECK-ZYHYBRID-INST: csrrs t2, ddc, zero
// CHECK-ZYHYBRID-ENC: encoding: [0xf3,0x23,0xf0,0x03]
// CHECK-ZYHYBRID-ALIAS: csrr t2, ddc
csrrs t1, ddc, zero // no-zyhybrid-error:11 {{system register 'ddc' requires 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x03f, zero
.endif

/// utidc (0x07F)
// CHECK-INST: csrrs t1, utidc, zero
// CHECK-ENC: encoding: [0x73,0x23,0xf0,0x07]
// CHECK-INST-ALIAS: csrr t1, utidc
// CHECK-INST: csrrs t2, utidc, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xf0,0x07]
// CHECK-INST-ALIAS: csrr t2, utidc
csrrs t1, utidc, zero // expected-error:11 {{system register 'utidc' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x07f, zero

///
/// Supervisor RVY CSRs:
///

/// stidc (0x17F)
// CHECK-INST: csrrs t1, stidc, zero
// CHECK-ENC: encoding: [0x73,0x23,0xf0,0x17]
// CHECK-INST-ALIAS: csrr t1, stidc
// CHECK-INST: csrrs t2, stidc, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xf0,0x17]
// CHECK-INST-ALIAS: csrr t2, stidc
csrrs t1, stidc, zero // expected-error:11 {{system register 'stidc' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x17f, zero

///
/// Virtual Supervisor RVY CSRs:
///

/// vstidc (0x27F)
// CHECK-INST: csrrs t1, vstidc, zero
// CHECK-ENC: encoding: [0x73,0x23,0xf0,0x27]
// CHECK-INST-ALIAS: csrr t1, vstidc
// CHECK-INST: csrrs t2, vstidc, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xf0,0x27]
// CHECK-INST-ALIAS: csrr t2, vstidc
csrrs t1, vstidc, zero // expected-error:11 {{system register 'vstidc' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x27f, zero

///
/// Machine RVY CSRs:
///

/// mtidc (0x37F)
// CHECK-INST: csrrs t1, mtidc, zero
// CHECK-ENC: encoding: [0x73,0x23,0xf0,0x37]
// CHECK-INST-ALIAS: csrr t1, mtidc
// CHECK-INST: csrrs t2, mtidc, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xf0,0x37]
// CHECK-INST-ALIAS: csrr t2, mtidc
csrrs t1, mtidc, zero // expected-error:11 {{system register 'mtidc' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x37f, zero

///
/// Debug Mode RVY / Zyhybrid CSRs:
///

/// drootcsel (0x7BD)
// CHECK-INST: csrrs t1, drootcsel, zero
// CHECK-ENC: encoding: [0x73,0x23,0xd0,0x7b]
// CHECK-INST-ALIAS: csrr t1, drootcsel
// CHECK-INST: csrrs t2, drootcsel, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xd0,0x7b]
// CHECK-INST-ALIAS: csrr t2, drootcsel
csrrs t1, drootcsel, zero // expected-error:11 {{system register 'drootcsel' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x7bd, zero

/// drootc (0x7BE)
// CHECK-INST: csrrs t1, drootc, zero
// CHECK-ENC: encoding: [0x73,0x23,0xe0,0x7b]
// CHECK-INST-ALIAS: csrr t1, drootc
// CHECK-INST: csrrs t2, drootc, zero
// CHECK-ENC: encoding: [0xf3,0x23,0xe0,0x7b]
// CHECK-INST-ALIAS: csrr t2, drootc
csrrs t1, drootc, zero // expected-error:11 {{system register 'drootc' requires 'experimental-y' or 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x7be, zero

/// dddc (0x7BF) - Zyhybrid only
.ifdef ZYHYBRID
// CHECK-ZYHYBRID-INST: csrrs t1, dddc, zero
// CHECK-ZYHYBRID-ENC: encoding: [0x73,0x23,0xf0,0x7b]
// CHECK-ZYHYBRID-ALIAS: csrr t1, dddc
// CHECK-ZYHYBRID-INST: csrrs t2, dddc, zero
// CHECK-ZYHYBRID-ENC: encoding: [0xf3,0x23,0xf0,0x7b]
// CHECK-ZYHYBRID-ALIAS: csrr t2, dddc
csrrs t1, dddc, zero // no-zyhybrid-error:11 {{system register 'dddc' requires 'experimental-zyhybrid' to be enabled}}
csrrs t2, 0x7bf, zero
.endif

