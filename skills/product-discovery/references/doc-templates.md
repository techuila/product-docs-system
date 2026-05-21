# Documentation Templates

Use these as the skeleton for each generated file. Fill every section from the
interview; never leave a `TODO` — if information is missing, ask the user.

---

## docs/product-overview.md

```markdown
# <Product Name> — Product Overview

> One-sentence description of the product.

_Last updated: <YYYY-MM-DD>_

## Vision
Where this product is going and what success looks like in 1–3 years.

## Problem
The specific pain being solved, and why existing options fall short.

## Target Users
- **Primary:** segment, context, key needs
- **Secondary:** segment, context, key needs

## Value Proposition
Why a user picks this over alternatives. The core promise.

## Market & Competitors
Brief landscape; named competitors and how this product differs.

## Product Stage & Platform
Current stage (idea / prototype / MVP / scaling) and target platforms.

## Success Metrics
The 3–6 measurable outcomes that define success (North Star + supporting).

## Constraints & Assumptions
Tech, compliance, budget, timeline, and assumptions being made.
```

---

## docs/product-specification.md

```markdown
# <Product Name> — Product Specification

_Last updated: <YYYY-MM-DD>_

## Scope
What v1 includes and explicitly excludes (non-goals).

## Feature Index

| ID | Feature | Priority | Status |
|------|---------|----------|--------|
| F-001 | <name> | P0 | Planned |
| F-002 | <name> | P1 | Planned |

## Features

### F-001 — <Feature Name>
- **Priority:** P0 | P1 | P2
- **Description:** What it is and what it does.
- **User story:** As a <user>, I want <goal>, so that <benefit>.
- **Detailed behavior:** Step-by-step of how it works.
- **Inputs / Outputs:** Data in, data/result out.
- **States & edge cases:** Empty, loading, error, permission, limits, etc.
- **Acceptance criteria:**
  - [ ] Criterion 1
  - [ ] Criterion 2
- **Dependencies:** Other features (F-IDs), services, or data it needs.

### F-002 — <Feature Name>
(repeat the block for every feature)
```

Feature IDs (`F-001`, `F-002`, …) must be stable and unique — `feature-to-prd`
references them in PRDs and GitHub issues.

---

## docs/brand-guidelines.md

```markdown
# <Product Name> — Brand Guidelines

_Last updated: <YYYY-MM-DD>_

## Brand Name
Chosen name and the rationale (meaning, fit with personality).

## Domain Names
_Checked on <YYYY-MM-DD> via RDAP / whois._

| Domain | Status | Notes |
|--------|--------|-------|
| example.com | AVAILABLE | Recommended primary |
| example.io  | REGISTERED | — |

**Recommended primary:** <domain>  ·  **Fallback:** <domain>

## Brand Personality
3–5 adjectives and a sentence of positioning.

## Voice & Tone
How the brand speaks; do/don't examples.

## Visual Identity
- **Color direction:** palette intent (primary, accent, neutrals).
- **Typography direction:** heading + body intent.
- **Logo & imagery direction:** style cues, what to avoid.

## Usage Notes
Naming consistency, capitalization, and short tagline options.
```

---

## docs/product-context.md  (the shared MEMORY file)

Keep this **compact** (under ~200 lines). It is injected into every session by
the `inject-product-memory` hook, so every skill reads it.

```markdown
# <Product Name> — Product Context (shared memory)

_Last updated: <YYYY-MM-DD>_

- **One-liner:** ...
- **Problem:** ...
- **Target users:** ...
- **Value proposition:** ...
- **Stage / platform:** ...
- **Brand name:** ...   **Primary domain:** ...

## Features (see docs/product-specification.md for full specs)

| ID | Feature | Priority | One-line summary |
|------|---------|----------|------------------|
| F-001 | <name> | P0 | ... |
| F-002 | <name> | P1 | ... |

## Pointers
- Full docs: docs/product-overview.md, docs/product-specification.md, docs/brand-guidelines.md
- PRDs: docs/prds/
- Project status / tasks: GitHub issues (feat/fix/chore labels)
```

---

## docs/README.md

```markdown
# Product Documentation

Source of truth for <Product Name>.

- **[Product Overview](product-overview.md)** — vision, users, value, metrics
- **[Product Specification](product-specification.md)** — all features & detailed specs
- **[Brand Guidelines](brand-guidelines.md)** — name, voice, visual identity, domains
- **[Product Context](product-context.md)** — compact shared memory (auto-loaded each session)
- **[PRDs](prds/)** — detailed PRDs per feature, mirrored to GitHub issues

Project status and work tracking live in **GitHub issues**.
```
