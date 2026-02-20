# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**inline-help** is a Racket package that renders Scribble-generated documentation directly in the REPL terminal with ANSI formatting. It provides a `(doc ...)` macro as an alternative to `(help ...)` which opens a browser (unusable on remote/headless machines).

Current version: `0.1` (defined in `info.rkt`). We use semantic versioning.

## Build & Test Commands

```bash
# Install package and dependencies (run from repo root)
raco pkg install --no-docs --auto --name inline-help

# Compile and check dependency declarations
raco setup --check-pkg-deps --unused-pkg-deps inline-help

# Run all tests
raco test -x -p inline-help

# Run a single test file
raco test tests/test-lookup.rkt
```

CI tests against Racket stable and current, both BC and CS variants (see `.github/workflows/ci.yml`).

## Architecture

The codebase follows a **pipeline pattern** with strict separation of concerns:

```
doc macro (main.rkt)
  → lookup-doc-entry (private/lookup.rkt)   — resolves symbol via namespace/xref/blueboxes
  → enrich-with-prose (main.rkt)            — enriches entry with HTML prose
    → extract-doc-prose (private/html-extract.rkt) — parses Scribble HTML
  → render-doc-entry (private/render.rkt)   — formats for terminal with ANSI
```

All modules communicate through the `doc-entry` struct defined in `private/data.rkt` — this is the stable data interface.

### Module Responsibilities

| Module | Role |
|---|---|
| `main.rkt` | Public API: `doc` macro (compile-time binding capture), `do-doc` orchestrator |
| `private/data.rkt` | `doc-entry` struct — the single shared data type |
| `private/lookup.rkt` | Symbol resolution via Racket namespace, xref index, and blueboxes caches |
| `private/html-extract.rkt` | Regex-based extraction of prose from Scribble-generated HTML |
| `private/render.rkt` | Terminal formatting with ANSI colors and word-wrapping |

### Key Design Decisions

- **Parameters for configuration**: Color support and terminal width use `make-parameter`, not globals
- **Lazy caching**: xref and blueboxes caches initialize on first use
- **Graceful degradation**: Each pipeline stage handles failure independently; a missing HTML file doesn't crash — it just omits prose
- **Non-breaking space normalization**: Blueboxes signatures contain U+00A0 which must be normalized for terminal display

## Dependencies

Runtime: `base`, `scribble-lib`, `racket-index` (declared in `info.rkt`)
Test: `rackunit-lib`, `racket-doc`

## Environment Variables

- `TERM` — set to `dumb` or unset to disable ANSI colors
- `COLUMNS` — terminal width for word wrapping (default: 80)

## License

MIT
