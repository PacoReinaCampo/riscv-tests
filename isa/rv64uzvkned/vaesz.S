# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

#ifndef SET_VL
#define SET_VL 0x00007057
#define AES 0xa693a477
#define AES_LENGTH 4
#endif

RVTEST_RV64UV
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  li TESTNUM, 2
  li a1, 4
  .word SET_VL | (0x10 << 20) | (11 << 15) | (10 << 7)
  bne a0, a1, fail

  li TESTNUM, 3
  la a0, input
  .word 0x22056407
  .2byte AES & 0xffff
  .2byte (AES >> 16) & 0xffff
#if AES_LENGTH == 6
  .2byte (AES >> 32) & 0xffff
#endif

  la a0, result
  .word 0x02056427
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
  .word 0x00112233, 0x00010203, 0x44556677, 0x04050607
  .word 0x8899aabb, 0x08090a0b, 0xccddeeff, 0x0c0d0e0f
expected:
  .word 0x00102030, 0x40506070, 0x8090a0b0, 0xc0d0e0f0
result:
  .zero result - expected
result_end:

RVTEST_DATA_END
