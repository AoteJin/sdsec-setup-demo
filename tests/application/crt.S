#include "riscv_test.h"

RVTEST_RV64S

.section .text.init

# RVTEST_CODE_BEGIN

.global _start
_start:

j _start;

la sp, __stack;


jal main;

RVTEST_PASS

RVTEST_DATA_BEGIN
.align 4

RVTEST_DATA_END
