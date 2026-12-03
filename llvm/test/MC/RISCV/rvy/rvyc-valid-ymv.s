// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-CAP,CHECK-CAP-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-CAP %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-CAP-ALIAS %s

// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-CAP,CHECK-CAP-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-CAP %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+zca --defsym=CAP_MODE=1 --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-CAP-ALIAS %s

// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zca --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INT,CHECK-INT-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid,+zca --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-INT %s

// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zca --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-INT,CHECK-INT-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+zca --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - \
// RUN:   | FileCheck --check-prefix=CHECK-INT %s

///
/// In RVY capability pointer mode, ymv compresses to c.ymv (for non-zero
/// registers), while integer moves (addi rd, rs1, 0 / add rd, x0, rs2) must
/// not compress because they clear capability metadata and tag.
///

// CHECK-CAP: c.ymv a1, a0
// CHECK-CAP-ALIAS: ymv a1, a0
// CHECK-CAP-ASM-SAME: # encoding: [0xaa,0x85]
// CHECK-INT: ymv a1, a0
// CHECK-INT-ASM-SAME: # encoding: [0xfb,0x05,0x05,0x06]
ymv a1, a0

// CHECK-CAP: ymv a1, zero
// CHECK-CAP-ALIAS: ymv a1, zero
// CHECK-CAP-ASM-SAME: # encoding: [0xfb,0x05,0x00,0x06]
// CHECK-INT: ymv a1, zero
// CHECK-INT-ASM-SAME: # encoding: [0xfb,0x05,0x00,0x06]
ymv a1, zero

// CHECK-CAP: ymv zero, a0
// CHECK-CAP-ALIAS: ymv zero, a0
// CHECK-CAP-ASM-SAME: # encoding: [0x7b,0x00,0x05,0x06]
// CHECK-INT: ymv zero, a0
// CHECK-INT-ASM-SAME: # encoding: [0x7b,0x00,0x05,0x06]
ymv zero, a0

// CHECK-CAP: addi a1, a0, 0
// CHECK-CAP-ALIAS: mv a1, a0
// CHECK-CAP-ASM-SAME: # encoding: [0x93,0x05,0x05,0x00]
// CHECK-INT: c.mv a1, a0
// CHECK-INT-ASM-SAME: # encoding: [0xaa,0x85]
addi a1, a0, 0

// CHECK-CAP: addi a1, a0, 0
// CHECK-CAP-ALIAS: mv a1, a0
// CHECK-CAP-ASM-SAME: # encoding: [0x93,0x05,0x05,0x00]
// CHECK-INT: c.mv a1, a0
// CHECK-INT-ASM-SAME: # encoding: [0xaa,0x85]
mv a1, a0

// CHECK-CAP: add a1, zero, a0
// CHECK-CAP-ALIAS: add a1, zero, a0
// CHECK-CAP-ASM-SAME: # encoding: [0xb3,0x05,0xa0,0x00]
// CHECK-INT: c.mv a1, a0
// CHECK-INT-ASM-SAME: # encoding: [0xaa,0x85]
add a1, zero, a0

// CHECK-CAP: add a1, a0, zero
// CHECK-CAP-ALIAS: add a1, a0, zero
// CHECK-CAP-ASM-SAME: # encoding: [0xb3,0x05,0x05,0x00]
// CHECK-INT: c.mv a1, a0
// CHECK-INT-ASM-SAME: # encoding: [0xaa,0x85]
add a1, a0, zero

.ifdef CAP_MODE
// CHECK-CAP: c.ymv a2, a0
// CHECK-CAP-ALIAS: ymv a2, a0
// CHECK-CAP-ASM-SAME: # encoding: [0x2a,0x86]
c.ymv a2, a0

/// c.ymv with rd=x0 is a HINT encoding (matching c.mv in RVI mode).
// CHECK-CAP: c.ymv zero, a0
// CHECK-CAP-ALIAS: c.ymv zero, a0
// CHECK-CAP-ASM-SAME: # encoding: [0x2a,0x80]
c.ymv zero, a0
.else
// CHECK-INT: c.mv a2, a0
// CHECK-INT-ASM-SAME: # encoding: [0x2a,0x86]
c.mv a2, a0

// CHECK-INT: c.mv zero, a0
// CHECK-INT-ASM-SAME: # encoding: [0x2a,0x80]
c.mv zero, a0
.endif
