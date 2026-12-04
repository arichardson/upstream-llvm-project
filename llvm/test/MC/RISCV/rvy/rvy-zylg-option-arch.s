// RUN: llvm-mc --triple=riscv32 --mattr=+experimental-zyhybrid,+experimental-zylg,+experimental --verify %s
// RUN: llvm-mc --triple=riscv64 --mattr=+experimental-zyhybrid,+experimental-zylg,+experimental --verify %s

/// Disabling zyhybrid while zylg remains enabled is rejected (and rolled back).
.option arch, -zyhybrid // expected-error:16 {{'zylg' requires 'y' or 'zyhybrid' extension to also be specified}}

/// Because the failed directive rolled back, zyhybrid is still enabled.
ymoder a0, a1

/// Disabling both in the same directive succeeds.
.option arch, -zyhybrid, -zylg
ymoder a0, a1 // expected-error:1 {{instruction requires the following: 'Zyhybrid' (Hybrid Extension for RVI Compatibility)}}
