#lang racket/base

(provide (struct-out doc-entry))

;; The stable data interface shared between lookup and render.
;; All modules communicate through this struct, not raw strings
;; or API-specific types.

(struct doc-entry
  (name          ; symbol — the identifier name
   kind          ; string — "procedure", "syntax", "value", "struct", etc.
   signature     ; (listof string) — lines from blueboxes
   from-lib      ; (or/c #f module-path?) — providing library
   prose         ; (or/c #f string) — extracted prose description
   html-path     ; (or/c #f path?) — path to HTML file
   anchor)       ; (or/c #f string?) — anchor within HTML
  #:transparent)
