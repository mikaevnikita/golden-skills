# Models by harness

Read when choosing models or starting a subagent on one. Checked 2026-12-23. Harnesses change: what your own tools and their descriptions say wins over this file.

## Which harness is this

Look at your system prompt and your own tools first; they are the reliable sign. Environment variables only confirm it (`CLAUDECODE=1`, `GEMINI_CLI=1`, `OPENCODE=1`): one harness started from another's terminal inherits them. A config folder in the repo (`.cursor/`, `.opencode/`) or an installed CLI proves nothing about where you run. Still unclear → "Any other".

List models with the command of the harness you run in, not of another one that happens to be installed: its models are not yours to use here.

## Claude Code

- **List**: the values the Agent tool's `model` accepts. Strong `opus`, everyday `sonnet`; each means the current version. To pin a version: `ANTHROPIC_DEFAULT_OPUS_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL`.
- **Subagent**: the Agent tool's `model` and `effort`, per call. `CLAUDE_CODE_EFFORT_LEVEL`, if set, overrides every reasoning level: tell the owner.
- **Session**: `/model opus`, `/effort high`.
- **Window**: 200k is `CLAUDE_CODE_DISABLE_1M_CONTEXT=1`; it covers the session and its subagents, there is no per-subagent setting. If it is not set and the owner chose 200k, add `"env": {"CLAUDE_CODE_DISABLE_1M_CONTEXT": "1"}` to `.claude/settings.local.json`, keeping what the file already has, and keep the file out of git (below). It works from the next session: say so.

## OpenCode

- **List**: `opencode models` prints `provider/model` for the connected providers. Reasoning levels are variants, `provider/model#high`; their names differ per model, and an unknown one is an error. Not sure a variant exists → leave it out and say so.
- **Subagent**: the call takes no model. It comes from the agent's file; without one the subagent inherits the session's model. So a model per role needs agent files, see below: `.opencode/agents/<name>.md` with `description`, `mode: subagent`, `model: provider/model#variant`.
- **Session**: `/models`.

## Codex

- **List**: the models named in the spawn tool's description, if it names any. Otherwise ask the owner to open `/model` and name two. `~/.codex/models_cache.json` lists models with their reasoning levels, but it can be months old: check `fetched_at`, and use it only as a hint the owner confirms.
- **Subagent**: `spawn_agent` with a model and reasoning effort, if its parameters have them. Otherwise agent files `.codex/agents/<name>.toml` with `name`, `description`, `developer_instructions`, `model`, `model_reasoning_effort`.
- **Session**: `/model`, which also sets the reasoning.

## Cursor

- **List**: the models named in the subagent tool's description. In the CLI also `agent models` (older: `cursor-agent models`). In the editor there may be no list: ask the owner to name two from the model picker.
- **Subagent**: the model in the call, if the tool accepts one. Otherwise agent files `.cursor/agents/<name>.md` with `name`, `description`, `model: <id>`; reasoning goes in brackets where the model has it, `<id>[effort=high]`. Cursor quietly falls back to another model when the plan or an admin does not allow the chosen one: tell the owner once.
- **Session**: the model picker, or `/model` in the CLI.

## Gemini CLI

- **List**: no command prints it. Ask the owner to open `/model` and name two: usually a Pro for strong and a Flash for everyday.
- **Subagent**: the call takes no model. Agent files `.gemini/agents/<name>.md` with `name`, `description`, `model`. `/model` does not change a subagent's model. No reasoning setting per agent: say so.
- **Session**: `/model`.

## Any other

Read your subagent tool's parameters. It takes a model → use the names it lists. It does not → everything runs on the session's model; offer to switch the session between commands. No subagents → the same.

## Agent files

Only where the call itself cannot carry the model, and only after the owner picked an option that says files will be created.

- One file per distinct pair of model and reasoning in MODELS.md, named by it: `golden-strong-high`, `golden-everyday-medium`. The body is one line: "Follow the brief in the prompt exactly." The brief still comes with each call.
- A file of that name exists → read it; change it only if it is ours and the model differs.
- Keep local files out of git: if `git check-ignore` does not list the file, add it to the file `git rev-parse --git-path info/exclude` prints.
- The new agent does not show up among the available ones → tell the owner to restart the session, and run on the session's model until then.
