# See LICENSE for license details.

#*****************************************************************************
# aes64es.S
#-----------------------------------------------------------------------------
#
# Test the AES substitution of zero bytes.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  MICRO_TEST_BEGIN

  TEST_CASE( 2, a0, 0x6363636363636363, aes64es a0, zero, zero );

  sd a0, result, t0

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  .balign 8
result:
  .dword 0
result_end:

RVTEST_DATA_END
