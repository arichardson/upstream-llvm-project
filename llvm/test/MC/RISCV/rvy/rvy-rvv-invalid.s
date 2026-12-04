// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-y,+v --verify=expected,rvy %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-y,+v --verify=expected,rvy %s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+v --defsym=INT_MODE=1 --verify=expected,int %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+v --defsym=INT_MODE=1 --verify=expected,int %s

///
/// In RVY capability pointer mode, x0/zero/null is rejected as a base register
/// across all vector load and store classes:
///
.ifndef INT_MODE
vle8.v v8, (zero) // rvy-error:13 {{register must be a GPR excluding zero (x0)}}
vle32.v v8, 0(null) // rvy-error:15 {{register must be a GPR excluding zero (x0)}}
vlm.v v0, (zero) // rvy-error:12 {{register must be a GPR excluding zero (x0)}}
vl1re8.v v8, (zero) // rvy-error:15 {{register must be a GPR excluding zero (x0)}}
vl1r.v v8, (zero) // rvy-error:13 {{register must be a GPR excluding zero (x0)}}
vle8ff.v v8, (zero) // rvy-error:15 {{register must be a GPR excluding zero (x0)}}
vlse32.v v8, (zero), a1 // rvy-error:15 {{register must be a GPR excluding zero (x0)}}
vluxei8.v v8, (zero), v4 // rvy-error:16 {{register must be a GPR excluding zero (x0)}}
vloxei32.v v8, (zero), v4 // rvy-error:17 {{register must be a GPR excluding zero (x0)}}
vlseg2e8.v v8, (zero) // rvy-error:17 {{register must be a GPR excluding zero (x0)}}
vlseg2e8ff.v v8, (zero) // rvy-error:19 {{register must be a GPR excluding zero (x0)}}
vlsseg2e16.v v8, (zero), a1 // rvy-error:19 {{register must be a GPR excluding zero (x0)}}
vluxseg2ei8.v v8, (zero), v4 // rvy-error:20 {{register must be a GPR excluding zero (x0)}}
vloxseg2ei32.v v8, (zero), v4 // rvy-error:21 {{register must be a GPR excluding zero (x0)}}

vse8.v v24, (zero) // rvy-error:14 {{register must be a GPR excluding zero (x0)}}
vse32.v v24, 0(null) // rvy-error:16 {{register must be a GPR excluding zero (x0)}}
vsm.v v24, (zero) // rvy-error:13 {{register must be a GPR excluding zero (x0)}}
vs1r.v v24, (zero) // rvy-error:14 {{register must be a GPR excluding zero (x0)}}
vsse16.v v24, (zero), a1 // rvy-error:16 {{register must be a GPR excluding zero (x0)}}
vsuxei8.v v24, (zero), v4 // rvy-error:17 {{register must be a GPR excluding zero (x0)}}
vsoxei32.v v24, (zero), v4 // rvy-error:18 {{register must be a GPR excluding zero (x0)}}
vsseg2e8.v v24, (zero) // rvy-error:18 {{register must be a GPR excluding zero (x0)}}
vssseg2e16.v v24, (zero), a1 // rvy-error:20 {{register must be a GPR excluding zero (x0)}}
vsuxseg2ei8.v v24, (zero), v4 // rvy-error:21 {{register must be a GPR excluding zero (x0)}}
vsoxseg2ei32.v v24, (zero), v4 // rvy-error:22 {{register must be a GPR excluding zero (x0)}}
.endif

///
/// Non-zero offsets and non-GPR base registers are rejected in both modes:
///
vle8.v v8, 4(a0) // expected-error:12 {{optional integer offset must be 0}}
vse8.v v24, 4(a0) // expected-error:13 {{optional integer offset must be 0}}
vle8.v v8, (f0)
// rvy-error@-1:13 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:13 {{register must be a GPR}}
vse8.v v24, (f0)
// rvy-error@-1:14 {{register must be a GPR excluding zero (x0)}}
// int-error@-2:14 {{register must be a GPR}}
