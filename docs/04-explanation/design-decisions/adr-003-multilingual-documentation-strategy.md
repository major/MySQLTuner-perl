# ADR-003: Multilingual Documentation Strategy

| Attribute | Value |
| :--- | :--- |
| **Status** | Accepted |
| **Date** | `2026-12-07` |
| **Deciders** | Project Maintainers |
| **Supersedes** | Ad-hoc translated standalone guides under `documentation/` |

## Context

MySQLTuner serves an international DBA community across five root landing
pages (`README.md`, `README.fr.md`, `README.it.md`, `README.ru.md`, and
`README.vi.md`).

Each translation maintains strict structural parity at `809` lines, verified
by `build/sync_translations.pl --check` and `tests/readme_translations_sync.t`.

Maintaining full translations of every deep technical reference, tutorial, and
operational runbook across five locales creates severe drift risks. Whenever
CLI flags, indicator counts, or database version matrices change, unmaintained
translations mislead operators.

```mermaid
flowchart LR
    Src["Authoritative Sources<br/>(mysqltuner.pl, ci_matrix.json, CURRENT_VERSION.txt)"]
    Src -->|"sync_translations.pl --check"| Readmes["5 Root Landing Pages<br/>(README.md, .fr, .it, .ru, .vi — 809 lines)"]
    Src -->|"mkdocs_hooks.py + docs-ci.yml"| Portal["English Docs Portal<br/>(docs/ + mkdocs.yml exclude_docs)"]
    Readmes -->|"Links to"| Portal
```

![Multilingual documentation architecture](../../assets/diagrams/adr-003-multilingual-strategy.png)

## Options Considered and Trade-Offs

| Option | Translation Drift Risk | CI Maintenance Cost | Community Accessibility | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| Option A: Multilingual `README*.md` landing pages + English-only `docs/` portal | Low (`809`-line contract enforced by CI) | Low (single portal tree; `exclude_docs` blocks partial locales) | High (localized onboarding in 5 languages + authoritative English docs) | **Selected** |
| Option B: Full `mkdocs-static-i18n` across `docs/<lang>/` for all 5 locales | High (every PR modifies 5 copies of every doc page) | High (`5x` review, Vale, and release overhead) | Medium (stale non-English pages cause operational errors) | Rejected |
| Option C: English-only repository (remove `README.*.md`) | None | Minimal | Low (removes localized onboarding for non-English users) | Rejected |

## Decision

Adopt **Option A**:

1. **Five Synchronized Root Landing Pages**: Maintain `README.md`,
   `README.fr.md`, `README.it.md`, `README.ru.md`, and `README.vi.md` as lean
   `809`-line onboarding pages covering installation, privileges, usage
   examples, skills, and FAQ.
2. **Automated Translation Parity Gate**: Enforce structural parity, version
   badges, skill slugs, privilege SQL blocks, and example counts via
   `perl build/sync_translations.pl --check` and
   `tests/readme_translations_sync.t`.
3. **English-Only Authoritative Documentation Portal**: Publish all tutorials,
   operational runbooks, reference matrices, and ADRs in English under `docs/`.
4. **Explicit Locale Isolation in `mkdocs.yml`**: Keep `theme.language: en`
   and exclude legacy or partial translated paths (`fr/`, `*.fr.md`, `*_fr.md`,
   `01-tutoriels/`, `02-guides-pratiques/`, `03-reference-fr/`,
   `04-explications/`) via `exclude_docs`.
5. **Re-Evaluation Trigger for `mkdocs-static-i18n`**: Revisit `docs/<lang>/`
   only when dedicated native maintainers commit to keeping at least two full
   locales synchronized on every release PR.

## Consequences

### Positive

- **Zero Technical Drift**: Operators always read live indicator counts,
  supported DB cycles, and CLI options from one authoritative English portal.
- **Accessible Multilingual Onboarding**: New users install and run MySQLTuner
  in English, French, Italian, Russian, or Vietnamese with guaranteed parity.
- **Lean CI Verification**: Documentation CI runs fast style, link, and
  `mkdocs build --strict` checks on one cohesive source tree.

### Negative and Operational Mitigations

- **English Requirement for Deep Operations**: Non-English users read advanced
  reference tables and runbooks in English. Clear, short sentences reduce
  reading friction.
- **Strict Landing Page Coupling**: Any structural change to `README.md` must
  update all four translations together so `sync_translations.pl --check` stays
  green.

## Related Documentation

- Versioned publishing architecture:
  [ADR-002: Versioned Documentation Architecture](adr-002-versioned-documentation-architecture.md)
- Translation audit environment variables:
  [CLI Options and Environment](../../03-reference/cli-and-scripts/cli-options.md)
- Documentation portal overview:
  [MySQLTuner Documentation](../../index.md)
