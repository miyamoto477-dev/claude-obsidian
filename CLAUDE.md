# claude-obsidian — Claude + Obsidian Wiki Vault

This folder is both a Claude Code plugin and an Obsidian vault.

**Plugin name:** `claude-obsidian` **v1.9.2** — "Compound Vault + Thinking Framework"
**Skills:** 15 total (see table below)
**Vault path:** This directory (open in Obsidian directly)

Companion docs:
- [docs/compound-vault-guide.md](docs/compound-vault-guide.md) — v1.7 Compound Vault design
- [docs/methodology-modes-guide.md](docs/methodology-modes-guide.md) — v1.8 methodology modes
- [docs/install-guide.md](docs/install-guide.md) — setup walkthrough

## What This Vault Is For

This vault demonstrates the LLM Wiki pattern — a persistent, compounding knowledge base for Claude + Obsidian. Drop any source, ask any question, and the wiki grows richer with every session.

## Repository Layout

```
.claude-plugin/         Plugin manifest (plugin.json, marketplace.json)
.github/                CI workflows, issue/PR templates
.obsidian/              Obsidian config (workspace, snippets, community plugins)
.raw/                   Source documents — immutable; Claude reads but never modifies
.vault-meta/            Runtime state (locks, caches, transport snapshot) — gitignored
agents/                 Sub-agent definitions (verifier, wiki-ingest, wiki-lint)
assets/                 SVG diagrams, social preview image
bin/                    One-time setup scripts (setup-*.sh)
commands/               Legacy command stubs (wiki.md, save.md, autoresearch.md, canvas.md)
docs/                   Design docs, install guide, methodology guide, audit reports
hooks/                  hooks.json — Claude Code lifecycle hooks
scripts/                Python + shell scripts for retrieval, locking, transport
skills/                 Skill definitions — one folder per skill, each has SKILL.md
tests/                  Hermetic test suite (Python + shell)
wiki/                   Claude-generated knowledge base
_templates/             Obsidian Templater templates (concept, entity, source, question, comparison)
```

## Vault Structure

```
wiki/
├── index.md            master catalog of all pages
├── log.md              chronological record of all operations
├── hot.md              hot cache: recent context summary (~500 words, read at session start)
├── overview.md         executive summary of the whole wiki
├── sources/            one summary page per raw source
├── entities/           people, orgs, products, repos
├── concepts/           ideas, patterns, frameworks
├── comparisons/        side-by-side analyses
├── questions/          filed answers to user queries
├── folds/              DragonScale log rollups (wiki-fold)
├── canvases/           Obsidian canvas files
├── references/         transport fallback map, methodology modes reference
└── meta/               session notes, release artifacts, benchmarks
```

## How to Use

Drop a source file into `.raw/`, then tell Claude: "ingest [filename]".

Ask any question. Claude reads the index first, then drills into relevant pages.

Run `/wiki` to scaffold a new vault or check setup status.

Run "lint the wiki" every 10–15 ingests to catch orphans and gaps.

## Plugin Skills (v1.9.2 — 15 skills)

| Skill | Folder | Trigger phrases |
|-------|--------|-----------------|
| `/wiki` | `skills/wiki/` | Setup, scaffold, route to sub-skills |
| `wiki-ingest` | `skills/wiki-ingest/` | "ingest [source]", batch ingest |
| `wiki-query` | `skills/wiki-query/` | "query:", "what do you know about" |
| `wiki-lint` | `skills/wiki-lint/` | "lint the wiki", health check |
| `wiki-fold` | `skills/wiki-fold/` | "fold the log", log rollup (DragonScale Mechanism 1) |
| `/save` | `skills/save/` | File the current conversation as a structured wiki note |
| `/autoresearch` | `skills/autoresearch/` | Autonomous research loop: search, fetch, synthesize, file |
| `/canvas` | `skills/canvas/` | Visual layer: add images, PDFs, notes to Obsidian canvas |
| `/wiki-cli` | `skills/wiki-cli/` | Obsidian CLI transport wrapper; default mutation path on desktop |
| `/wiki-retrieve` | `skills/wiki-retrieve/` | Hybrid contextual + BM25 + cosine-rerank retrieval (opt-in) |
| `/wiki-mode` | `skills/wiki-mode/` | Methodology modes (LYT / PARA / Zettelkasten / Generic) |
| `/think` | `skills/think/` | 10-principle thinking loop (OBSERVE×2 LISTEN THINK CONNECT×2 FEEL ACCEPT CREATE GROW) |
| `defuddle` | `skills/defuddle/` | Clean and extract article text from a URL |
| `obsidian-markdown` | `skills/obsidian-markdown/` | Obsidian syntax: wikilinks, callouts, embeds |
| `obsidian-bases` | `skills/obsidian-bases/` | Obsidian Bases `.base` file queries |

### Skill file conventions

Every skill lives at `skills/<name>/SKILL.md` with YAML frontmatter:

```yaml
---
name: <skill-name>
description: >
  Trigger phrases included here so the skill auto-routes.
  ...
allowed-tools: Read Write Edit Glob Grep Bash   # optional; kepano-style skills omit this
---
```

New skills use only `name` and `description` (kepano convention). Older skills carry `allowed-tools` for Claude Code compatibility; cross-platform agents should ignore that field.

## Agents

Sub-agents live in `agents/`. Each has YAML frontmatter with `name`, `description`, `model`, `maxTurns`, and `tools` (comma-separated).

| Agent | Purpose |
|-------|---------|
| `agents/verifier.md` | Pre-commit specialist — reads staged diff, applies six-cut + agent kernel, returns BLOCKER/HIGH/MEDIUM/LOW findings |
| `agents/wiki-ingest.md` | Parallel batch-ingest sub-agent; must acquire locks before writing pages |
| `agents/wiki-lint.md` | Wiki health-check sub-agent |

**Pre-commit workflow:** After staging changes but BEFORE `git commit`, dispatch the verifier agent. It is read-only (`Read`, `Grep`, `Glob`, `Bash`) and advisory only — it never modifies files.

## Transport (v1.7+)

`scripts/detect-transport.sh` writes `.vault-meta/transport.json` on first run and refreshes weekly. Skills consult it before mutating the vault. Fallback chain: **Obsidian CLI → mcp-obsidian → mcpvault → filesystem** (filesystem is always-available floor).

Decision tree: [wiki/references/transport-fallback.md](wiki/references/transport-fallback.md)

Manual override: set `"manual_override": true` in `transport.json` to preserve your `preferred` and `fallback_chain` across auto-detection refreshes.

## Concurrency (v1.7+)

`scripts/wiki-lock.sh` provides per-file advisory locks for safe multi-writer ingest.

- Every wiki page write must be guarded by `wiki-lock acquire` / `release`
- Stale-lock default: 60 s per acquire; `clear-stale --max-age 3600` is run automatically at SessionStart
- The PostToolUse hook defers `git add` while any lock is held
- Symlink canonicalization via `os.path.realpath` prevents path-escape attacks

## Methodology Modes (v1.8+)

Pick an organizational style for the vault via `bash bin/setup-mode.sh`. Mode is written to `.vault-meta/mode.json` (gitignored by default; `git add -f` to commit).

| Mode | Style |
|------|-------|
| `generic` | v1.7 default — no opinion on structure |
| `LYT` | Linking Your Thinking — MOCs + atomic notes |
| `PARA` | Projects / Areas / Resources / Archives |
| `Zettelkasten` | Timestamped IDs, flat, dense linking |

`wiki-ingest`, `save`, and `autoresearch` all call `python3 scripts/wiki-mode.py route <type> "<name>"` before filing new pages. Full guide: [docs/methodology-modes-guide.md](docs/methodology-modes-guide.md).

## DragonScale Memory (v1.5+, opt-in)

Optional extension adding four mechanisms on top of the base wiki. Install via `bash bin/setup-dragonscale.sh`.

| Mechanism | What it does |
|-----------|-------------|
| 1 — Fold | `wiki-fold` skill rolls up `wiki/log.md` entries into `wiki/folds/` meta-pages |
| 2 — Addresses | `scripts/allocate-address.sh` assigns deterministic `address: c-NNNNNN` frontmatter; tracked in `.raw/.manifest.json` |
| 3 — Semantic tiling | `scripts/tiling-check.py` flags candidate duplicate pages via cosine similarity on local nomic-embed-text (ollama) |
| 4 — Boundary-first autoresearch | `scripts/boundary-score.py` ranks frontier pages by `(out_degree − in_degree) × recency`; `/autoresearch` without a topic offers the top-5 candidates |

## Hybrid Retrieval Pipeline (v1.7+, opt-in)

Install via `bash bin/setup-retrieve.sh`. Implements Anthropic's Sept 2024 Contextual Retrieval pattern.

```
Stage 1 (contextual prefix)   scripts/contextual-prefix.py
    ↓  Anthropic API (--allow-egress) | claude CLI | synthetic (default)
Stage 2 (BM25 index)          scripts/bm25-index.py   (Okapi BM25, pure stdlib)
Stage 3 (cosine rerank)       scripts/rerank.py        (nomic-embed-text via ollama)
Stage 4 (orchestration)       scripts/retrieve.py      (BM25 top-20 → rerank top-5)
```

**Data egress:** `scripts/contextual-prefix.py` requires `--allow-egress` before selecting tier-1 (Anthropic API) or tier-2 (claude CLI). Default tier is synthetic (no outbound calls). The setup script prompts for consent before proceeding with non-synthetic tiers.

**Prompt caching (v1.9.2):** `contextual-prefix.py` attaches `cache_control` only when the page body clears the Haiku 4.5 minimum cacheable size (16 384 chars / ~4 096 tokens). Cache telemetry is logged as `cache: wrote=<N> read=<N> tok` (token counts only, never page content).

## Lifecycle Hooks (`hooks/hooks.json`)

| Hook | Trigger | What it does |
|------|---------|--------------|
| `SessionStart` | session startup / resume | Reads `wiki/hot.md` silently; runs `wiki-lock.sh clear-stale --max-age 3600` |
| `PostCompact` | context compaction | Re-reads `wiki/hot.md` to restore hot cache |
| `PostToolUse` | any `Write` or `Edit` | Auto-commits `wiki/`, `.raw/`, `.vault-meta/` — defers if locks are held; skipped if `.vault-meta/auto-commit.disabled` exists |
| `Stop` | session end | Prints a reminder to update `wiki/hot.md` if wiki pages changed |

Auto-commit opt-out: `touch .vault-meta/auto-commit.disabled`

## Scripts Reference

| Script | Purpose |
|--------|---------|
| `scripts/detect-transport.sh` | Probe + snapshot vault transport capabilities |
| `scripts/wiki-lock.sh` | Per-file advisory locking (acquire / release / list / clear-stale / validate_path) |
| `scripts/wiki-mode.py` | Methodology mode router (`get`, `set`, `route`, `id`, `templates`, `config`) |
| `scripts/contextual-prefix.py` | Generate contextual prefixes for BM25 indexing (3-tier auto) |
| `scripts/bm25-index.py` | Build / query Okapi BM25 index over wiki pages |
| `scripts/rerank.py` | Cosine rerank via nomic-embed-text (ollama); embed-cache with non-blocking lock |
| `scripts/retrieve.py` | Retrieval orchestrator: BM25 top-20 → rerank top-5 |
| `scripts/allocate-address.sh` | Flock-guarded atomic address allocator (DragonScale Mechanism 2) |
| `scripts/tiling-check.py` | Semantic duplicate detection (DragonScale Mechanism 3) |
| `scripts/boundary-score.py` | Frontier page scoring (DragonScale Mechanism 4) |
| `scripts/benchmark-runner.py` | Run the 50-query retrieval benchmark |
| `scripts/baseline-v16.py` | v1.6 retrieval baseline for benchmark comparisons |

## Test Suite

Run all 9 hermetic suites (zero network, zero ollama dependency):

```bash
make test
```

Individual targets:

| Target | Script under test |
|--------|-------------------|
| `make test-address` | `scripts/allocate-address.sh` |
| `make test-tiling` | `scripts/tiling-check.py` |
| `make test-boundary` | `scripts/boundary-score.py` |
| `make test-bm25` | `scripts/bm25-index.py` |
| `make test-retrieve` | `scripts/retrieve.py` + `rerank.py` |
| `make test-lock` | `scripts/wiki-lock.sh` |
| `make test-concurrent` | multi-writer correctness gate (10 parallel workers) |
| `make test-mode` | `scripts/wiki-mode.py` |
| `make test-contextual` | `scripts/contextual-prefix.py` cache-floor decisions |

CI: `.github/workflows/test.yml` runs `make test` on every push/PR to `main`. A second job validates SKILL.md YAML frontmatter, agent `tools:` declarations, and plugin manifest JSON validity.

## Development Workflow

### Commit conventions

Use present-tense imperative prefixes:

```
wiki: auto-commit 2026-06-29 14:30
fix: <what was broken>
feat: <what was added>
docs: <doc change>
test: <test change>
chore: <tooling / CI>
```

### Before committing non-trivial changes

1. `make test` — all 9 suites must pass
2. Stage the files: `git add <specific files>`
3. Dispatch `agents/verifier.md` — wait for SHIP verdict (0 BLOCKER, 0 HIGH)
4. `git commit`

### Setup targets

```bash
bash bin/setup-vault.sh        # scaffold new vault (run once)
bash bin/setup-retrieve.sh     # opt-in: hybrid retrieval pipeline
bash bin/setup-dragonscale.sh  # opt-in: DragonScale Memory mechanisms 1–4
bash bin/setup-mode.sh         # opt-in: pick methodology mode (LYT/PARA/Zettel/Generic)
bash bin/setup-multi-agent.sh  # opt-in: symlink skills for Codex CLI / OpenCode
```

### Clean runtime state

```bash
make clean-test-state
```

Removes lockfiles, caches, and regenerable `.vault-meta/` artifacts without touching committed state files (`counter.txt`, `tiling-thresholds.json`, `legacy-pages.txt`).

## Cross-Project Access

To reference this wiki from another Claude Code project, add to that project's CLAUDE.md:

```markdown
## Wiki Knowledge Base
Path: /path/to/this/vault

When you need context not already in this project:
1. Read wiki/hot.md first (recent context, ~500 words)
2. If not enough, read wiki/index.md
3. If you need domain specifics, read wiki/<domain>/_index.md
4. Only then read individual wiki pages

Do NOT read the wiki for general coding questions or things already in this project.
```

## Pre-commit Verifier (v1.7.1+)

After staging changes for a non-trivial workstream but BEFORE running `git commit`, dispatch the `verifier` agent (`agents/verifier.md`). It reads `git diff --cached`, applies the /best-practices six-cut + agent kernel, and returns findings in four tiers (BLOCKER / HIGH / MEDIUM / LOW) with file:line citations. The agent has read-only tools — it can inspect but never modify, so its output is purely advisory.

Six-cut checklist the verifier applies:
1. **read before write** — no unread files referenced
2. **name like the next reader is hostile** — clear identifiers
3. **smallest unit that works** — no dead code or unreachable branches
4. **delete more than you add** — v_prev cruft pruned
5. **evidence over intuition** — hermetic test for every new code path
6. **failure is the spec** — every new failure mode has explicit handling

Four always-check items: data egress consent, atomic operations, failure-mode rollback, git hygiene (runtime artifacts in `.gitignore`).

## MCP (Optional)

If you configured the MCP server, Claude can read and write vault notes directly.
See `skills/wiki/references/mcp-setup.md` for setup instructions.

## Release Blog Post

After cutting a new release (`git tag` + `gh release create`), run:

```
/release-blog
```

This generates a blog post on https://agricidaniel.com/blog/, handles cover image generation, SEO metadata, FAQ schema, internal linking, sitemap/llms.txt updates, Vercel deployment, and Google indexing.

## Key Invariants for AI Assistants

- **Never modify `.raw/`** — source documents are immutable; only `.raw/.manifest.json` is wiki-ingest-maintained
- **Acquire a lock before every wiki page write** — `bash scripts/wiki-lock.sh acquire wiki/<page>.md`; always release in cleanup
- **Consult transport before mutating** — read `.vault-meta/transport.json` (auto-created by `detect-transport.sh`)
- **Data egress requires explicit consent** — any outbound network call or subprocess to a remote must have a user-visible opt-in gate; compare to `--allow-egress` and `--allow-remote-ollama` precedents
- **Auto-commit is per-session, per-hook** — the PostToolUse hook stages `wiki/`, `.raw/`, `.vault-meta/` only; do not expand its scope without updating hooks.json
- **Read `wiki/hot.md` at session start** — if it exists, silently load it to restore recent context; do not announce this
- **Update `wiki/hot.md` at session end** — if wiki pages changed, overwrite `hot.md` with a ≤500-word summary (Last Updated / Key Recent Facts / Recent Changes / Active Threads)
