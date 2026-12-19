# Tools: what to run and how to read it

Run only what is already there: a tool the project configures (config file, CI job, script) or a binary already on the machine. Install nothing, add no dev dependency, change no lockfile. A missing tool gives the row `not checked: no tool (<which would do it>)`; a tool that needs the network when there is none gives `not checked: offline`. Save each output under `<folder>/secure/<name>.txt` with the command on its first line.

## 1. Dependency audit

Find the **installation boundary** first: the workspace root that owns the lockfile (a nested project counts on its own only when it sits outside the parent workspace). Corroborate `packageManager` (when present), the lockfile and the CI commands; competing lockfiles at one boundary are themselves a finding (A03), and you audit with the one CI uses.

| Lockfile / signal | Native audit (read-only) |
|---|---|
| `package-lock.json`, `npm-shrinkwrap.json` | `npm audit --json` (plus `npm audit signatures` where supported) |
| `pnpm-lock.yaml` | `pnpm audit --json` |
| `yarn.lock`, Yarn 2+ | `yarn npm audit -A -R --json` |
| `yarn.lock`, Yarn 1 | `yarn audit --json` |
| `poetry.lock`, `requirements*.txt`, `uv.lock` | `pip-audit` (if installed), against the lock or requirements file |
| `Cargo.lock` | `cargo audit` (if installed) |
| `go.sum` | `govulncheck ./...` (if installed; reports call-graph reachability itself) |
| `Gemfile.lock` | `bundle audit check` (if installed; no `--update` of its database without network) |
| `*.csproj` + `packages.lock.json` | `dotnet list package --vulnerable --include-transitive` |
| any of the above | `osv-scanner --lockfile <file>` (if installed) |

For an unlisted ecosystem, use its official audit command if it is installed; never substitute another manager's command. Never run `audit fix`, `--force`, `update` or any command that rewrites the manifest or lockfile.

### Reachability triage (the auditor does this)

The advisory's severity is the starting point, not the finding's. For each critical or high advisory:

```
Is the vulnerable code reachable on a runtime, build, test or deploy path?
├── yes  → finding at the advisory's severity, adjusted to the deployment
│          (a server-side bug in a client-only bundle is not reachable)
├── no, confirmed (dev-only and never in build/deploy, or the vulnerable function is never called)
│        → Low, with the evidence for "unreachable"
└── unknown → keep the advisory's severity, mark "reachability unknown"
Then: is a fixed version available? → the Fix line names it; none → name the workaround or replacement.
```

Moderate and low advisories: one Low finding per package that is reachable at runtime; the rest are listed under the tool row, not as findings.

Audits match known advisories only. New dependencies in the scope are also read for ownership, maintenance, release age, provenance and typosquatting (`cross-env` vs `crossenv`).

## 2. Secret scan

Scope: a feature → the branch commits, `<base>..HEAD`; a path or the repo → the full history of that path.

| Tool | Command |
|---|---|
| gitleaks | `gitleaks git --redact --report-format json --report-path <folder>/secure/secrets.json --log-opts="<base>..HEAD"` (older versions: `gitleaks detect --redact …`) |
| trufflehog | `trufflehog git file://. --since-commit <base> --json`, piped through `jq` keeping only file, commit, detector and verified; the raw stream is never written |
| detect-secrets | `detect-secrets scan` (it stores hashes, not values) |
| none of these | pattern pass with git, which never prints the value: `git log <range> -i -G'(password|secret|api[_-]?key|token|private key)' --name-only --format='%h'`. Row: `pattern pass only, no scanner`, never clean |

For each hit record **file, commit, rule or type** and nothing else. Then: is the commit on a remote? `git branch -r --contains <commit>` non-empty → **pushed**: Critical, and the chat signal "rotate first" goes out now. Not pushed → High: it leaks on the first push; removing it from history before then is the owner's call. A hit in a test fixture or an example file with a placeholder is dropped with that reason. Never run a history rewrite (`filter-repo`, `filter-branch`, BFG, rebase), not even to "help".

Also look at the tip: `.gitignore` covers `.env*`, key files (`*.pem`, `*.key`); `.env.example` holds placeholders only.

## 3. SAST

Only a SAST the project configures: `.semgrep.yml` / `semgrep` in CI, CodeQL workflow, `bandit` config, `gosec`, `brakeman`, an ESLint security plugin in the lint config. Run it with the project's own ruleset, on the scope's files, if the binary is present. CodeQL that runs only in CI: read its latest results if they are reachable locally, else `not checked: CI only`. No SAST in the project → `not checked: no SAST configured`. SAST hits go to the auditor for triage like any scanner output: a hit becomes a finding only with a path an attacker can drive.

## 4. Install-script policy (presence only)

Is there a committed policy that blocks dependency lifecycle scripts by default? Examples: `ignore-scripts=true` or `strict-allow-scripts=true` in `.npmrc`; `allowBuilds` / `onlyBuiltDependencies` with `strictDepBuilds` in pnpm config; `enableScripts: false` or `dependenciesMeta.*.built` in `.yarnrc.yml` / `package.json` (Yarn 4.14+ blocks by default). Record `present: <where>` or `absent`. Absent is one A03 finding, Low or Medium by how many dependencies carry install scripts; setting the policy up is project work, not this audit.
