* Snake on a 20 x 40 board that wraps at the edges.
* Steer with w, a, s, d; press q to quit.

EQUATE rows TO 20
EQUATE cols TO 40
EQUATE speed TO 0.3

DIM snake_x(1000), snake_y(1000)
MAT snake_x = 0
MAT snake_y = 0
DIM board(rows + 1, cols + 1)
MAT board = ' '

snake_size = 0
change_x = 0
change_y = 0
food_x = -1
food_y = -1
game_over = 0
increase = 0

GOSUB reset_snake

LOOP
  IF SYSTEM(14) NE 0 THEN GOSUB change_direction
  GOSUB next_step
  IF (food_x EQ -1) AND (food_y EQ -1) THEN GOSUB place_food
  GOSUB show_board
  SLEEP speed
REPEAT

reset_snake:
  snake_size = 2
  snake_x(1) = 1
  snake_y(1) = 2
  snake_x(2) = 1
  snake_y(2) = 1
  change_x = 0
  change_y = 1
  RETURN

place_food:
  FOR i = 1 TO 9
    x = RND(rows) + 1
    y = RND(cols) + 1
    IF board(x, y) EQ ' ' THEN
      food_x = x
      food_y = y
      board(x, y) = '+'
      RETURN
    END
  NEXT
  RETURN

next_step:
  GOSUB clear_snake
  IF increase GT 0 THEN increase -= 1
  FOR i = snake_size TO 2 STEP -1
    snake_x(i) = snake_x(i - 1)
    snake_y(i) = snake_y(i - 1)
  NEXT
  snake_x(1) += change_x
  snake_y(1) += change_y
  GOSUB wrap_head
  IF (snake_x(1) EQ food_x) AND (snake_y(1) EQ food_y) THEN
    snake_size++
    increase = 1
    food_x = -1
    food_y = -1
  END
  GOSUB draw_snake
  GOSUB check_game_over
  IF game_over THEN
    CRT 'Game over! Length: ' : snake_size
    STOP
  END
  RETURN

wrap_head:
  IF snake_x(1) GT rows THEN snake_x(1) = 1
  IF snake_x(1) LT 1 THEN snake_x(1) = rows
  IF snake_y(1) GT cols THEN snake_y(1) = 1
  IF snake_y(1) LT 1 THEN snake_y(1) = cols
  RETURN

check_game_over:
  FOR i = 2 TO snake_size
    IF (snake_x(1) EQ snake_x(i)) AND (snake_y(1) EQ snake_y(i)) THEN
      game_over = 1
      BREAK
    END
  NEXT
  RETURN

draw_snake:
  head = '?'
  IF change_x EQ 1 THEN head = 'v'
  IF change_x EQ -1 THEN head = '^'
  IF change_y EQ 1 THEN head = '>'
  IF change_y EQ -1 THEN head = '<'
  board(snake_x(1), snake_y(1)) = head
  FOR i = 2 TO snake_size - increase
    board(snake_x(i), snake_y(i)) = '@'
  NEXT
  RETURN

clear_snake:
  FOR i = 1 TO snake_size - increase
    board(snake_x(i), snake_y(i)) = ' '
  NEXT
  RETURN

show_board:
  CRT @(-1):
  CRT 'WASD: w up, a left, s down, d right | q quit'
  FOR i = 0 TO rows + 1
    line = ''
    FOR j = 0 TO cols + 1
      IF (i EQ 0) OR (i EQ rows + 1) OR (j EQ 0) OR (j EQ cols + 1) THEN
        line := '#'
      END ELSE
        line := board(i, j)
      END
    NEXT
    CRT line
  NEXT
  RETURN

change_direction:
  key = KEYIN()
  INPUTCLEAR
  BEGIN CASE
    CASE key EQ 'w' AND change_x NE 1
      change_x = -1; change_y = 0
    CASE key EQ 'a' AND change_y NE 1
      change_x = 0; change_y = -1
    CASE key EQ 's' AND change_x NE -1
      change_x = 1; change_y = 0
    CASE key EQ 'd' AND change_y NE -1
      change_x = 0; change_y = 1
    CASE key EQ 'q'
      STOP
  END CASE
  RETURN
