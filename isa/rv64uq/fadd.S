# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64UF
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  TEST_CASE(2, a0, 42,
    li a0, 17;
    li a1, 25;
    .word 0xd6050053;
    .word 0xd60580d3;
    .word 0x06100153;
    .word 0xc6010553;
  );
#ifdef RISCV_TEST_MICRO
  sd a0, result, t0
#endif

  TEST_CASE(3, a0, 0, frflags a0);

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

#ifdef RISCV_TEST_MICRO
  .balign 8
result:
  .dword 0
result_end:
#endif

RVTEST_DATA_END
