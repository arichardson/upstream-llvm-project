/// Check the interaction of `.option` directives with ymodeswy/ymodeswi.

// RUN: split-file %s %t
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+c,+d,+experimental \
// RUN:   --filetype=obj %t/rv64.s -o %t/rv64.o
// RUN: llvm-objdump -d --show-all-symbols %t/rv64.o | FileCheck %t/rv64.s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+c,+f,+experimental \
// RUN:   --filetype=obj %t/rv32.s -o %t/rv32.o
// RUN: llvm-objdump -d --show-all-symbols %t/rv32.o | FileCheck %t/rv32.s
// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+c,+d,+experimental \
// RUN:   --verify=rv32 %t/invalid.s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+c,+d,+experimental --defsym=RV64=1 \
// RUN:   --verify=rv64 %t/invalid.s

//--- rv64.s
/// Start in RVI compatibility mode: C+D implies Zcd.
/// Switching to the current mode does not emit a new mapping symbol.
ymodeswi
// CHECK-LABEL: <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    ymodeswi
.option arch, -y

/// `.option pop` restores the mode from before `.option push`.
.option push
ymodeswy
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    nop
.option pop

/// `.option norvc` and `.option rvc` in capability pointer mode must not imply
/// Zcd until switching back to RVI compatibility mode.
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    nop
.option norvc
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_zicsr2p0_zyhybrid0p911>:
// CHECK-NEXT:    nop
.option rvc
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    nop

/// Mode switches can be combined with other extensions in a single directive.
.option arch, +y, -c, -zcy, -zca
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_zicsr2p0_zyhybrid0p911>:
// CHECK-NEXT:    nop
.option arch, -y, +c
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    nop

/// When C (and thus Zcy) is enabled, Zcmp/Zcmt are suspended in capability
/// pointer mode (where Zce is Zca+Zcb+Zcy) and restored on ymodeswi unless
/// explicitly disabled in the meantime.
.option arch, rv64i_zce_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    nop
.option arch, +zba
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911_zba1p0>:
// CHECK-NEXT:    ymodeswi
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0_zba1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911_zba1p0>:
// CHECK-NEXT:    nop
.option arch, -zcmp
ymodeswi
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zcmt1p0_zba1p0>:
// CHECK-NEXT:    nop

/// Zce without C still implies Zcy in capability pointer mode (suspending
/// Zcmp/Zcmt and restoring them on ymodeswi).
.option arch, rv64i_zce_d_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswy
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    nop

/// Without C, Zce, or Zcy, Zca/Zcmp/Zcmt stay enabled in capability pointer
/// mode and do not imply C or Zcy.
.option arch, rv64i_d_zca_zcmp_zcmt_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswy
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    nop

/// Without Zcy, Zca+Zcd stays active across mode switches without enabling Zcy.
.option arch, rv64y0p911_zca_zcd_zyhybrid0p911
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    ymodeswi
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0>:
// CHECK-NEXT:    nop

/// On RV64Y, Zca+Zcb+Zcy synthesizes Zce (without Zcmp/Zcmt). Switching to RVI
/// mode must clear RV64Y Zce instead of letting it imply Zcmp/Zcmt (which would
/// conflict with Zcd or invent Zicsr/Zcmp/Zcmt).
.option arch, rv64y0p911_c_d_zcb_zyhybrid0p911
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zcd1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    nop

.option arch, rv64y0p911_zca_zcb_zcy0p911_zyhybrid0p911
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_c2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_c2p0_zyhybrid0p911_zca1p0_zcb1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_c2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    nop

/// Disabling Zce in capability mode prevents suspended RVI Zcmp/Zcmt from
/// being restored on ymodeswi.
.option arch, rv64i_zce_d_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswy
.option arch, -zce
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv64i2p1_f2p2_d2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0>:
// CHECK-NEXT:    nop
// CHECK-EMPTY:

//--- rv32.s
/// Zcd is compatible with RV32Y, so only Zcf is suspended when Zcy is enabled.
.option arch, +d
ymodeswy
// CHECK-LABEL: <$xrv32i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0_zcf1p0>:
// CHECK-NEXT:    ymodeswy
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_f2p2_d2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcd1p0_zcf1p0>:
// CHECK-NEXT:    nop

/// When C (and thus Zcy) is enabled, Zclsd is suspended and restored unless its
/// Zilsd prerequisite has been disabled by the time we switch back to RVI mode.
.option arch, rv32i_zclsd_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_c2p0_zilsd1p0_zyhybrid0p911_zca1p0_zclsd1p0>:
// CHECK-NEXT:    ymodeswy
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_c2p0_zilsd1p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_c2p0_zilsd1p0_zyhybrid0p911_zca1p0_zclsd1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_c2p0_zilsd1p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    nop
.option arch, -zilsd
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_c2p0_zyhybrid0p911_zca1p0_zcy0p911>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_c2p0_zyhybrid0p911_zca1p0>:
// CHECK-NEXT:    nop

/// Without C or Zcy (e.g. F without Zcf), Zclsd stays enabled in capability
/// pointer mode and C is not implied.
.option arch, rv32i_zclsd_f_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_f2p2_zicsr2p0_zilsd1p0_zyhybrid0p911_zca1p0_zclsd1p0>:
// CHECK-NEXT:    ymodeswy
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_f2p2_zicsr2p0_zilsd1p0_zyhybrid0p911_zca1p0_zclsd1p0>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_f2p2_zicsr2p0_zilsd1p0_zyhybrid0p911_zca1p0_zclsd1p0>:
// CHECK-NEXT:    nop

/// On RV32, Zce/Zcmp/Zcmt stay enabled in capability pointer mode. When C is
/// also active (via Zca+Zcf on RV32F), Zcy is implied and Zcf is suspended;
/// disabling C, Zcy, and Zce in capability mode prevents Zcf from being restored.
.option arch, rv32i_zce_f_zyhybrid0p911
ymodeswy
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_f2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcf1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswy
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_f2p2_c2p0_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zce1p0_zcmp1p0_zcmt1p0_zcy0p911>:
// CHECK-NEXT:    nop
.option arch, -c, -zcy, -zce
ymodeswi
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32y0p911_f2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    ymodeswi
nop
// CHECK-EMPTY:
// CHECK-NEXT:  <$xrv32i2p1_f2p2_zicsr2p0_zyhybrid0p911_zca1p0_zcb1p0_zcmp1p0_zcmt1p0>:
// CHECK-NEXT:    nop
// CHECK-EMPTY:

//--- invalid.s
/// Extensions that conflict with RVY/Zcy cannot be enabled in capability pointer mode.
ymodeswy
.ifdef RV64
.option arch, +zcd // rv64-error:16 {{'zcd' and 'zcy' extensions are incompatible}}
.option arch, +zcmp // rv64-error:16 {{'zcmp' and 'zcy' extensions are incompatible}}
.option arch, +zcmt // rv64-error:16 {{'zcmt' and 'zcy' extensions are incompatible}}

/// Failed multi-argument .option arch rolls back earlier mode switches.
ymodeswi
.option arch, +y, +zcd // rv64-error:20 {{'zcd' and 'zcy' extensions are incompatible}}
c.fld fa0, 0(a0)

/// .option rvc rejects conflicting Zcmp+Zcy combinations and rolls back.
.option arch, rv64y0p911_zcmp_zyhybrid0p911
.option rvc // rv64-error:9 {{'zcmp' and 'zcy' extensions are incompatible}}
c.ly a0, 0(a1)
// rv64-error@-1:1 {{invalid instruction, any one of the following would fix this:}}
// rv64-note@-2:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions), RV32I Base Instruction Set}}
// rv64-note@-3:1 {{instruction requires the following: 'Zcy' (Compressed Capability Load and Store Instructions)}}
.else
.option arch, +zcf // rv32-error:16 {{'zcf' and 'zcy' extensions are incompatible}}
.option arch, +zclsd // rv32-error:16 {{'zclsd' and 'zcy' extensions are incompatible}}
.endif
