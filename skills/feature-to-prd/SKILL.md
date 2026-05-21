---
name: feature-to-prd
description: Turn product specification features into detailed PRDs and GitHub issues. Reads docs/product-specification.md, checks which features already have GitHub issues, writes a detailed PRD per feature into docs/prds/, and creates GitHub issues (after user review) labeled feat/fix/chore so issues become the project's status database. Use when the user says "create PRDs", "create GitHub issues from the spec", "feature to PRD", "turn features into issues", "PRD for F-00x", or wants to sync the spec with GitHub.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, AskUserQuestion
---

# Feature → PRD → GitHub Issue

Convert features from the product specification into detailed PRDs and tracked
GitHub issues. **GitHub issues are the project's task database** — feat, fix,
and chore work all live there, and the `inject-product-memory` hook loads them
into every session so Claude always knows project status.

## Prerequisites

- The project must have product docs. If `docs/product-specification.md` does
  not exist, tell the user to run the **product-discovery** skill first.
- `gh` CLI must be installed and authenticated (`gh auth status`). If not,
  guide the user to run `gh auth login`.
- The repo must have a GitHub remote (`gh repo view` succeeds).

## Workflow

### Step 1 — Read the spec and current state

1. Read `docs/product-specification.md` and parse the **Feature Index** plus
   each `F-NNN` feature block.
2. Read `docs/product-context.md` for shared context.
3. List existing PRD files in `docs/prds/`.
4. Pull existing GitHub issues so nothing is duplicated:

   ```bash
   gh issue list --state all --limit 200 --json number,title,labels,state
   ```

   Match issues to features by the `F-NNN` ID in the issue title or body.

### Step 2 — Set up labels (once per repo)

Ensure the label vocabulary exists. Create any that are missing:

```bash
gh label create feat  --color 0E8A16 --description "New feature"        2>/dev/null
gh label create fix   --color D73A4A --description "Bug fix"            2>/dev/null
gh label create chore --color FBCA04 --description "Maintenance / infra" 2>/dev/null
gh label create P0    --color B60205 --description "Priority 0"          2>/dev/null
gh label create P1    --color D93F0B --description "Priority 1"          2>/dev/null
gh label create P2    --color FEF2C0 --description "Priority 2"          2>/dev/null
gh label create prd   --color 5319E7 --description "Has a PRD"           2>/dev/null
```

(The `2>/dev/null` makes re-runs safe — existing labels just error silently.)

### Step 3 — Pick what to process

Tell the user which features have an issue already and which do not. Use
`AskUserQuestion` to let them choose:
- all features without an issue, or
- a specific subset (e.g. only `P0`), or
- a single feature ID.

Skip features that already have an open issue unless the user wants to update
it.

### Step 4 — Write a PRD per feature

For each selected feature, read `references/prd-template.md` and write a
detailed PRD to `docs/prds/PRD-F-NNN-<slug>.md`. The PRD expands the spec with:
problem & context, goals/non-goals, user stories, functional requirements,
UX/flow notes, technical considerations, dependencies, risks, rollout, and
measurable success criteria. Pull detail from the spec; ask the user to fill
genuine gaps rather than inventing requirements.

### Step 5 — Review, then create issues

For each feature, prepare the issue:
- **Title:** `F-NNN: <Feature name>`
- **Body:** a concise summary + acceptance criteria + a link line
  `PRD: docs/prds/PRD-F-NNN-<slug>.md` + dependencies (reference other issues
  with `#<num>` once known).
- **Labels:** `feat` (or `fix`/`chore` if the user classifies it differently),
  the priority label (`P0`/`P1`/`P2`), and `prd`.

**Show the user the full title, body, and labels for every issue and wait for
confirmation before creating anything** (per the review-then-create rule).

After approval, create each issue:

```bash
gh issue create --title "F-001: <name>" \
  --body-file /tmp/issue-F-001.md \
  --label feat --label P0 --label prd
```

Capture the returned issue URL/number. If features depend on each other, after
all issues exist, edit bodies to cross-reference the real `#numbers`
(`gh issue edit <n> --body-file ...`).

### Step 6 — Sync state back

1. Update the **Status** column in the `docs/product-specification.md` Feature
   Index (e.g. `Planned` → `Issue #12`).
2. Add the issue number next to the feature in `docs/product-context.md` so the
   memory file reflects what is tracked.
3. Summarize: PRDs written, issues created (with links), and what was skipped.

## Handling fix / chore work

Not all issues come from the spec. When the user reports a bug or maintenance
task, create an issue directly with the `fix` or `chore` label (a PRD is
optional for small items). Keep using GitHub issues as the single status
database — never track project work in a separate file.

## Notes

- Never create duplicate issues — always reconcile against `gh issue list`
  first using the `F-NNN` ID.
- Never create issues without explicit user approval of the content.
- Keep PRDs and issues consistent: the issue is the summary, the PRD is the
  detail, and the spec is the index.
