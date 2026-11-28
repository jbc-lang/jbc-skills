---
name: jbc-program
description: Write, run and debug jBC programs (jBASE BASIC, the language of Temenos TAFC, TAFJ and T24) by compiling them with jbcc and checking their output. Use when the user asks to write a jBC program, routine, subroutine or function, to port an algorithm to jBC, to fix jBC code that does not compile or gives wrong output, or to check how a piece of jBC behaves by running it.
---

# Writing jBC programs

Write jBC in small files, compile and run them with
[jbcc](https://github.com/jbc-lang/jbcc), and fix them until the output is
right. Do not hand over jBC code that you have not run.

For what a statement or function means, use the `jbc` skill or fetch its
chapter from <https://jbc-lang.org/pages/NAME.md>. jBC differs from other
Basic dialects in ways that are easy to get wrong; when the compiler and your
memory disagree, the compiler and the guide win.

## Toolchain

jbcc translates jBC to C99 and builds it with the system C compiler. It is
not installed; run it with [uv](https://docs.astral.sh/uv/):

```sh
uvx jbcc --run main.b                    # build and run
uvx jbcc --run main.b SUB.ONE.b FN.b     # first file is the program, the rest are linked in
uvx jbcc --exe main.b -o main            # build an executable
uvx jbcc main.b -o main.c                # write the C only
uvx jbcc --help                          # every option
```

- It needs `uv` and a C compiler (`cc`, or set `CC`). If either is missing,
  say so and suggest the browser playground at <https://online.jbc-lang.org/>,
  instead of handing over code you did not run.
- The program's exit status is passed through, so `STOP` gives 0 and
  `EXIT(n)` gives n.
- This skill was checked with jbcc 0.8.1. If a documented option is
  missing, run `uvx jbcc@latest --help`.

## Work loop

1. Write the program to a `.b` file, one routine per file (see "Files and
   routines").
2. Run it with `uvx jbcc --run`. jbcc reports one error at a time as
   `file:line:col: message` and stops; fix that line and run again.
3. Compare the output with what you expected, line by line. For anything
   non-trivial, write the expected output first and compare it with `diff`.
4. If the user wants tests, keep each case as a `NAME.b` program with a
   `NAME.stdout` file holding its exact expected output, as in this skill's
   `examples/` folder.
5. For an interactive program (one that uses `KEYIN`, `INPUT` or
   `SYSTEM(14)`), make it quit on a key, check it with
   `printf q | ./program`, and run it yourself only with a time limit.

## Coding style

Follow this style for new code, unless the user's codebase already has its
own. The programs in `examples/` are written in it; read one or two before
writing a larger program.

- **Names are snake_case**: variables, labels, subroutines and functions,
  such as `next_board`, `draw_board`, `place_food`. Classic jBASE and T24
  code uses dotted upper-case names such as `V.DATA` or `Y.CUST.ID`; do not
  copy that into new code, but keep it when you edit code that already uses
  it.
- **Keywords are upper case**: `FOR`, `IF`, `CRT`, `GOSUB`, `DCOUNT`.
- **Loop counters are lower case**: `i`, `j`, `x`, `y`, or a word such as
  `candidate`; never `I`.
- **`NEXT` without the counter**: write `NEXT`, not `NEXT i`.
- **Indentation is two spaces, never tabs.** Top-level code starts in
  column 1. Labels start in column 1, and the code under a label, and the
  body of a `SUBROUTINE` or `FUNCTION`, is indented by two spaces. Each
  block (`FOR`, `LOOP`, `IF ... THEN ... END`, `BEGIN CASE`) adds two more.
- **Comparisons as words**: `EQ`, `NE`, `LT`, `LE`, `GT`, `GE`, so that `=`
  only ever assigns. Parenthesise mixed `AND` and `OR`.
- **Strings in single quotes**, except a string that contains one.
- **Constants with `EQUATE`**, one per line with single spaces. Do not pad
  lines to align names or `TO` keywords:

  ```
  EQUATE rows TO 20
  EQUATE cols TO 40
  EQUATE speed TO 0.3
  ```
- **Short assignment operators**: `text := 'Fizz'`, `count += 1`, `n++`.
- **Structure with `GOSUB` and labels or routines**, and `LOOP ... WHILE /
  UNTIL ... REPEAT`; avoid `GOTO`.
- **`STOP` at the end of the main code**, before the first label, so that
  control does not fall into a subroutine.
- **Comments are lines starting with `*`**, saying why, not what.

## Language rules that catch people out

- **Positions start at 1**: dynamic array fields, values, substrings
  (`text[start, length]`) and `INDEX` results.
- **Dynamic arrays** are strings delimited by `@FM`, `@VM` and `@SM`.
  `rec<2,3>` reads value 3 of field 2, and `rec<-1> = x` appends a field.
  Count values with `DCOUNT(rec<2>, @VM)`, not `COUNT`, which counts
  delimiters and gives 0 for one value.
- **`LOCATE` under the default emulation**: `LOCATE x IN rec<2> SETTING pos`
  searches the fields of `rec` starting at field 2. To search the values
  of field 2, write `LOCATE x IN rec<2,1> SETTING pos`. The last coordinate
  is where the search starts, one level below the ones before it.
- **`CONVERT` as a function** takes `CONVERT(from, to, text)`.
- **Emulation**: jbcc follows `prime`, the emulation T24 runs under. Pass
  `--emulation jbase` only when the user targets plain jBASE; it changes
  `LOCATE`, `CONVERT` and `MATCH`.
- **`:` concatenates**: `CRT 'n = ' : n`. A trailing `:` on `CRT` leaves off
  the newline.
- **A variable must be assigned before it is read.** jbcc rejects a read it
  cannot prove is assigned, with `unknown variable or unsupported function`.
  Initialise variables at the top. For legacy code that relies on COMMON,
  `--defer-unassigned-reads` turns this into a runtime check.
- **Numbers and strings are one type.** `'10' + 1` is 11, and comparisons
  are numeric when both sides are numbers.
- **Files and routines**:
  - A subroutine lives in its own file named after it:
    `SUBROUTINE format_name(first, last, result)` ... `RETURN` / `END`.
    Arguments are passed by reference; return values through them.
  - A function is `FUNCTION name(args)` ending in `RETURN value`. Declare it
    in the caller with `DEFFUN name(args)` before the first call.
  - Pass every routine file on the jbcc command line after the main program.
  - `$INSERT` and `INCLUDE` files are found next to the including file, or
    in directories given with `-I`. jbcc has a built-in `JBC.h`.
- **Database files**: jbcc has no jBASE database. `OPEN`, `READ`, `WRITE`
  and `DELETE` work against empty in-memory files declared with
  `--memory-file NAME`, which is enough to test logic. Sequential files
  (`OPENSEQ`, `READSEQ`, `WRITESEQ`) use the real file system.

## What a jbcc run does not prove

jbcc is an independent compiler, not TAFC or TAFJ. When the result matters
on a real system, say that the code was run under jbcc, not that it works
on TAFC or TAFJ.

- Not available (they compile and fail when reached): XML functions,
  `ENCRYPT` and `DECRYPT` methods other than ROT13, XOR11 and BASE64,
  `DEFC` C functions, licensing, and T24 table operations.
- jbcc differs from TAFC on purpose in some corners, such as division by
  zero, dates before 1970, and `EXECUTE` (jbcc uses `/bin/sh -c`).

The full lists are in
[LANGUAGE-GAPS.md](https://github.com/jbc-lang/jbcc/blob/main/LANGUAGE-GAPS.md)
and
[TAFC-CROSSCHECK.md](https://github.com/jbc-lang/jbcc/blob/main/TAFC-CROSSCHECK.md).

## Examples

`examples/` holds complete programs in the house style, each checked with
`uvx jbcc`:

| File | Shows |
|------|-------|
| `hello.b` | the smallest program |
| `fizzbuzz.b` | `EQUATE`, `FOR`, `MOD`, `:=` |
| `quine.b` | a program that prints its own source |
| `bf.b` | a Brainfuck interpreter: substrings, `BEGIN CASE`, `LOOP WHILE`, `DIM` |
| `sieve.b` | the sieve of Eratosthenes: `DIM`, `FOR ... STEP`, `NOT`, `FMT` |
| `rule110.b` | the Rule 110 automaton: neighbour arithmetic, `MAT` copy, substring lookup |
| `life.b` | Conway's Game of Life: two-dimensional `DIM`, `MAT`, cursor control |
| `snake.b` | a terminal game: `KEYIN`, `SYSTEM(14)`, `RND`, labels |
| `banner.b` | an animated banner: `SIN`, `COS`, substring assignment, `LOOP UNTIL` |

`NAME.stdout` holds the exact output of each non-interactive example.
