# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

#ifndef TRANSACTION_TVM
#define TRANSACTION_TVM RVTEST_RV64U
#endif

TRANSACTION_TVM
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  li TESTNUM, 2
  la a0, cell
  li a1, 42
  .word 0x000002eb
  bnez t0, fail
  .word 0x0000336b
  li a2, 1
  bne t1, a2, fail
  sw a1, 0(a0)
  lw a2, 0(a0)
  bne a2, a1, fail
  .word 0x0000106b
  .word 0x0000336b
  bnez t1, fail
  lw a2, 0(a0)
  bne a2, a1, fail

  li TESTNUM, 3
  .word 0x000002eb
  bnez t0, aborted
  li a1, 43
  sw a1, 0(a0)
  .word 0x0070206b
  j fail
aborted:
  li a2, 0x00070001
  bne t0, a2, fail
  li a2, 42
  bne a1, a2, fail
  lw a3, 0(a0)
  bne a3, a2, fail
  .word 0x0000336b
  bnez t1, fail

  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  .balign 4
cell:
  .word 0
RVTEST_DATA_END
