.import input.S
.import crc32.S

.data
crc_out:
  .word 0

.text
.globl main

main:
  la a0, message
  lw a1, length_of_input_message
  la a2, crc_out
  jal ra, crc32

  la a0, crc_out
  jal ra, print_crc32

  # Exit
  add   a1, x0, x0
  addi  a0, x0, 17
  ecall
