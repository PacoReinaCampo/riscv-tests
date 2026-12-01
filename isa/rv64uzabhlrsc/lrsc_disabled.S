# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li TESTNUM, 2
  la a0, cell
disabled_lr:
  .word 0x1405062f
  j fail

  TEST_PASSFAIL

mtvec_handler:
  li a0, 5
  csrr a1, mcause
  li a2, CAUSE_ILLEGAL_INSTRUCTION
  bne a1, a2, 1f
  csrr a1, mepc
  la a2, disabled_lr
  bne a1, a2, 1f
  .globl benchmark_end
benchmark_end:
  li a0, 1
1:
  mv TESTNUM, a0
  j write_tohost

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  .balign 4
cell:
  .byte 0x80, 0x81
  .half 0x8001

RVTEST_DATA_END
