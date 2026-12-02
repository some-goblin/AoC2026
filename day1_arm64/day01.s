.equ SYS_read,  0x3f
.equ SYS_write, 0x40
.equ SYS_exit,  0x5d

.equ STDIN,     0
.equ STDOUT,    1

.equ BUFF_SIZE, 100 * 1024 * 1024 // 100MB
.equ NL,        '\n'

len    .req x19
idx    .req x20
limit  .req x21
// result .req x22

.section .bss
buff:  .skip BUFF_SIZE

.text
.global _start
_start:
  // read:
  mov  x0, #STDIN
  ldr  x1, =buff
  ldr  x2, =BUFF_SIZE
  mov  x8, #SYS_read
  svc  #0

  // prepare values:
  mov  len, x0
  ldr  idx, =buff
  add  limit, idx, len

loop:
  cmp  idx, limit
  b.hs exit

  ldrb w23, [idx]
  cmp  w23, #NL
  b.eq next_line

  // write char:
  mov  x0, #STDOUT
  mov  x1, idx
  mov  x2, #1
  mov  x8, #SYS_write
  svc  #0

next_line:
  add  idx, idx, #1

  b    loop

  // write:
  // mov  x0, #STDOUT
  // ldr  x1, =buff
  // mov  x2, x19
  // mov  x8, #SYS_write
  // svc  #0

exit:
  mov  x0, #0
  mov  x8, #SYS_exit
  svc  #0
