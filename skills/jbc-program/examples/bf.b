* A Brainfuck interpreter. It runs the program below, which prints
* "Hello, jBC!". Characters other than the eight commands are comments.

program = '++++++++++[>+++++++>++++++++++>++++>+++>+<<<<<-]'
program := '>++.>+.+++++++..+++.>++++.>++.<<-----.<------.+.>>>+.>.'

GOSUB run_program
STOP

run_program:
  DIM tape(30000)
  MAT tape = 0
  ptr = 1
  pc = 1
  size = LEN(program)
  output = ''
  LOOP
  WHILE pc LE size
    BEGIN CASE
      CASE program[pc, 1] EQ '>'
        ptr += 1
      CASE program[pc, 1] EQ '<'
        ptr -= 1
      CASE program[pc, 1] EQ '+'
        tape(ptr) = MOD(tape(ptr) + 1, 256)
      CASE program[pc, 1] EQ '-'
        tape(ptr) = MOD(tape(ptr) + 255, 256)
      CASE program[pc, 1] EQ '.'
        output := CHAR(tape(ptr))
      CASE program[pc, 1] EQ '[' AND tape(ptr) EQ 0
        GOSUB jump_forward
      CASE program[pc, 1] EQ ']' AND tape(ptr) NE 0
        GOSUB jump_back
    END CASE
    pc += 1
  REPEAT
  CRT output:
  RETURN

* Move pc to the matching ']'.
jump_forward:
  depth = 1
  LOOP
  WHILE depth GT 0
    pc += 1
    IF program[pc, 1] EQ '[' THEN depth += 1
    IF program[pc, 1] EQ ']' THEN depth -= 1
  REPEAT
  RETURN

* Move pc to the matching '['.
jump_back:
  depth = 1
  LOOP
  WHILE depth GT 0
    pc -= 1
    IF program[pc, 1] EQ ']' THEN depth += 1
    IF program[pc, 1] EQ '[' THEN depth -= 1
  REPEAT
  RETURN
