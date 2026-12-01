# See LICENSE for license details.

  .option norvc
  .section .text.init
  .globl _start
_start:
  la t0, trap
  csrw mtvec, t0
  .globl benchmark_begin
benchmark_begin:
  li a4, 19
  addi a5, a4, 23
  li a0, 3
  li t1, 42
  bne a5, t1, done

  la a1, invalid_register
  li a0, 5
invalid_register:
  .word 0x00100813
  j done

  .balign 4
trap:
  li a0, 7
  csrr t0, mcause
  li t1, 2
  bne t0, t1, done
  csrr t0, mepc
  bne t0, a1, done
  .globl benchmark_end
benchmark_end:
  li a0, 1
done:
  la t0, tohost
  sw a0, 0(t0)
1:
  j 1b

  .section .tohost,"aw",@progbits
  .balign 64
  .globl tohost
tohost: .dword 0
  .balign 64
  .globl fromhost
fromhost: .dword 0
