# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64UF
RVTEST_CODE_BEGIN

  TEST_CASE(2, a0, 42,
    li a0, 17;
    li a1, 25;
    .word 0xd6050053;
    .word 0xd60580d3;
    .word 0x06100153;
    .word 0xc6010553;
  );
  TEST_CASE(3, a0, 0, frflags a0);

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

RVTEST_DATA_END
