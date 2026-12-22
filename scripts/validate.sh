#!/usr/bin/env bash
# Structural checks for the skill set. Run from the repo root: scripts/validate.sh
set -u
fail=0; err() { echo "FAIL: $*"; fail=1; }
cd "$(dirname "$0")/.."

# 1. Every skill: name == folder, description present, names unique across plugins.
names=()
for f in plugins/*/skills/*/SKILL.md; do
  dir=$(basename "$(dirname "$f")")
  name=$(awk '/^---$/{n++; next} n==1 && /^name:/{sub(/^name: */,""); print; exit}' "$f")
  desc=$(awk '/^---$/{n++; next} n==1 && /^description:/{print "x"; exit}' "$f")
  [ "$name" = "$dir" ] || err "$f: name '$name' != folder '$dir'"
  [ -n "$desc" ] || err "$f: no description"
  # Strict YAML: an unquoted value with ": " or " #" breaks parsers other than Claude Code's.
  bad=$(awk '/^---$/{n++; next} n==1 && /^[a-z-]+: [^'"'"'"]/{v=$0; sub(/^[a-z-]+: /,"",v); if (v ~ /: | #/) print $1}' "$f")
  [ -z "$bad" ] || err "$f: quote the frontmatter value of $bad"
  names+=("$name")
done
dups=$(printf '%s\n' "${names[@]}" | sort | uniq -d); [ -z "$dups" ] || err "duplicate skill names: $dups"

# 2. Relative links resolve (template placeholders with <...> are skipped).
while IFS= read -r f; do
  d=$(dirname "$f")
  grep -oE '\]\([^)#]+' "$f" | sed 's/^](//' | grep -vE '^(https?:|mailto:)|<' | while read -r l; do
    [ -e "$d/$l" ] || echo "FAIL: $f -> $l"
  done
done < <(find plugins -name '*.md') | tee /dev/stderr | grep -q FAIL && fail=1

# 3. Skills are independent: no path into another skill.
grep -rnE '\.\./\.\./|skills/[a-z-]+/(references|SKILL\.md)' plugins --include='*.md' && err "cross-skill path reference"

# 4. Shared copies stay identical.
for shared in tasks-queue ask-owner models harness-models design-review; do
  n=$(md5sum plugins/*/skills/*/references/$shared.md 2>/dev/null || md5 -r plugins/*/skills/*/references/$shared.md)
  [ "$(echo "$n" | awk '{print $1}' | sort -u | wc -l)" -le 1 ] || err "$shared.md copies differ"
done

# 5. Core does not ship module skills; manifests parse.
for j in .claude-plugin/marketplace.json .agents/plugins/marketplace.json plugins/*/.claude-plugin/plugin.json plugins/*/.codex-plugin/plugin.json; do
  python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$j" || err "$j: invalid JSON"
done

[ $fail -eq 0 ] && echo "OK: $(ls -d plugins/*/skills/*/ | wc -l | tr -d ' ') skills in $(ls -d plugins/*/ | wc -l | tr -d ' ') plugins"
exit $fail
