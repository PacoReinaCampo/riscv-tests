# See LICENSE for license details.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  TEST_CASE(2, a0, 0x00ff00aa,
    li a1, 0x00ff55aa;
    li a2, 0x00005500;
    .word 0x40c5f533;
  );
#if __riscv_xlen == 64
  #define PERM16_RESULT 0x1122112211225500
#else
  #define PERM16_RESULT 0x11225500
#endif
  TEST_CASE(3, a0, PERM16_RESULT,
    li a1, 0x55001122;
    li a2, 1;
    .word 0x28c5e533;
  );
#if __riscv_xlen == 64
  TEST_CASE(4, a0, 0xabcd0123,
    li a1, 0xabcd0123456789ef;
    li a2, 0x0000000200000001;
    .word 0x28c58533;
  );
#endif

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

RVTEST_DATA_END
