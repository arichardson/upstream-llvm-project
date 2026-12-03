// RUN: split-file %s %t
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zca --verify=cap %t/modes.s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zca --verify=cap %t/modes.s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zca --defsym=INT_MODE=1 --verify=int %t/modes.s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zca --defsym=INT_MODE=1 --verify=int %t/modes.s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y --verify=no-zca %t/missing-ext.s
// RUN: llvm-mc --triple=riscv64 --mattr=+zca --verify=no-y %t/missing-ext.s

//--- modes.s
c.mv a0, zero
// cap-error@-1:1 {{invalid instruction}}
// int-error@-2:10 {{register must be a GPR excluding zero (x0)}}

c.ymv zero, zero
// cap-error@-1:13 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:1 {{invalid instruction}}

c.ymv a0, zero
// cap-error@-1:11 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:1 {{invalid instruction}}

c.ymv f0, a0
// cap-error@-1:7 {{register must be a GPR}}
// int-error@-2:1 {{invalid instruction}}

c.ymv a0, f0
// cap-error@-1:11 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:1 {{invalid instruction}}

.ifdef INT_MODE
c.ymv a0, a1 // int-error:1 {{instruction requires the following: RVY capability pointer mode}}
.else
c.mv a0, a1 // cap-error:1 {{instruction requires the following: RVI integral pointer mode}}
.endif

//--- missing-ext.s
c.ymv a0, a1
// no-zca-error@-1:1 {{instruction requires the following: 'C' (Compressed Instructions) or 'Zca' (part of the C extension, excluding compressed floating point loads/stores)}}
// no-y-error@-2:1 {{instruction requires the following: RVY capability pointer mode}}
