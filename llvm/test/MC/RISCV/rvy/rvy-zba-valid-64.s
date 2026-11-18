// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zba --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-y,+zba --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - | FileCheck %s --check-prefix=CHECK
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zba --riscv-no-aliases --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK,CHECK-ASM %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+zba --riscv-add-build-attributes < %s \
// RUN:   | llvm-objdump -M no-aliases -d --no-print-imm-hex - | FileCheck %s --check-prefix=CHECK

slli.uw t0, t1, 0
// CHECK: slli.uw	t0, t1, 0
// CHECK-ASM-SAME: # encoding: [0x9b,0x12,0x03,0x08]
add.uw t0, t1, t2
// CHECK: add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xbb,0x02,0x73,0x08]
zext.w t0, t1
// CHECK: add.uw	t0, t1, zero
// CHECK-ASM-SAME: # encoding: [0xbb,0x02,0x03,0x08]
sh1add.uw t0, t1, t2
// CHECK: sh1add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xbb,0x22,0x73,0x20]
sh2add.uw t0, t1, t2
// CHECK: sh2add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xbb,0x42,0x73,0x20]
sh3add.uw t0, t1, t2
// CHECK: sh3add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xbb,0x62,0x73,0x20]

ysh4add t0, t1, t2
// CHECK: ysh4add	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x3a]
ysh1add.uw t0, t1, t2
// CHECK: ysh1add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x4a]
ysh2add.uw t0, t1, t2
// CHECK: ysh2add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x5a]
ysh3add.uw t0, t1, t2
// CHECK: ysh3add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x6a]
ysh4add.uw t0, t1, t2
// CHECK: ysh4add.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x7a]
yadd.uw t0, t1, t2
// CHECK: yadd.uw	t0, t1, t2
// CHECK-ASM-SAME: # encoding: [0xfb,0x02,0x73,0x8a]
ysh4add a0, zero, a1
// CHECK: ysh4add	a0, zero, a1
// CHECK-ASM-SAME: # encoding: [0x7b,0x05,0xb0,0x3a]
ysh1add.uw a0, zero, a1
// CHECK: ysh1add.uw	a0, zero, a1
// CHECK-ASM-SAME: # encoding: [0x7b,0x05,0xb0,0x4a]
ysh2add.uw a0, a1, zero
// CHECK: ysh2add.uw	a0, a1, zero
// CHECK-ASM-SAME: # encoding: [0x7b,0x85,0x05,0x5a]
ysh3add.uw zero, a0, a1
// CHECK: ysh3add.uw	zero, a0, a1
// CHECK-ASM-SAME: # encoding: [0x7b,0x00,0xb5,0x6a]
ysh4add.uw a0, a1, a2
// CHECK: ysh4add.uw	a0, a1, a2
// CHECK-ASM-SAME: # encoding: [0x7b,0x85,0xc5,0x7a]
yadd.uw a0, a1, a2
// CHECK: yadd.uw	a0, a1, a2
// CHECK-ASM-SAME: # encoding: [0x7b,0x85,0xc5,0x8a]
