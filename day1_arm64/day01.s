// Limitations:
// 100MB max file size
// numbers of max 5 digits in length

.equ SYS_read,  0x3f
.equ SYS_write, 0x40
.equ SYS_exit,  0x5d

.equ STDIN,     0
.equ STDOUT,    1

.equ BUFF_SIZE, 100 * 1024 * 1024 // 100MB
.equ ARR_SIZE,  1000
.equ NL,        '\n'
.equ ASCII_0,    '0'
.equ ASCII_9,    '9'

len     .req x19
idx     .req x20
limit   .req x21
arr_idx .req x22

.section .bss
buff:  .skip BUFF_SIZE
arr:   .skip ARR_SIZE

.text
.global _start
_start:
  // read:
  mov  x0, #STDIN
  ldr  x1, =buff
  ldr  x2, =BUFF_SIZE
  mov  x8, #SYS_read
  svc  #0

  // prepare values
  mov  len, x0
  ldr  idx, =buff
  add  limit, idx, len

loop:
  cmp  idx, limit
  b.hs exit

  mov  x0, idx
  bl   parse_uint
  mov  x28, x0
  mov  x0, x1
  bl   print_uint
  mov  idx, x28

  ldrb w28, [idx]
  cmp  w28, #NL
  b.ne loop

next_line:
  add  idx, idx, #1

  b    loop

exit:
  mov  x0, #0
  mov  x8, #SYS_exit
  svc  #0

.unreq  len
.unreq  idx
.unreq  limit
.unreq  arr_idx

// functions:

// parse_uint
// in: x0 = pointer to num start
// out: x0 = pointer after num end, x1 = num
idx     .req x0
num     .req x1
base    .req x4
res     .req x2
res_w   .req w2

parse_uint:
  mov num, #0
  mov res, #0
  mov base, #10

parse_loop:
  // check char is a digit
  ldrb res_w, [idx]
  cmp  res_w, #ASCII_0
  b.lt parse_end
  cmp  res_w, #ASCII_9
  b.gt parse_end

  // convert ASCI digit to int
  sub  res_w, res_w, #ASCII_0

  // add the digit to number * 10
  mul  num, num, base
  add  num, num, res

  // increment index
  add  idx, idx, #1

  b    parse_loop

parse_end:
  ret

.unreq  idx
.unreq  num
.unreq  res
.unreq  res_w
.unreq  base

// print_uint
// in: x0 = number
// out: N/A
num     .req x0
num_div .req x6
lim     .req x1
base    .req x2
temp    .req x3
digit   .req x4
digit_w .req w4
start   .req x5
idx     .req x7

print_uint:
  mov  base, #10

  // reserve 32 bytes on a stack
  sub  sp, sp, #32
  add  lim, sp, #32
  mov  start, sp
  mov  idx, sp

  // Store a newline
  mov  digit_w, #NL
  strb digit_w, [idx]
  add  idx, idx, #1

print_loop:
  // exit if outside the stack
  cmp  idx, lim
  b.hs print_end

  // digit = num % 10; num /= 10
  udiv num_div, num, base
  mul  temp, num_div, base
  sub  digit, num, temp
  mov  num, num_div

  // convert to ASCII and store
  add  digit, digit, #ASCII_0
  strb digit_w, [idx]
  add  idx, idx, #1
  // if num == 0: return
  cmp  num, #0
  b.ne print_loop

print_write:
  // pop stack
  sub  idx, idx, #1
  mov  x1, idx

  // write char
  mov  x0, #STDOUT
  mov  x2, #1
  mov  x8, #SYS_write
  svc  #0

  // break if outside stack
  cmp  idx, start
  b.hi print_write

print_end:
  // unallocate stack space and return:
  add  sp, sp, #32
  ret

.unreq num
.unreq num_div
.unreq lim
.unreq base
.unreq temp
.unreq digit
.unreq digit_w
.unreq start
.unreq idx
