# Product Docs System

A pair of [Claude Code](https://claude.com/claude-code) skills + a hook that
turn a fuzzy product idea into a complete, living documentation system —
product overview, full specification, brand guidelines (with **domain
availability checks**), detailed PRDs, and **GitHub issues as the project's
status database**.

Everything one product needs to go from idea → spec → tracked work, and Claude
stays aware of all of it in every session.

## What's inside

| Component | Type | What it does |
|-----------|------|--------------|
| **`product-discovery`** | Skill | Interviews you about the product, generates `docs/product-overview.md`, `docs/product-specification.md` (all features with stable `F-NNN` IDs + detailed specs), `docs/brand-guidelines.md`, and `docs/product-context.md`. Checks domain availability and suggests brand names + domains. Links everything from `CLAUDE.md`. |
| **`feature-to-prd`** | Skill | Reads the spec, writes a detailed PRD per feature into `docs/prds/`, and creates labeled GitHub issues (`feat`/`fix`/`chore`) — after you review each one. Reconciles against existing issues so nothing is duplicated. |
| **`inject-product-memory`** | Hook (`SessionStart`) | Auto-loads `docs/product-context.md` (shared memory) **and** a live snapshot of open GitHub issues into every Claude session — so every skill inherits product context and project status. |

### How they work together

```
product-discovery  ──►  docs/  ──►  feature-to-prd  ──►  GitHub issues
        │                  ▲                                   │
        └──► product-context.md ◄── inject-product-memory hook ◄┘
                       (loaded into every session)
```

GitHub issues are the single source of truth for project status — `feat`,
`fix`, and `chore` work all live there, and the hook surfaces them to Claude
automatically.

## Install

Requires: Claude Code, `python3`, and `git`. The `feature-to-prd` skill also
needs the [`gh` CLI](https://cli.github.com/) authenticated (`gh auth login`).

```bash
git clone https://github.com/techuila/product-docs-system.git
cd product-docs-system
./install.sh
```

`install.sh` symlinks the skills into `~/.claude/skills/`, symlinks the hook
into `~/.claude/hooks/`, and registers the `SessionStart` hook in
`~/.claude/settings.json`. It is idempotent — re-run it any time, and pull
updates with `git pull`.

Restart Claude Code (or start a new session) afterward.

To remove everything: `./uninstall.sh` (generated `docs/` in your projects are
left untouched).

## Usage

In any project repository:

1. **Discover** — ask Claude to *"set up product docs"* / *"document this
   product"*. The `product-discovery` skill interviews you and generates the
   `docs/` set, including domain checks for your brand name.
2. **Plan** — ask Claude to *"create PRDs and GitHub issues from the spec"*.
   The `feature-to-prd` skill drafts a PRD per feature and shows you each
   issue for approval before creating it on GitHub.
3. **Work** — every new session auto-loads your product context + open issues
   via the hook, so Claude always knows what the product is and where it
   stands.

## Generated layout (per project)

```
docs/
  README.md                  # index of all product docs
  product-overview.md         # vision, users, value, metrics
  product-specification.md    # all features (F-001…) + detailed specs
  brand-guidelines.md         # name, voice, visual identity, domain results
  product-context.md          # compact shared memory (injected each session)
  prds/PRD-F-NNN-*.md          # detailed PRDs per feature
```

## Notes

- The domain checker uses public RDAP with a `whois` fallback — no API key.
- The hook is silent and harmless in projects with no `docs/product-context.md`.
- Skills install at user level, so they work across all your projects.

## License

MIT — see [LICENSE](LICENSE).
