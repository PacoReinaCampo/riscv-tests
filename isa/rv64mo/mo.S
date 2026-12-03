# See LICENSE for license details.

#*****************************************************************************
# mo.S
#-----------------------------------------------------------------------------
#
# Test RvO instruction length, exceptions, and XLEN-dependent shifts.
#

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64M

RVTEST_CODE_BEGIN

  # o.jal t0, 8 must link to the end of the 64-bit instruction.
  li TESTNUM, 2
  la t1, jump_target
  .8byte 0x0000006f008002bf
jump_target:
  bne t0, t1, fail

  li TESTNUM, 3
  la s0, breakpoint
  li s1, CAUSE_BREAKPOINT
breakpoint:
  .8byte 0x000000730010003f # o.ebreak
  bnez s0, fail

  li TESTNUM, 4
  la s0, reserved_upper
  li s1, CAUSE_ILLEGAL_INSTRUCTION
reserved_upper:
  .8byte 0x800000330000003f # o.add with a nonzero reserved bit
  bnez s0, fail

  li TESTNUM, 5
#if __riscv_xlen == 32
  # All three shift-immediate encodings are reserved on RV32O,
  # even when the amount would fit in a five-bit immediate.
  li s1, CAUSE_ILLEGAL_INSTRUCTION
  la s0, shift_left
shift_left:
  .8byte 0x00000013001312bf # o.slli t0, t1, 1
  bnez s0, fail
  la s0, shift_arithmetic
shift_arithmetic:
  .8byte 0x00000013401352bf # o.srai t0, t1, 1
  bnez s0, fail
  la s0, shift_logical
shift_logical:
  .8byte 0x00000013001352bf # o.srli t0, t1, 1
  bnez s0, fail
#else
  li t1, -1
  li t2, 0x8000000000000000
  .8byte 0x0000001303f312bf # o.slli t0, t1, 63
  bne t0, t2, fail
  .8byte 0x0000001343f352bf # o.srai t0, t1, 63
  bne t0, t1, fail
  li t2, 1
  .8byte 0x0000001303f352bf # o.srli t0, t1, 63
  bne t0, t2, fail
#endif

  TEST_PASSFAIL

  .global mtvec_handler
mtvec_handler:
  csrr t0, mepc
  bne t0, s0, fail
  csrr t1, mcause
  bne t1, s1, fail
  li s0, 0
  addi t0, t0, 8
  csrw mepc, t0
  mret

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
