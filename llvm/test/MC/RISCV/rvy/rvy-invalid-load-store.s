/// For RVY, the loads and stores with the zero register as the base are reserved
/// since this is an always-trapping encoding that may be reused in the future:
/// - Check that the assembler rejects zero reg base for capmode but allows it in integral pointer mode.
/// - Check that the disassembler with +experimental-y decodes zero reg base as invalid instructions.
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h --show-encoding < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+a,+zabha,+zacas,+zalasr,+h --verify %s
// RUN: llvm-mc --filetype=obj --triple=riscv32 --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h -o %t.rv32i.o < %s
// RUN: llvm-objdump -M no-aliases --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h -d --no-print-imm-hex %t.rv32i.o \
// RUN:   | FileCheck --check-prefix=CHECK %s
// RUN: llvm-objdump -M no-aliases --mattr=+experimental-y,+a,+zabha,+zacas,+zalasr,+h -d --no-print-imm-hex %t.rv32i.o \
// RUN:   | FileCheck --check-prefix=CHECK-CAP-MODE-DISASM %s

// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h --show-encoding --defsym=RV64=1 < %s \
// RUN:   | FileCheck --check-prefixes=CHECK-ASM,CHECK-ASM-64,CHECK,CHECK-64 %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+a,+zabha,+zacas,+zalasr,+h --defsym=RV64=1 --verify=expected,rv64 %s
// RUN: llvm-mc --filetype=obj --triple=riscv64 --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h --defsym=RV64=1 -o %t.rv64i.o < %s
// RUN: llvm-objdump -M no-aliases --mattr=+experimental-zyhybrid,+a,+zabha,+zacas,+zalasr,+h -d --no-print-imm-hex %t.rv64i.o \
// RUN:   | FileCheck --check-prefixes=CHECK,CHECK-64 %s
// RUN: llvm-objdump -M no-aliases --mattr=+experimental-y,+a,+zabha,+zacas,+zalasr,+h -d --no-print-imm-hex %t.rv64i.o \
// RUN:   | FileCheck --check-prefixes=CHECK-CAP-MODE-DISASM,CHECK-CAP-MODE-DISASM-64 %s

// CHECK: lb	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x05,0x00,0x01]
// CHECK-CAP-MODE-DISASM: 01000503 <unknown>
lb a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sb	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x23,0x08,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00a00823 <unknown>
sb a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lbu	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x45,0x00,0x01]
// CHECK-CAP-MODE-DISASM-NEXT: 01004503 <unknown>
lbu a0, 16(zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lh	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x15,0x00,0x01]
// CHECK-CAP-MODE-DISASM-NEXT: 01001503 <unknown>
lh a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sh	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x23,0x18,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00a01823 <unknown>
sh a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lhu	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x55,0x00,0x01]
// CHECK-CAP-MODE-DISASM-NEXT: 01005503 <unknown>
lhu a0, 16(zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lw	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x25,0x00,0x01]
// CHECK-CAP-MODE-DISASM-NEXT: 01002503 <unknown>
lw a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sw	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x23,0x28,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00a02823 <unknown>
sw a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lw	a0, 0(zero)
// CHECK-ASM-SAME: # encoding: [0x03,0x25,0x00,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00002503 <unknown>
lw a0, (zero) // expected-error:9 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sw	a0, 0(zero)
// CHECK-ASM-SAME: # encoding: [0x23,0x20,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00a02023 <unknown>
sw a0, (zero) // expected-error:9 {{register must be a GPR excluding zero (x0)}}
.ifdef RV64
// CHECK-64: lwu	a0, 16(zero)
// CHECK-ASM-64-SAME: # encoding: [0x03,0x65,0x00,0x01]
// CHECK-CAP-MODE-DISASM-64-NEXT: 01006503 <unknown>
lwu a0, 16(zero) // rv64-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: ld	a0, 16(zero)
// CHECK-ASM-64-SAME: # encoding:  [0x03,0x35,0x00,0x01]
// CHECK-CAP-MODE-DISASM-64-NEXT: 01003503 <unknown>
ld a0, 16(zero) // rv64-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: sd	a0, 16(zero)
// CHECK-ASM-64-SAME: # encoding: [0x23,0x38,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-64-NEXT: 00a03823 <unknown>
sd a0, 16(zero) // rv64-error:11 {{register must be a GPR excluding zero (x0)}}
.endif
// CHECK-NEXT: ly	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x7b,0x15,0x00,0x01]
// CHECK-CAP-MODE-DISASM-NEXT: 0100157b <unknown>
ly a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sy	a0, 16(zero)
// CHECK-ASM-SAME: # encoding: [0x7b,0x28,0xa0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00a0287b <unknown>
sy a0, 16(zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lr.w	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x25,0x00,0x10]
// CHECK-CAP-MODE-DISASM-NEXT: 1000252f <unknown>
lr.w a0, (zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sc.w	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x25,0xb0,0x18]
// CHECK-CAP-MODE-DISASM-NEXT: 18b0252f <unknown>
sc.w a0, a1, (zero) // expected-error:15 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amoadd.w	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x25,0xb0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00b0252f <unknown>
amoadd.w a0, a1, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lr.y	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x7b,0x35,0x00,0x10]
// CHECK-CAP-MODE-DISASM-NEXT: 1000357b <unknown>
lr.y a0, (zero) // expected-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sc.y	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x7b,0x35,0xb0,0x18]
// CHECK-CAP-MODE-DISASM-NEXT: 18b0357b <unknown>
sc.y a0, a1, (zero) // expected-error:15 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amoswap.y	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x7b,0x35,0xb0,0x08]
// CHECK-CAP-MODE-DISASM-NEXT: 08b0357b <unknown>
amoswap.y a0, a1, (zero) // expected-error:20 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amoadd.b	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x05,0xb0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00b0052f <unknown>
amoadd.b a0, a1, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amoadd.h	a0, a1, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x15,0xb0,0x00]
// CHECK-CAP-MODE-DISASM-NEXT: 00b0152f <unknown>
amoadd.h a0, a1, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amocas.b	a0, a2, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x05,0xc0,0x28]
// CHECK-CAP-MODE-DISASM-NEXT: 28c0052f <unknown>
amocas.b a0, a2, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amocas.h	a0, a2, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x15,0xc0,0x28]
// CHECK-CAP-MODE-DISASM-NEXT: 28c0152f <unknown>
amocas.h a0, a2, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amocas.w	a0, a2, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x25,0xc0,0x28]
// CHECK-CAP-MODE-DISASM-NEXT: 28c0252f <unknown>
amocas.w a0, a2, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: amocas.d	a0, a2, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x35,0xc0,0x28]
// CHECK-CAP-MODE-DISASM-NEXT: 28c0352f <unknown>
amocas.d a0, a2, (zero) // expected-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lb.aq	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x05,0x00,0x34]
// CHECK-CAP-MODE-DISASM-NEXT: 3400052f <unknown>
lb.aq a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lh.aq	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x15,0x00,0x34]
// CHECK-CAP-MODE-DISASM-NEXT: 3400152f <unknown>
lh.aq a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: lw.aq	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x25,0x00,0x34]
// CHECK-CAP-MODE-DISASM-NEXT: 3400252f <unknown>
lw.aq a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sb.rl	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x00,0xa0,0x3a]
// CHECK-CAP-MODE-DISASM-NEXT: 3aa0002f <unknown>
sb.rl a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sh.rl	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x10,0xa0,0x3a]
// CHECK-CAP-MODE-DISASM-NEXT: 3aa0102f <unknown>
sh.rl a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: sw.rl	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x2f,0x20,0xa0,0x3a]
// CHECK-CAP-MODE-DISASM-NEXT: 3aa0202f <unknown>
sw.rl a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hlv.b	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x45,0x00,0x60]
// CHECK-CAP-MODE-DISASM-NEXT: 60004573 <unknown>
hlv.b a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hlvx.hu	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x45,0x30,0x64]
// CHECK-CAP-MODE-DISASM-NEXT: 64304573 <unknown>
hlvx.hu a0, (zero) // expected-error:14 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hlvx.wu	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x45,0x30,0x68]
// CHECK-CAP-MODE-DISASM-NEXT: 68304573 <unknown>
hlvx.wu a0, (zero) // expected-error:14 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hsv.b	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x40,0xa0,0x62]
// CHECK-CAP-MODE-DISASM-NEXT: 62a04073 <unknown>
hsv.b a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hlv.y	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x45,0x00,0x70]
// CHECK-CAP-MODE-DISASM-NEXT: 70004573 <unknown>
hlv.y a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-NEXT: hsv.y	a0, (zero)
// CHECK-ASM-SAME: # encoding: [0x73,0x40,0xa0,0x72]
// CHECK-CAP-MODE-DISASM-NEXT: 72a04073 <unknown>
hsv.y a0, (zero) // expected-error:12 {{register must be a GPR excluding zero (x0)}}
.ifdef RV64
// CHECK-64: lr.d	a0, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x35,0x00,0x10]
// CHECK-CAP-MODE-DISASM-64-NEXT: 1000352f <unknown>
lr.d a0, (zero) // rv64-error:11 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: sc.d	a0, a1, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x35,0xb0,0x18]
// CHECK-CAP-MODE-DISASM-64-NEXT: 18b0352f <unknown>
sc.d a0, a1, (zero) // rv64-error:15 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: amoadd.d	a0, a1, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x35,0xb0,0x00]
// CHECK-CAP-MODE-DISASM-64-NEXT: 00b0352f <unknown>
amoadd.d a0, a1, (zero) // rv64-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: amocas.q	a0, a2, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x45,0xc0,0x28]
// CHECK-CAP-MODE-DISASM-64-NEXT: 28c0452f <unknown>
amocas.q a0, a2, (zero) // rv64-error:19 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: ld.aq	a0, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x35,0x00,0x34]
// CHECK-CAP-MODE-DISASM-64-NEXT: 3400352f <unknown>
ld.aq a0, (zero) // rv64-error:12 {{register must be a GPR excluding zero (x0)}}
// CHECK-64: sd.rl	a0, (zero)
// CHECK-ASM-64-SAME: # encoding: [0x2f,0x30,0xa0,0x3a]
// CHECK-CAP-MODE-DISASM-64-NEXT: 3aa0302f <unknown>
sd.rl a0, (zero) // rv64-error:12 {{register must be a GPR excluding zero (x0)}}
.endif
