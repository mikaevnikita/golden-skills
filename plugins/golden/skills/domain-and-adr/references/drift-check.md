# Drift check

A doc that was true when written still reads as authoritative after the code moves on. Decide whether a doc (an ADR, a module doc, `GLOSSARY.md` against the code that names its terms) is stale from version control, not from how confident it sounds.

## The check

Pick the doc and the code path it describes:

```bash
code=$(git log -1 --format=%H -- src/rate-limiter.js)
doc=$(git log -1 --format=%H -- docs/rate-limiter.md)
shallow=$(git rev-parse --git-path shallow)
if [ -z "$code" ] || [ -z "$doc" ]; then echo "can't tell: no commit touches one of the paths"
elif [ -f "$shallow" ] && grep -qx -e "$code" -e "$doc" "$shallow"; then
  echo "can't tell: shallow boundary commit, older history was not fetched"
elif [ "$code" = "$doc" ]; then echo "current: changed together"
elif git merge-base --is-ancestor "$doc" "$code"; then echo "stale: code changed after the doc"
elif git merge-base --is-ancestor "$code" "$doc"; then echo "current: doc changed after the code"
else echo "can't tell"; fi
```

"Stale" means the code changed after the doc; it is a reason to read both, not proof the doc is wrong. Read the code commits since the doc's commit (`git log <doc>..<code> -- <code path>`) and say what changed.

## Caveats

- **Unordered history** (divergent branches, a rebase, a pair split by a shallow boundary) → "can't tell". Say that; never report it as current.
- **Shallow clones** fail at their boundary: git treats the oldest fetched commit as a root, so every path last changed below the cut resolves to that commit, and two such paths compare equal ("changed together") although they never moved together. With `--depth 1` the boundary is the tip, so every path resolves to it.
- When both commits are newer than the boundary, nothing the check reads was cut off and the answer stands; a clone being shallow is no reason to bail out on its own.
- CI checkouts are shallow by default. When the answer matters, fetch history first (`git fetch --unshallow`).
- An empty answer (a renamed path, a typo, an untracked file) is no evidence of anything. Check the path, follow renames (`git log --follow`), and run again.

## Reporting

One line per doc: `<doc> — current | stale since <sha> (<what changed>) | can't tell (<why>)`. A stale ADR goes to the owner with the evidence; see "When a decision changes" in adr-format.md.
