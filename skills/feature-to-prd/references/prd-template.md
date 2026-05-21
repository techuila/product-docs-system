# PRD Template

Write each PRD to `docs/prds/PRD-F-NNN-<slug>.md` using this structure. Fill
every section from the product spec and the user; ask when information is
genuinely missing rather than inventing requirements.

```markdown
# PRD — F-NNN: <Feature Name>

- **Feature ID:** F-NNN
- **Priority:** P0 | P1 | P2
- **Type:** feat | fix | chore
- **Status:** Draft | In Review | Approved | In Progress | Done
- **GitHub Issue:** #<number> (filled after the issue is created)
- **Author / Date:** <name> · <YYYY-MM-DD>
- **Spec reference:** docs/product-specification.md#f-nnn

## 1. Summary
Two or three sentences: what this feature is and why it matters now.

## 2. Problem & Context
The user/business problem. Evidence or reasoning. What happens if we do nothing.

## 3. Goals & Non-Goals
- **Goals:** the outcomes this feature must achieve.
- **Non-goals:** explicitly out of scope, to prevent scope creep.

## 4. User Stories
- As a <user>, I want <goal>, so that <benefit>.
- (one per meaningful path)

## 5. Functional Requirements
Numbered, testable requirements.
1. The system shall ...
2. The system shall ...

## 6. UX & Flow
Key screens/states and the step-by-step flow. Empty, loading, error, and
success states. Link mockups if any.

## 7. Technical Considerations
Data model, APIs, integrations, performance, security/privacy, and
constraints. Note open technical questions.

## 8. Dependencies
- Features: F-NNN, F-NNN (and their issues #n)
- Services / data / third parties.

## 9. Risks & Mitigations
| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|

## 10. Rollout Plan
Phasing, feature flags, migration, and how it ships.

## 11. Success Metrics & Acceptance Criteria
- **Metrics:** how success is measured post-launch.
- **Acceptance criteria:**
  - [ ] Criterion 1
  - [ ] Criterion 2

## 12. Open Questions
Anything still undecided, with an owner.
```

## GitHub issue body (derived from the PRD)

Keep the issue body short — it points at the PRD for detail:

```markdown
## F-NNN: <Feature Name>

<2–3 sentence summary>

**Priority:** P0 · **Type:** feat
**PRD:** docs/prds/PRD-F-NNN-<slug>.md

### Acceptance criteria
- [ ] Criterion 1
- [ ] Criterion 2

### Dependencies
- Depends on #<issue> (F-NNN)
```
