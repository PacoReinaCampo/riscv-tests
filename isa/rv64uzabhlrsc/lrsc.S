# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li TESTNUM, 2
  la a0, cell
  li a1, 0x11223344
  .word 0x1405062f
  .word 0x1ab506af
  li t0, -128
  bne a2, t0, fail
  bnez a3, fail
  lbu a2, 0(a0)
  li t0, 0x44
  bne a2, t0, fail
  lbu a2, 1(a0)
  li t0, 0x81
  bne a2, t0, fail

  li TESTNUM, 3
  addi a0, a0, 2
  .word 0x1405162f
  .word 0x1ab516af
  li t0, -32767
  bne a2, t0, fail
  bnez a3, fail
  lhu a2, 0(a0)
  li t0, 0x3344
  bne a2, t0, fail

  li TESTNUM, 4
  li a1, 0
  .word 0x18b516af
  beqz a3, fail
  lhu a2, 0(a0)
  bne a2, t0, fail

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  .balign 4
cell:
  .byte 0x80, 0x81
  .half 0x8001

RVTEST_DATA_END
