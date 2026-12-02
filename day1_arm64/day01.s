.equ SYS_read,  0x3f
.equ SYS_write, 0x40
.equ SYS_exit,  0x5d

.equ STDIN,     0
.equ STDOUT,    1

.equ BUFF_SIZE, 100

.section .bss
buff:  .skip BUFF_SIZE

.text
.global _start
_start:
  // read:
  mov  x0, #STDIN
  ldr  x1, =buff
  mov  x2, #BUFF_SIZE
  mov  x8, #SYS_read
  svc  #0
  mov  x19, x0            // save len

  // write:
  mov  x0, #STDOUT
  ldr  x1, =buff
  mov  x2, x19
  mov  x8, #SYS_write
  svc  #0

  // exit:
  mov  x0, #0
  mov  x8, #SYS_exit
  svc  #0
