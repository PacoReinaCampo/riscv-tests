# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

#ifndef SET_VL
#define SET_VL 0x00007057
#define ADD 0x00000057
#endif

RVTEST_RV64UV
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  li TESTNUM, 2
  li a1, 4
  .word SET_VL | (11 << 15) | (10 << 7)
  bne a0, a1, fail

  li TESTNUM, 3
  la a0, input
  .word 0x22050407
  .word ADD | (1 << 25) | (9 << 20) | (8 << 15) | (8 << 7)

  la a0, result
  .word 0x22050427
  la a1, expected
  la a2, result_end
1:
  lbu t0, 0(a0)
  lbu t1, 0(a1)
  bne t0, t1, fail
  addi a0, a0, 1
  addi a1, a1, 1
  bne a0, a2, 1b

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  .balign 16
input:
  .byte 1, 9, 2, 8, 3, 7, 4, 6
expected:
  .byte 10, 9, 10, 8, 10, 7, 10, 6
result:
  .zero result - expected
result_end:

RVTEST_DATA_END
