// RUN: split-file %s %t
// RUN: llvm-mc %t/valid.s --triple=riscv32 --mattr=+experimental-y,+experimental-zybndsrdw -M no-aliases --show-encoding \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK %t/valid.s
// RUN: llvm-mc %t/valid.s --triple=riscv64 --mattr=+experimental-y,+experimental-zybndsrdw -M no-aliases --show-encoding \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK %t/valid.s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+experimental-zybndsrdw < %t/valid.s \
// RUN:   | llvm-objdump --mattr=+experimental-y,+experimental-zybndsrdw -M no-aliases -d -r - \
// RUN:   | FileCheck --check-prefix=CHECK %t/valid.s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+experimental-zybndsrdw < %t/valid.s \
// RUN:   | llvm-objdump --mattr=+experimental-y,+experimental-zybndsrdw -M no-aliases -d -r - \
// RUN:   | FileCheck --check-prefix=CHECK %t/valid.s
// RUN: llvm-mc %t/valid.s --triple=riscv32 --mattr=+experimental-zyhybrid,+experimental-zybndsrdw -M no-aliases --show-encoding \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK %t/valid.s
// RUN: llvm-mc %t/valid.s --triple=riscv64 --mattr=+experimental-zyhybrid,+experimental-zybndsrdw -M no-aliases --show-encoding \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK %t/valid.s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid,+experimental-zybndsrdw < %t/valid.s \
// RUN:   | llvm-objdump --mattr=+experimental-zyhybrid,+experimental-zybndsrdw -M no-aliases -d -r - \
// RUN:   | FileCheck --check-prefix=CHECK %t/valid.s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+experimental-zybndsrdw < %t/valid.s \
// RUN:   | llvm-objdump --mattr=+experimental-zyhybrid,+experimental-zybndsrdw -M no-aliases -d -r - \
// RUN:   | FileCheck --check-prefix=CHECK %t/valid.s
// RUN: llvm-mc %t/valid.s --triple=riscv32 --mattr=+experimental-y --verify
// RUN: llvm-mc %t/valid.s --triple=riscv64 --mattr=+experimental-zyhybrid --verify
// RUN: llvm-mc %t/invalid.s --triple=riscv32 --mattr=+experimental-y,+experimental-zybndsrdw --verify
// RUN: llvm-mc %t/invalid.s --triple=riscv64 --mattr=+experimental-y,+experimental-zybndsrdw --verify
// RUN: not llvm-mc --disassemble --triple=riscv32 --mattr=+experimental-y %t/disasm-invalid.txt 2>&1 \
// RUN:   | FileCheck %t/disasm-invalid.txt
// RUN: not llvm-mc --disassemble --triple=riscv64 --mattr=+experimental-zyhybrid %t/disasm-invalid.txt 2>&1 \
// RUN:   | FileCheck %t/disasm-invalid.txt

//--- valid.s
// CHECK: ybndsrdw a0, a1, a2
// CHECK-ASM-SAME: encoding: [0x7b,0x85,0xc5,0x66]
ybndsrdw a0, a1, a2 // expected-error:1 {{instruction requires the following: 'Zybndsrdw' (CHERI Bounding to Representable Lengths)}}
// CHECK-NEXT: ybndsrdw zero, zero, zero
// CHECK-ASM-SAME: encoding: [0x7b,0x00,0x00,0x66]
ybndsrdw zero, zero, zero // expected-error:1 {{instruction requires the following: 'Zybndsrdw' (CHERI Bounding to Representable Lengths)}}
// CHECK-NEXT: ybndsrdw zero, zero, zero
// CHECK-ASM-SAME: encoding: [0x7b,0x00,0x00,0x66]
ybndsrdw null, null, zero // expected-error:1 {{instruction requires the following: 'Zybndsrdw' (CHERI Bounding to Representable Lengths)}}

//--- invalid.s
ybndsrdw a0, a1, 16 // expected-error:18 {{register must be a GPR}}
ybndsrdw a0, a1, null // expected-error:18 {{register must be a GPR}}
ybndsrdw a0, a1 // expected-error:16 {{too few operands for instruction}}

//--- disasm-invalid.txt
[0x7b,0x85,0xc5,0x66]
# CHECK: warning: invalid instruction encoding
