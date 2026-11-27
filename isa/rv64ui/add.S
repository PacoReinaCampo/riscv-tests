# See LICENSE for license details.

#*****************************************************************************
# add.S
#-----------------------------------------------------------------------------
#
# Test add instruction.
#

#include "riscv_test.h"
#include "test_macros.h"

#ifdef RVTEST_RVO
#define ADD_INSN o.add
#else
#define ADD_INSN add
#endif

RVTEST_RV64U
RVTEST_CODE_BEGIN

  #-------------------------------------------------------------
  # Arithmetic tests
  #-------------------------------------------------------------

  TEST_RR_OP( 2,  ADD_INSN, 0x00000000, 0x00000000, 0x00000000 );
  TEST_RR_OP( 3,  ADD_INSN, 0x00000002, 0x00000001, 0x00000001 );
  TEST_RR_OP( 4,  ADD_INSN, 0x0000000a, 0x00000003, 0x00000007 );

  TEST_RR_OP( 5,  ADD_INSN, 0xffffffffffff8000, 0x0000000000000000, 0xffffffffffff8000 );
  TEST_RR_OP( 6,  ADD_INSN, 0xffffffff80000000, 0xffffffff80000000, 0x00000000 );
  TEST_RR_OP( 7,  ADD_INSN, 0xffffffff7fff8000, 0xffffffff80000000, 0xffffffffffff8000 );

  TEST_RR_OP( 8,  ADD_INSN, 0x0000000000007fff, 0x0000000000000000, 0x0000000000007fff );
  TEST_RR_OP( 9,  ADD_INSN, 0x000000007fffffff, 0x000000007fffffff, 0x0000000000000000 );
  TEST_RR_OP( 10, ADD_INSN, 0x0000000080007ffe, 0x000000007fffffff, 0x0000000000007fff );

  TEST_RR_OP( 11, ADD_INSN, 0xffffffff80007fff, 0xffffffff80000000, 0x0000000000007fff );
  TEST_RR_OP( 12, ADD_INSN, 0x000000007fff7fff, 0x000000007fffffff, 0xffffffffffff8000 );

  TEST_RR_OP( 13, ADD_INSN, 0xffffffffffffffff, 0x0000000000000000, 0xffffffffffffffff );
  TEST_RR_OP( 14, ADD_INSN, 0x0000000000000000, 0xffffffffffffffff, 0x0000000000000001 );
  TEST_RR_OP( 15, ADD_INSN, 0xfffffffffffffffe, 0xffffffffffffffff, 0xffffffffffffffff );

  TEST_RR_OP( 16, ADD_INSN, 0x0000000080000000, 0x0000000000000001, 0x000000007fffffff );

  #-------------------------------------------------------------
  # Source/Destination tests
  #-------------------------------------------------------------

  TEST_RR_SRC1_EQ_DEST( 17, ADD_INSN, 24, 13, 11 );
  TEST_RR_SRC2_EQ_DEST( 18, ADD_INSN, 25, 14, 11 );
  TEST_RR_SRC12_EQ_DEST( 19, ADD_INSN, 26, 13 );

  #-------------------------------------------------------------
  # Bypassing tests
  #-------------------------------------------------------------

  TEST_RR_DEST_BYPASS( 20, 0, ADD_INSN, 24, 13, 11 );
  TEST_RR_DEST_BYPASS( 21, 1, ADD_INSN, 25, 14, 11 );
  TEST_RR_DEST_BYPASS( 22, 2, ADD_INSN, 26, 15, 11 );

  TEST_RR_SRC12_BYPASS( 23, 0, 0, ADD_INSN, 24, 13, 11 );
  TEST_RR_SRC12_BYPASS( 24, 0, 1, ADD_INSN, 25, 14, 11 );
  TEST_RR_SRC12_BYPASS( 25, 0, 2, ADD_INSN, 26, 15, 11 );
  TEST_RR_SRC12_BYPASS( 26, 1, 0, ADD_INSN, 24, 13, 11 );
  TEST_RR_SRC12_BYPASS( 27, 1, 1, ADD_INSN, 25, 14, 11 );
  TEST_RR_SRC12_BYPASS( 28, 2, 0, ADD_INSN, 26, 15, 11 );

  TEST_RR_SRC21_BYPASS( 29, 0, 0, ADD_INSN, 24, 13, 11 );
  TEST_RR_SRC21_BYPASS( 30, 0, 1, ADD_INSN, 25, 14, 11 );
  TEST_RR_SRC21_BYPASS( 31, 0, 2, ADD_INSN, 26, 15, 11 );
  TEST_RR_SRC21_BYPASS( 32, 1, 0, ADD_INSN, 24, 13, 11 );
  TEST_RR_SRC21_BYPASS( 33, 1, 1, ADD_INSN, 25, 14, 11 );
  TEST_RR_SRC21_BYPASS( 34, 2, 0, ADD_INSN, 26, 15, 11 );

  TEST_RR_ZEROSRC1( 35, ADD_INSN, 15, 15 );
  TEST_RR_ZEROSRC2( 36, ADD_INSN, 32, 32 );
  TEST_RR_ZEROSRC12( 37, ADD_INSN, 0 );
  TEST_RR_ZERODEST( 38, ADD_INSN, 16, 30 );

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  TEST_DATA

RVTEST_DATA_END
