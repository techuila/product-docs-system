---
name: product-discovery
description: Interview the user about their product/project, then generate a complete product documentation set (product overview, product specification with all features and detailed specs, and brand guidelines including domain-name availability checks and domain suggestions). Writes everything into docs/, links it from CLAUDE.md, and saves a shared memory file. Use when starting a new product, when the user says "set up product docs", "document this product", "create a product spec / brand guidelines", "product discovery", or when no docs/product-context.md exists yet.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, AskUserQuestion, WebSearch
---

# Product Discovery

Turn a fuzzy product idea into a complete, browsable documentation set that
becomes the project's single source of truth. The output feeds every other
skill through the `inject-product-memory` SessionStart hook.

## What this skill produces

All files go in the repository's `docs/` folder with human-friendly names:

| File | Purpose |
|------|---------|
| `docs/README.md` | Index linking every product doc |
| `docs/product-overview.md` | Vision, problem, users, value, market, success metrics |
| `docs/product-specification.md` | Every feature, with detailed specs, organized & IDed |
| `docs/brand-guidelines.md` | Name, voice, visual identity, domains (with availability) |
| `docs/product-context.md` | Compact shared **memory** — what the hook injects everywhere |
| `docs/prds/` | (created empty) where `feature-to-prd` writes PRDs |

It also adds a **Product Documentation** section to `CLAUDE.md` so Claude
always knows these docs exist and where to find them.

## Workflow

Follow these steps in order. Do not skip the interview — the quality of every
downstream skill depends on it.

### Step 1 — Locate the project

- Confirm you are in a git repository (`git rev-parse --show-toplevel`).
  If not, ask the user for the project directory or offer to `git init`.
- Check whether `docs/product-context.md` already exists.
  - If it exists: this is an **update**. Read all existing docs first, then
    ask the user what changed and only revise affected sections.
  - If not: this is a **fresh discovery**. Continue to Step 2.

### Step 2 — Interview the user

Use the `AskUserQuestion` tool. Ask in **batches** (3–4 questions at a time),
not one giant list. Always allow the user to answer freely ("Other"). Cover:

**Batch A — Product fundamentals**
- What is the product, in one sentence?
- What problem does it solve, and for whom (target users / segments)?
- What is the core value proposition / "why now"?
- Product stage (idea, prototype, MVP, scaling) and platform (web, mobile, API, desktop).

**Batch B — Features & scope**
- What are the must-have features for v1? (capture as many as the user gives)
- What is explicitly out of scope / for later?
- Any key constraints (tech stack, integrations, compliance, budget, deadline)?
- Who are the main competitors or comparable products?

**Batch C — Brand & identity**
- Desired brand personality (e.g. playful, premium, minimal, bold, trustworthy).
- Any existing name, or should the skill suggest names?
- Tone of voice and the audience's emotional state when they use the product.
- Color / visual preferences, and brands they admire.

Ask sharp follow-ups whenever an answer is vague. For features, keep probing
until each feature has enough detail to spec it (inputs, behavior, outputs,
edge cases). Use `WebSearch` to sanity-check competitors or market claims when
useful.

### Step 3 — Brand name & domain availability

- If the user has no fixed name, propose **5–8 candidate names** that fit the
  brand personality. For each, derive 2–4 domain candidates
  (`.com`, `.io`, `.app`, `.ai`, plus relevant TLDs).
- Check availability with the bundled script — never guess. It ships in this
  skill's `scripts/` folder; resolve it wherever the skill is installed:

  ```bash
  DOMAIN_SCRIPT="$(find ~/.claude/skills ~/.agents/skills -path '*product-discovery/scripts/check-domain.sh' 2>/dev/null | head -1)"
  bash "$DOMAIN_SCRIPT" name1.com name1.io name2.com name2.app
  ```

  It prints `AVAILABLE`, `REGISTERED`, or `UNKNOWN` per domain (RDAP with a
  `whois` fallback). Batch the calls.
- Present a ranked shortlist: name + which domains are AVAILABLE. Recommend a
  primary domain and a fallback. Let the user pick or ask for more options.
- If the user already has a name, just check its domain set and suggest
  alternatives if the preferred TLD is taken.

### Step 4 — Generate the documentation

Read `references/doc-templates.md` for the structure of each document, then
write all four files into `docs/`. Requirements:

- **Feature IDs**: every feature in `product-specification.md` gets a stable
  ID like `F-001`, `F-002`, … in a "Feature ID" column / heading. The
  `feature-to-prd` skill relies on these IDs.
- Each feature spec includes: description, user story, detailed behavior,
  inputs/outputs, states & edge cases, acceptance criteria, priority
  (P0/P1/P2), and dependencies.
- `brand-guidelines.md` records the chosen name, the domain availability
  results (with the check date), the recommended domain, voice & tone,
  color direction, typography direction, and logo/imagery direction.
- `product-context.md` is a **compact** (under ~200 lines) digest: one-liner,
  problem, users, value prop, the feature ID list with one-line summaries,
  brand name + primary domain, and current stage. This is the memory file —
  keep it tight and current.
- `docs/README.md` is an index with a short line and link for each doc.
- Create the empty `docs/prds/` directory (add a `.gitkeep`).

### Step 5 — Wire it into CLAUDE.md

- If `CLAUDE.md` exists at repo root, add (or update) a section:

  ```markdown
  ## Product Documentation

  This project's product specs live in `docs/`. Treat them as the source of truth.

  - [Product Overview](docs/product-overview.md) — vision, users, value, metrics
  - [Product Specification](docs/product-specification.md) — all features (F-IDs) & detailed specs
  - [Brand Guidelines](docs/brand-guidelines.md) — name, voice, visual identity, domains
  - [Product Context](docs/product-context.md) — compact shared memory (auto-loaded each session)
  - PRDs: `docs/prds/` — detailed PRDs per feature, mirrored to GitHub issues

  Project status lives in **GitHub issues** (feat/fix/chore). The
  `inject-product-memory` hook loads `product-context.md` + open issues into
  every session automatically.
  ```

- If `CLAUDE.md` does not exist, create it with that section.

### Step 6 — Hand off

Summarize what was created and tell the user the next step:

> Run the **feature-to-prd** skill to turn spec features into detailed PRDs
> and GitHub issues. New sessions will auto-load `docs/product-context.md`.

## Notes

- Never invent facts about the user's product — ask. Only brand names,
  domain ideas, and market context may be proposed and clearly labeled as
  suggestions.
- Keep `product-context.md` small and accurate; it is injected into every
  session, so bloat is costly.
- If `whois` is missing, the domain script still works via RDAP; mention any
  `UNKNOWN` results so the user can verify manually at a registrar.
