# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  TEST_CASE(2, a2, 0x8001,
    la a0, indexed_data;
    li a1, 2;
    .insn r 0x2f, 5, 0x48, a2, a1, a0;
  );

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  .balign 2
indexed_data:
  .half 0xabcd, 0x8001

RVTEST_DATA_END
