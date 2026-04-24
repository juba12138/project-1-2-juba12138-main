.data
poly: .word 0xEDB88320
table: .space 1024
hex_chars: .asciiz "0123456789ABCDEF"

.text
## You only need to implement this function. 
## You can add helper functions if you want, 
## but they are not necessary.
.globl crc32
crc32:
  addi sp, sp, -20
  sw s0, 0(sp)
  sw s1, 4(sp)
  sw s2, 8(sp)
  sw s3, 12(sp)
  sw ra, 16(sp)

  la t0, table
  la t1, poly
  lw t1, 0(t1)
  li s0, 0

step0_outerloop:
  li t4, 256
  beq s0, t4, step1 ## s0=i
  mv s1, s0          ## item=s1, item=i
  addi s0, s0, 1     ## i++
  li s2, 0           ## s2=j, j=0

step0_innerloop:
  li t4, 8
  beq s2, t4, step0_innerloop_end
  addi s2, s2, 1     ## j++
  andi t2, s1, 1
  li t4, 1
  beq t2, t4, bit1
  srli s1, s1, 1
  j step0_innerloop

bit1:
  srli s1, s1, 1
  xor s1, s1, t1
  j step0_innerloop

step0_innerloop_end:
  sw s1, 0(t0)     ## table[i]=item
  addi t0, t0, 4
  j step0_outerloop

step1:
  li s3, 0xFFFFFFFF   ## s3=crc_register, initialize

## a0=message(address)
## a1=length_of_input_message(word)

  la t0, table
  mv t1, a0
  mv t2, a1

step2_loop:
  beq t2, x0, step2_loop_end
  lb s0, 0(t1)       ## s0=current_byte, current_byte=bytes[i]
  andi s1, s3, 0xFF  
  xor s1, s1, s0     ## s1=index
  srli s3, s3, 8     ## crc_shifted=crc_register >> 8
  slli s1, s1, 2
  add s1, s1, t0
  lw t3, 0(s1)       ## t3=table_value
  xor s3, s3, t3

  addi t1, t1, 1
  addi t2, t2, -1
  j step2_loop

step2_loop_end:
  li t4, 0xFFFFFFFF
  xor t4, t4, s3
  sw t4, 0(a2)

  lw s0, 0(sp)
  lw s1, 4(sp)
  lw s2, 8(sp)
  lw s3, 12(sp)
  lw ra, 16(sp)
  addi sp, sp, 20
  jr ra


## Don't modify this function!!!
.globl print_crc32
print_crc32:
  mv t0, a0
  addi t1, t0, 4
  la t2, hex_chars
print_loop:
  bge t0, t1, print_done
  lb t3, 0(t0)
  srli t4, t3, 4
  andi t4, t4, 0xf
  add t4, t2, t4
  lb a1, 0(t4)
  li a0, 11
  ecall
  andi t4, t3, 0xf
  add t4, t2, t4
  lb a1, 0(t4)
  li a0, 11
  ecall
  addi t0, t0, 1
  j print_loop
print_done:
  ret
