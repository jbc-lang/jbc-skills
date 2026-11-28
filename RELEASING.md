# Releasing jbc-skills

A release publishes the skills to npm as
[jbc-skills](https://www.npmjs.com/package/jbc-skills). The skills CLI
and the Claude Code plugin read this GitHub repository directly, so for
them the release is the tag. skills.sh shows what people install with the
skills CLI, so a release needs nothing there either. Replace `X.Y.Z` with
the new version.

## When to release

Release when a change to `skills/` should reach npm users. Users who
install from GitHub with `npx skills add jbc-lang/jbc-skills` or as a
Claude Code plugin get every change on `main` without a release.

Pick the version by what changes for the user of a skill:

- patch: wording, fixes, new or changed examples;
- minor: a new skill, or new guidance in a skill;
- major: a skill renamed or removed.

## 1. Prepare the release

On a branch such as `release/X.Y.Z`:

1. Set `"version": "X.Y.Z"` in both `package.json` and
   `.claude-plugin/plugin.json`.
2. If the examples were checked against a newer jbcc, update the line
   "This skill was checked with jbcc ..." in `skills/jbc-program/SKILL.md`.
3. Run the checks:

   ```sh
   scripts/check-skills.sh      # frontmatter, and the two versions agree
   scripts/check-examples.sh    # every example with uvx jbcc from PyPI
   npm pack --dry-run           # only LICENSE, README.md, package.json and skills/
   ```

4. Commit as `chore: release X.Y.Z`, open a pull request and merge it once
   the **Check** workflow passes.

## 2. Tag and publish

From a clean `main` that matches `origin/main`:

```sh
git checkout main && git pull --ff-only
git tag vX.Y.Z
git push origin vX.Y.Z
```

The tag starts the **Publish** workflow (`.github/workflows/publish.yml`):

1. `check` fails unless the tag is `v` plus the version in `package.json`
   and the tagged commit is on `main`, then runs both check scripts.
2. `npm` publishes with npm trusted publishing and a provenance statement;
   no token is involved. A version that is already on npm counts as done.
3. `skills-list` checks that `npx skills add jbc-lang/jbc-skills#vX.Y.Z
   --list` finds the skills. It only lists them, so it installs nothing
   and does not count as an install on skills.sh.

Watch it:

```sh
gh run watch "$(gh run list --workflow publish.yml --limit 1 --json databaseId --jq '.[0].databaseId')" --exit-status
```

The npm job log ends with `+ jbc-skills@X.Y.Z`. `npm view jbc-skills`
can keep showing the previous version for a few minutes while the
registry catches up.

## If the Publish workflow fails

- **Tag does not match the version**: delete the tag
  (`git push --delete origin vX.Y.Z && git tag -d vX.Y.Z`), fix the
  version through a pull request, and tag again. Nothing was published.
- **An example fails**: usually a new jbcc release changed behaviour. The
  weekly run of **Check** reports this too. Fix the example or the
  skill, then release again with the next patch version.
- **npm fails with E403 or E404 before uploading**: the trusted publisher
  on npmjs.com must name repository `jbc-lang/jbc-skills`, workflow
  `publish.yml` and environment `npm`, and allow `npm publish`. Check it
  with `npm trust list jbc-skills`. Do not add an npm token instead.

A version on npm cannot be replaced. To withdraw one, deprecate it
(`npm deprecate jbc-skills@X.Y.Z "<reason>"`) and release a fixed version.

## One-time setup

Already done, with 0.1.0; recorded here in case it has to be redone, for
example for a renamed package.

1. Create a GitHub environment named `npm` in the repository settings.
   Anyone with write access can start a release; add required reviewers
   to the environment to gate the npm job.
2. Publish the first version by hand: `npm publish --access public`, with
   your one-time password. npm sets up a trusted publisher only for a
   package that exists.
3. Add the trusted publisher, also with your one-time password:

   ```sh
   npm trust github jbc-skills --file publish.yml \
     --repository jbc-lang/jbc-skills --environment npm --allow-publish
   ```

4. Optionally, set the package on npmjs.com to disallow publishing with
   tokens.

skills.sh has no publish step or account: it lists a public repository
once someone installs from it with `npx skills add jbc-lang/jbc-skills`
(not `--list`, which installs nothing), which reports the install to
skills.sh. If the repository does not appear at
<https://skills.sh/jbc-lang/jbc-skills> a while after an install, ask for
it to be indexed in
[vercel-labs/skills](https://github.com/vercel-labs/skills/issues).
