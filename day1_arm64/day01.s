// Limitations:
// 100MB max file size
// numbers of max 5 digits in length
// TODO: Cleanup and refactor

.equ SYS_read,  0x3f
.equ SYS_write, 0x40
.equ SYS_exit,  0x5d

.equ STDIN,     0
.equ STDOUT,    1

.equ BUFF_SIZE, 100 * 1024 * 1024 // 100MB
.equ ARR_LEN,   1000
.equ ARR_SIZE,  ARR_LEN * 8
.equ NL,        '\n'
.equ ASCII_0,    '0'
.equ ASCII_9,    '9'

len     .req x19
idx     .req x20
limit   .req x21
arr_idx .req x22
curr_b  .req w23
ctr     .req x24
num1    .req x25
num2    .req x26
num3    .req x27

.section .bss
buff:  .skip BUFF_SIZE
arr:   .skip ARR_SIZE

.text
.global _start
_start:
  // read
  mov  x0, #STDIN
  ldr  x1, =buff
  ldr  x2, =BUFF_SIZE
  mov  x8, #SYS_read
  svc  #0

  // prepare values
  mov  len, x0
  ldr  idx, =buff
  add  limit, idx, len
  ldr  arr_idx, =arr

loop:
  cmp  idx, limit
  b.hs count

  mov  x0, idx
  bl   parse_uint
  mov  idx, x0

  // Load counter, increment it and store again
  ldr  ctr, [arr_idx, x1, lsl #3]
  add  ctr, ctr, #1
  str  ctr, [arr_idx, x1, lsl #3]

  ldrb curr_b, [idx]
  cmp  curr_b, #NL
  b.ne loop

next_line:
  add  idx, idx, #1

  b    loop

count:
  // find first most common value
  mov  x0, arr_idx
  bl   find_largest
  mov  num1, x1

  // find second most common value
  mov  x0, arr_idx
  bl   find_largest
  mov  num2, x1

  // find third most common value
  mov  x0, arr_idx
  bl   find_largest
  mov  num3, x1

  // multiply values together
  mul  num1, num1, num2
  mul  num1, num1, num3

  // print the result
  mov  x0, num1
  bl   print_uint
exit:
  mov  x0, #0
  mov  x8, #SYS_exit
  svc  #0

.unreq  len
.unreq  idx
.unreq  limit
.unreq  arr_idx
.unreq  curr_b
.unreq  ctr

// functions:

// parse_uint
// in: x0 = pointer to num start
// out: x0 = pointer after num end, x1 = num
parse_uint:
idx     .req x0
num     .req x1
base    .req x4
res     .req x2
res_w   .req w2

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
print_uint:
num     .req x0
num_div .req x6
lim     .req x1
base    .req x2
temp    .req x3
digit   .req x4
digit_w .req w4
start   .req x5
idx     .req x7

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

.unreq  num
.unreq  num_div
.unreq  lim
.unreq  base
.unreq  temp
.unreq  digit
.unreq  digit_w
.unreq  start
.unreq  idx

// find_largest - finds the largest element of the array and zeroes it
// in: x0 - array index
// out: x1 - index of largest element, x2 - largest element value
find_largest:
arr_idx .req x0
idx     .req x3
val     .req x4
idx_l   .req x1
val_l   .req x2
temp    .req x5
arr_len .req x6

  mov  idx, #0
  mov  val, #0
  mov  idx_l, #0
  mov  val_l, #0
  ldr  arr_len, =ARR_LEN

find_loop:
  // read value at index
  ldr val, [arr_idx, idx, lsl #3]

  // if value > than largest value, save it
  cmp  val, val_l
  b.lo find_loop_end

  mov  idx_l, idx
  mov  val_l, val

find_loop_end:
  // If at the end of the array return
  add  idx, idx, #1
  cmp  idx, arr_len
  b.hs find_end
  b    find_loop

find_end:
  // zero largest element
  mov  x5, #0
  str  x5, [arr_idx, idx_l, lsl #3]
  ret

.unreq  arr_idx
.unreq  idx
.unreq  val
.unreq  idx_l
.unreq  val_l









