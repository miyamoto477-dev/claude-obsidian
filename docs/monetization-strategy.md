# claude-obsidian Monetization Strategy

**Version:** 1.0 (2026-06-26)
**Branch:** claude/monetization-strategy-pofwrp

---

## Current State

claude-obsidian is MIT-licensed, free, and open-source. One revenue channel exists today:

- **AI Marketing Hub Pro** (Skool community): Pro members get early access to in-development features via the `AI-Marketing-Hub/claude-obsidian` org mirror, plus direct collaboration and community.

This document maps a multi-tier monetization stack that preserves the open-source core while building compounding revenue.

---

## Principles

1. **Open core stays free.** The public MIT release must remain fully functional. Monetization layers on top, never replaces.
2. **Value compounds with usage.** Pricing should reward users who embed claude-obsidian deeply in their workflow.
3. **Community is product.** The Pro Hub Challenge model (community → contribution → integration) is itself a distribution flywheel.
4. **No paywalled knowledge.** Docs, guides, and educational content stay public. Revenue comes from time savings and leverage.

---

## Revenue Stack

### Tier 1 — Community Membership (Active Now)

**Channel:** [AI Marketing Hub Pro on Skool](https://www.skool.com/ai-marketing-hub-pro)

What Pro members get:
- Early access to features before public release (typically 2-4 weeks ahead)
- Install from `AI-Marketing-Hub/claude-obsidian` org mirror
- Direct collaboration with the author
- Access to Pro Hub Challenges (community builds, prize pools in Claude Credits)
- Monthly deep-dive sessions on new releases

**Target price point:** $29-49/month

**Growth levers:**
- Every Pro Hub Challenge generates 5-10 submissions, all of which are marketing content
- Winners get attribution in the plugin itself (`original_author` in SKILL.md) — visible to every user
- Challenge results drive GitHub stars and blog traffic

---

### Tier 2 — Templates and Vault Starters (Near-term)

Pre-configured vault bundles for specific use cases, sold as one-time purchases:

| Template | Use Case | Price |
|----------|----------|-------|
| Research Vault | Academic / PhD workflows, citation management | $29 |
| Marketing Vault | SEO, content strategy, competitor tracking | $29 |
| Engineering Vault | Architecture decisions, post-mortems, runbooks | $29 |
| Consulting Vault | Client deliverables, proposal knowledge base | $49 |
| Enterprise Starter | Multi-user setup with PARA methodology pre-wired | $99 |

Each template includes:
- Pre-structured wiki directories for the domain
- Domain-specific `.raw/` ingestion prompts
- Curated Obsidian plugin recommendations
- A 30-minute onboarding guide

**Distribution:** Gumroad or Lemon Squeezy (simple, no infrastructure required)

**Volume assumption:** 50 sales/month across templates = $2,000-3,000/month

---

### Tier 3 — claude-obsidian Pro Skills (Medium-term)

A small set of skills available to Pro members before public release or exclusively:

| Skill | Description | Status |
|-------|-------------|--------|
| `wiki-agent` | Multi-agent wiki builder — parallel ingestion across 10+ sources | In development |
| `wiki-export` | Export wiki to PDF, Notion, Confluence, or static site | Planned |
| `wiki-collab` | Multi-user vault with conflict resolution and attribution | Planned v2.0 |
| `wiki-schedule` | Cron-based autoresearch on a schedule | Planned |

These skills ship to Pro members first (4-8 week lead). After stabilization, they land in the public MIT release. This keeps the open-source promise while rewarding membership.

---

### Tier 4 — Enterprise Licensing (Long-term)

**Target:** Teams of 3-20 knowledge workers (agencies, research firms, boutique consultancies)

**What enterprises need that the free version does not cover:**
- Admin-controlled vault structure (enforce methodology, prevent freeform edits)
- Audit log of all ingestions and queries
- SSO / GitHub org access control for org mirror
- SLA on bug fixes and compatibility with new Claude Code versions
- Dedicated onboarding call

**Pricing model:** Annual contract, $500-2,000/seat/year depending on seat count and SLA tier

**Sales motion:** Inbound from Pro Hub → direct outreach → 30-minute discovery call

---

### Tier 5 — Consulting and Setup (Opportunistic)

One-time engagements for teams that want claude-obsidian deployed and configured for their specific workflow:

- **Vault architecture session** (2h): Define knowledge taxonomy, choose methodology mode, configure autoresearch program. $500.
- **Full setup engagement** (1 week): Install, configure, train 2-3 internal champions, deliver a starter vault. $2,000-5,000.
- **Ongoing retainer**: Monthly check-in, quarterly vault health audit, priority support. $500/month.

This tier does not scale well alone but generates case studies that drive Tier 3 and 4 adoption.

---

## Distribution Channels

### Channel 1 — GitHub (Primary)

Stars and forks drive organic discovery. Every release creates a GitHub moment:
- Release notes in `docs/releases/`
- Social preview card (`assets/social-preview.png`)
- `/release-blog` generates a blog post at agricidaniel.com/blog/

**Action:** Each major release (x.x.0) must have a blog post within 48 hours of the tag. Minor patches (x.x.x) skip the blog.

### Channel 2 — Blog (SEO)

agricidaniel.com/blog/ targets long-tail queries:
- "obsidian ai notetaker"
- "claude code obsidian plugin"
- "llm wiki pattern karpathy"
- "second brain ai claude"

The `/release-blog` skill automates SEO-optimized posts. Content compounds: each post links to previous posts and the GitHub repo.

### Channel 3 — Pro Hub Challenge (Community Loop)

The challenge model is a distribution machine:
1. Announce challenge in Skool + GitHub + blog
2. Members build and submit (5-10 submissions per challenge)
3. Best submissions integrated into the plugin with attribution
4. Integration → PR → GitHub activity → new stars
5. Winners promoted in next blog post

**Cadence:** One challenge per major release cycle (quarterly).

### Channel 4 — Agent Skills Marketplace

The plugin is already listed as a Claude Code plugin (`[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-Compatible-blue)](https://agentskills.io)`). As the skills marketplace grows, organic installs increase.

**Action:** Keep marketplace.json current with every release. Add demo GIF to listing if the marketplace supports it.

---

## Metrics to Track

| Metric | Target (6 months) | Current |
|--------|-------------------|---------|
| GitHub stars | 1,000 | — |
| Pro Hub members | 200 | — |
| Monthly template sales | 50 units | 0 |
| Enterprise leads | 5 in pipeline | 0 |
| Blog organic sessions/month | 5,000 | — |

---

## 90-Day Action Plan

**Month 1: Foundations**
- [ ] Set up Gumroad/Lemon Squeezy storefront
- [ ] Ship first template (Marketing Vault) with landing page on blog
- [ ] Define Pro Hub pricing tier explicitly in README and Skool community
- [ ] Run Pro Hub Challenge #3 (scope: wiki templates or vault starters)

**Month 2: Content Flywheel**
- [ ] Publish 4 SEO blog posts targeting the keyword clusters above
- [ ] Create a 5-minute demo video for the GitHub README and blog
- [ ] Submit the plugin to any Claude Code plugin directories or newsletters

**Month 3: Enterprise Signal**
- [ ] Reach out to 10 agencies or consulting firms in the Skool community
- [ ] Offer 3 free vault architecture sessions in exchange for case studies
- [ ] Draft enterprise pricing page (even if not public yet)

---

## What Not To Do

- Do not paywalled the public release or add feature flags that degrade the free tier. This kills GitHub stars and community trust.
- Do not build a SaaS hosting product before validating that users want managed vaults. Prove it with consulting first.
- Do not run too many challenges simultaneously. One per quarter keeps quality high and avoids community fatigue.
- Do not price templates above $49 without a strong domain-specific value prop. The buyer is an individual, not a team.
