EQUATE limit TO 100

FOR i = 1 TO limit
  text = ''
  IF MOD(i, 3) EQ 0 THEN text := 'Fizz'
  IF MOD(i, 5) EQ 0 THEN text := 'Buzz'
  IF text EQ '' THEN text = i
  CRT text
NEXT
