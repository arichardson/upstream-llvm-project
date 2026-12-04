// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+zicbom,+zicboz,+zicbop --verify=expected,rvy %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+zicbom,+zicboz,+zicbop --verify=expected,rvy %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+zicbom,+zicboz,+zicbop --defsym=INT_MODE=1 --verify=expected,int %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+zicbom,+zicboz,+zicbop --defsym=INT_MODE=1 --verify=expected,int %s

///
/// In RVY capability pointer mode, x0/zero/null is rejected as a base register:
///
.ifndef INT_MODE
cbo.clean (zero) // rvy-error:12 {{register must be a GPR excluding zero (x0)}}
cbo.clean 0(null) // rvy-error:13 {{register must be a GPR excluding zero (x0)}}
cbo.flush (zero) // rvy-error:12 {{register must be a GPR excluding zero (x0)}}
cbo.inval (zero) // rvy-error:12 {{register must be a GPR excluding zero (x0)}}
cbo.zero (zero) // rvy-error:11 {{register must be a GPR excluding zero (x0)}}
prefetch.i 0(zero) // rvy-error:14 {{register must be a GPR excluding zero (x0)}}
prefetch.r 32(null) // rvy-error:15 {{register must be a GPR excluding zero (x0)}}
prefetch.w -32(x0) // rvy-error:16 {{register must be a GPR excluding zero (x0)}}
.endif

///
/// Non-zero offsets and invalid operands are rejected in both modes:
///
cbo.clean 1(t0) // expected-error:11 {{optional integer offset must be 0}}
cbo.flush 2(t0) // expected-error:11 {{optional integer offset must be 0}}
cbo.inval 3(t0) // expected-error:11 {{optional integer offset must be 0}}
cbo.zero 1(t0) // expected-error:10 {{optional integer offset must be 0}}

cbo.clean (f0)
// rvy-error@-1:12 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:12 {{register must be a GPR}}
cbo.zero (f0)
// rvy-error@-1:11 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:11 {{register must be a GPR}}
prefetch.i 0(f0)
// rvy-error@-1:14 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:14 {{register must be a GPR}}

prefetch.i 16(t0) // expected-error:12 {{immediate must be a multiple of 32 bytes in the range [-2048, 2016]}}
prefetch.r 2048(t0) // expected-error:12 {{immediate must be a multiple of 32 bytes in the range [-2048, 2016]}}
prefetch.w -2080(t0) // expected-error:12 {{immediate must be a multiple of 32 bytes in the range [-2048, 2016]}}
