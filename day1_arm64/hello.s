.section .rodata
msg:  .ascii "hello world!\n"
.equ  len, . - msg

.text
.global _start
_start:
  // write:
  mov  x0, #1    // stdout as fd
  ldr  x1, =msg  // buff
  mov  x2, #len  // size
  mov  x8, #0x40 // write
  svc  #0

  // exit:
  mov x0, #0     // 0 exit code
  mov x8, #0x5D  // exit
  svc #0
