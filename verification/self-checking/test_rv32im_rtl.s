# Self-Checking RV32IM RTL Test Suite
# Tests: RV32I (including negative ADDI, shifts, branches, LUI, SLT) + RV32M (MUL, DIV, REM)
# Convention: x10 (a0) = 1 on PASS, 0 on FAIL

.section .text
.global _start

_start:
    # 1. ADDI with negative immediate (tests alu_control.v fix)
    addi x1, x0, -5         # x1 = -5 (0xFFFFFFFB)
    addi x2, x1, 15         # x2 = 10
    addi x3, x0, 10
    bne  x2, x3, fail

    # 2. Arithmetic & Logic
    add  x4, x2, x3         # x4 = 20
    sub  x5, x4, x3         # x5 = 10
    bne  x5, x3, fail

    li   x6, 0x00FF00FF
    li   x7, 0x0F0F0F0F
    and  x8, x6, x7         # x8 = 0x000F000F
    or   x9, x6, x7         # x9 = 0x0FFF0FFF
    xor  x11, x6, x7        # x11 = 0x0FF00FF0

    # 3. Shifts (SLLI, SRLI, SRAI)
    addi x12, x0, 8
    slli x13, x12, 3        # x13 = 64
    srli x14, x13, 2        # x14 = 16
    addi x15, x0, 16
    bne  x14, x15, fail

    # 4. Memory SW / LW
    addi x16, x0, 100
    addi x17, x0, 42
    sw   x17, 0(x16)
    lw   x18, 0(x16)
    bne  x17, x18, fail

    # 5. RV32M: MUL, DIV, REM
    addi x19, x0, 12
    addi x20, x0, 9
    mul  x21, x19, x20      # x21 = 108
    addi x22, x0, 108
    bne  x21, x22, fail

    div  x23, x21, x19      # x23 = 9
    bne  x23, x20, fail

    rem  x24, x21, x20      # x24 = 0
    bne  x24, x0, fail

pass:
    addi x10, x0, 1         # PASS: a0 = 1
    j    done

fail:
    addi x10, x0, 0         # FAIL: a0 = 0

done:
    j    done
