# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li TESTNUM, 2
  li a0, -1
  .insn b 0x63, 2, a0, x0, 1f
  j fail
1:
  li TESTNUM, 3
  li a0, 7
  .insn b 0x63, 3, a0, x7, fail
  .insn b 0x63, 3, a0, x6, 1f
  j fail
1:

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

RVTEST_DATA_END
