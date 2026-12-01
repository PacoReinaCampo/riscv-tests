# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64M
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  li TESTNUM, 2
  .word 0xbc000173
  la a0, machine_trap
  csrw mtvec, a0
  la a0, resume
  csrw mepc, a0
  li a0, MSTATUS_MPP | MSTATUS_MIE
  csrc mstatus, a0
  li a0, MSTATUS_MPIE
  csrs mstatus, a0
  .word 0xbc000073
  j fail
resume:
  ecall
  j fail

  .balign 4
machine_trap:
  li TESTNUM, 5
  csrr a0, mcause
  li a1, CAUSE_USER_ECALL
  bne a0, a1, write_tohost
  csrr a0, mepc
  la a1, resume
  bne a0, a1, write_tohost
  csrr a0, mstatus
  li a1, MSTATUS_MPIE
  and a0, a0, a1
  bne a0, a1, write_tohost
  li TESTNUM, 1
  MICRO_TEST_END
#ifndef RISCV_TEST_MICRO
  .globl benchmark_end
benchmark_end:
#endif
  j write_tohost

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

RVTEST_DATA_END
