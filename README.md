# jBC skills

Agent skills for jBC, the Basic-like language of the jBASE MultiValue
database used in Temenos TAFC, TAFJ and T24. They work with Claude Code,
Codex and other agents that read `SKILL.md` files.

| Skill | What it does |
|-------|--------------|
| [`jbc`](skills/jbc/SKILL.md) | Answers questions about jBC statements, functions and system variables from the [jBC Programmers Reference Guide](https://jbc-lang.org/). |
| [`jbc-program`](skills/jbc-program/SKILL.md) | Writes, runs and debugs jBC programs: compiles them with [jbcc](https://github.com/jbc-lang/jbcc), checks their output, and follows a consistent coding style. |

`jbc-program` runs the compiler with `uvx jbcc`, so it needs
[uv](https://docs.astral.sh/uv/) and a C compiler, but nothing else
installed. Without them, use the [jBC Playground](https://online.jbc-lang.org/).

## Install

With the [skills CLI](https://skills.sh), for any supported agent:

```sh
npx skills add jbc-lang/jbc-skills
```

As a Claude Code plugin:

```text
/plugin marketplace add jbc-lang/jbc-skills
/plugin install jbc@jbc-lang
```

From npm, as a project dependency that the skills CLI links into the
project:

```sh
npm install -D jbc-skills
npx skills experimental_sync -y
```

Or copy the folders under `skills/` into your agent's skills folder, such as
`~/.claude/skills/` or `~/.codex/skills/`.

## Coding style

`jbc-program` writes new code in this style; the
[examples](skills/jbc-program/examples) follow it.

```jbc
EQUATE limit TO 100

FOR i = 1 TO limit
  text = ''
  IF MOD(i, 3) EQ 0 THEN text := 'Fizz'
  IF MOD(i, 5) EQ 0 THEN text := 'Buzz'
  IF text EQ '' THEN text = i
  CRT text
NEXT
```

- snake_case names for variables, labels, subroutines and functions, not
  the dotted `V.DATA` names of classic jBASE and T24 code;
- lower-case loop counters (`i` or `candidate`, not `I`), and `NEXT` without
  the counter;
- spaces, never tabs: top-level code and labels start in column 1, code
  under a label or inside a `SUBROUTINE` or `FUNCTION` is indented by two
  spaces, and each block adds two more;
- `EQ`, `NE`, `LT`, `GT` for comparisons, single-quoted strings, `EQUATE`
  for constants, written with single spaces and no padding to align them.

The full list is in [`jbc-program`](skills/jbc-program/SKILL.md#coding-style).

## Examples

[`skills/jbc-program/examples`](skills/jbc-program/examples) holds
`hello.b`, `fizzbuzz.b`, `quine.b`, `bf.b` (a Brainfuck interpreter),
`sieve.b`, `rule110.b`, `life.b`, `snake.b` and `banner.b`. Check that they all build and run with
the latest jbcc:

```sh
scripts/check-examples.sh                  # uvx jbcc from PyPI
JBCC=../jbcc/jbcc scripts/check-examples.sh  # a local jbcc checkout
```

An example with a `NAME.stdout` file must print exactly that. The others are
interactive: each gets `q` on stdin and must exit with status 0.
`scripts/check-skills.sh` checks the skills' frontmatter and that
`package.json` and `.claude-plugin/plugin.json` have the same version.

The **Check** workflow runs both scripts on every push and pull request,
and weekly, to notice when a new jbcc release breaks an example.

## Publishing

1. Set the new version in `package.json` and `.claude-plugin/plugin.json`.
2. Merge to `main`, then tag and push: `git tag v0.1.0 && git push origin v0.1.0`.

The **Publish** workflow checks the tag against the version, runs the
checks, publishes to npm, and checks that the skills CLI installs the tag
from GitHub.

- **npm** uses [trusted publishing](https://docs.npmjs.com/trusted-publishers):
  the workflow proves its identity with GitHub's OIDC token, so the
  repository holds no npm token. One-time setup:
  1. Create a GitHub environment named `npm` in the repository settings,
     optionally with required reviewers.
  2. Publish the first version by hand, `npm publish --access public`:
     npm sets up a trusted publisher only for a package that exists. The
     workflow skips a version that is already on npm.
  3. Add the trusted publisher:
     `npm trust github jbc-skills --file publish.yml --repository jbc-lang/jbc-skills --environment npm --allow-publish`,
     or the same in the package settings on npmjs.com.
  4. Optionally, set the package to disallow publishing with tokens.

  Steps 1 to 3 were done with `jbc-skills` 0.1.0; later versions publish from the workflow.
- **skills.sh** has nothing to upload. It lists public GitHub repositories
  as people install from them with `npx skills add`. If the repository does
  not appear on skills.sh after a while, ask for it to be indexed in
  [vercel-labs/skills](https://github.com/vercel-labs/skills/issues).
- **Claude Code plugin**: the marketplace is this repository, so users get
  the new version on `/plugin marketplace update`.

## License

MIT. The `jbc` skill was first published in
[jbc-lang/jbc-language](https://github.com/jbc-lang/jbc-language).
