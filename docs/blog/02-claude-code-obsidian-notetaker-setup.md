---
title: "How to Turn Claude Code into a Persistent AI Notetaker for Obsidian"
slug: claude-code-obsidian-notetaker-setup
description: "Step-by-step setup guide: install claude-obsidian, ingest your first source, and start building a compounding knowledge base with Claude Code and Obsidian in under 15 minutes."
keywords:
  - claude code obsidian
  - obsidian claude ai notetaker setup
  - claude obsidian plugin install
  - ai notetaker obsidian setup
  - claude code knowledge base
published: 2026-06-26
updated: 2026-06-26
category: tutorial
internal_links:
  - /blog/best-ai-notetaker-obsidian-2026
  - /blog/ai-second-brain-vs-rag-why-notes-should-compound
faq_schema: true
---

# How to Turn Claude Code into a Persistent AI Notetaker for Obsidian

Claude Code is a CLI for working with Claude on code and text tasks. By itself it's a powerful assistant, but it forgets everything between sessions. claude-obsidian fixes that: it gives Claude a persistent, compounding wiki inside your Obsidian vault that survives across sessions, projects, and months.

This guide walks through setup and first use. Estimated time: 10-15 minutes.

---

## What You'll Build

By the end of this guide, you'll have:

- An Obsidian vault that Claude uses as a persistent knowledge base
- A working ingest pipeline (drop source → Claude synthesizes → wiki grows)
- A query workflow (ask question → Claude reads wiki → cites answer)

The wiki stores everything Claude synthesizes. Next session, next week, next year — the knowledge is still there.

---

## Prerequisites

- [Obsidian](https://obsidian.md) installed
- [Claude Code CLI](https://code.claude.com) installed and authenticated (`claude --version` should work)
- An Anthropic API key (for ingestion; queries that only read the wiki don't require API calls)

---

## Step 1: Install the Plugin

claude-obsidian registers itself as a Claude Code plugin via a marketplace catalog. Two commands:

```bash
# Add the plugin catalog
claude plugin marketplace add https://raw.githubusercontent.com/AgriciDaniel/claude-obsidian/main/marketplace.json

# Install the plugin
claude plugin install claude-obsidian@agricidaniel-claude-obsidian
```

Verify:

```bash
claude plugin list
# Should show: claude-obsidian@agricidaniel-claude-obsidian
```

---

## Step 2: Open the Vault in Obsidian

The plugin directory is itself an Obsidian vault. Open it directly:

1. Open Obsidian
2. Open Vault → select the claude-obsidian plugin directory (typically `~/.claude/plugins/claude-obsidian@agricidaniel-claude-obsidian/`)
3. Trust the vault when prompted

You'll see the vault structure:

```
.raw/          ← drop sources here (hidden in Obsidian)
wiki/          ← Claude writes here
_templates/    ← Obsidian Templater templates
```

Alternatively, point the plugin at an existing vault directory by setting `CLAUDE_OBSIDIAN_VAULT_PATH` in your environment.

---

## Step 3: Run First-Time Setup

In Claude Code, run:

```
/wiki
```

Claude will:
- Check the vault structure
- Create any missing directories (`wiki/`, `wiki/concepts/`, `wiki/sources/`, etc.)
- Write `wiki/index.md`, `wiki/hot.md`, and `wiki/log.md` if absent
- Confirm setup status

---

## Step 4: Ingest Your First Source

Drop a file into `.raw/`. Any format works: PDF, Markdown, plain text, HTML.

Example:

```bash
cp ~/Downloads/research-paper.pdf .raw/
```

Then tell Claude:

```
ingest research-paper.pdf
```

Claude will:
1. Read the source
2. Write a structured wiki page under `wiki/sources/`
3. Extract concepts and write or update `wiki/concepts/` pages
4. Update `wiki/index.md` and `wiki/log.md`
5. Update `wiki/hot.md` with a summary of what was just ingested

The `.raw/` file is never modified. All synthesis goes into `wiki/`.

---

## Step 5: Ask Your First Question

```
query: What are the main claims in research-paper.pdf?
```

Claude will:
1. Read `wiki/hot.md` (recent context, instant)
2. If needed, read `wiki/index.md` to find relevant pages
3. Read the relevant source summary and concept pages
4. Answer with citations pointing to wiki pages and the original source

The answer cites specific wiki pages: `[[research-paper-summary]]`, `[[concept-name]]`. You can click through in Obsidian.

---

## Step 6 (Optional): Enable Hybrid Retrieval

For large vaults (50+ pages), enable the v1.7 hybrid retrieval layer:

```bash
bash bin/setup-retrieve.sh
```

This adds BM25 indexing + cosine reranking on top of the contextual prefix system. Queries that don't match exact keywords get answered more accurately. Setup takes about 5 minutes and requires no cloud services.

---

## Step 7 (Optional): Choose a Methodology Mode

If you have an organizational preference, set it once:

```bash
bash bin/setup-mode.sh
```

Options: **Generic** (no opinion, default), **LYT** (Maps of Content + atomic notes), **PARA** (Projects / Areas / Resources / Archives), **Zettelkasten** (timestamped IDs, flat, dense linking).

The mode affects how new pages are filed. Existing pages are not moved.

---

## What Happens Over Time

The wiki grows with every ingest:

- New sources add source summaries + extract concept pages
- Repeated concepts on the same topic accumulate cross-references
- `wiki/hot.md` always reflects the most recent work
- `wiki/log.md` is a chronological record of every ingest and query

After 10-15 ingests, the wiki starts to feel genuinely interconnected. Cross-references appear automatically. Questions get richer answers because Claude has more to draw from.

Run `lint the wiki` every 10-15 ingests to catch orphan pages, missing cross-references, and gaps.

---

## Common Questions

**Can I use my existing Obsidian vault?**
Yes. Set `CLAUDE_OBSIDIAN_VAULT_PATH` to your existing vault path. Claude will create `wiki/` inside it and respect any existing structure. The `.raw/` folder will be created if absent.

**Does ingestion overwrite existing notes?**
No. Existing notes are never modified unless you explicitly tell Claude to update them. New synthesis is additive.

**What's the difference between `/wiki` and `ingest`?**
`/wiki` is the setup and routing command. `ingest [source]` is the ingestion command that synthesizes a source into the wiki.

**How much does it cost per ingest?**
Typical source ingestion (PDF or long article) costs $0.01-0.05 in Claude API credits depending on document length and the model used. Queries that only read the wiki (no new synthesis) have minimal cost.

**Can multiple people use the same vault?**
v1.7+ ships per-file advisory locking (`scripts/wiki-lock.sh`) that prevents write conflicts when multiple sessions ingest simultaneously. Full multi-user support with conflict resolution is on the v2.0 roadmap.

---

## Next Steps

- [The Best AI Notetaker for Obsidian in 2026](/blog/best-ai-notetaker-obsidian-2026) — see how claude-obsidian compares to Copilot, Smart Connections, and NotebookLM
- [AI Second Brain vs RAG](/blog/ai-second-brain-vs-rag-why-notes-should-compound) — why the wiki pattern beats retrieval-augmented generation for long-term knowledge

---

*claude-obsidian is free and MIT-licensed. [GitHub repo](https://github.com/AgriciDaniel/claude-obsidian). Join the [AI Marketing Hub Pro](https://www.skool.com/ai-marketing-hub-pro) community for early access to in-development features.*
