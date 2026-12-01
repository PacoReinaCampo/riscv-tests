# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

#ifndef URET
#define URET 0x00200073
#endif

RVTEST_RV64U
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  li TESTNUM, 2
  .equ ustatus, 0x000
  .equ uie, 0x004
  .equ utvec, 0x005
  .equ uepc, 0x041
  .equ ucause, 0x042
  .equ uip, 0x044

#ifdef UFENCE_VMA
  .word UFENCE_VMA
#endif
  la a0, handler
  csrw utvec, a0
  csrwi uie, 1
  csrwi ustatus, 1
  li a3, 0
  csrwi uip, 1
resume:
  li a1, 1
  bne a3, a1, fail
  csrr a0, ustatus
  andi a0, a0, 1
  bne a0, a1, fail

  TEST_PASSFAIL

  .balign 4
handler:
  csrr a0, ucause
  li a1, 1
  slli a1, a1, __riscv_xlen - 1
  bne a0, a1, fail
  csrr a0, uepc
  la a1, resume
  bne a0, a1, fail
  csrr a0, ustatus
  li a1, 16
  bne a0, a1, fail
  csrwi uip, 0
  li a3, 1
  .word URET
  j fail

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

RVTEST_DATA_END
