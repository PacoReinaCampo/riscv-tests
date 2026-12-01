# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  TEST_CASE(2, a0, 0x01008000,
    li a1, 0x00ff7fff;
    li a2, 0x01010101;
    .word 0x84c5853b;
  );

#ifdef RISCV_TEST_MICRO
  sd a0, result, t0
#endif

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
