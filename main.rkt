#lang racket/base

(require racket/format
         (for-syntax racket/base)
         "private/data.rkt"
         "private/lookup.rkt"
         "private/render.rkt"
         "private/html-extract.rkt")

(provide doc
         do-doc)

;; -------------------------------------------------------------------
;; doc macro — captures binding context via quote-syntax
;;
;; (doc map)                    — look up using racket/base default
;; (doc map #:from racket/base) — look up from specific library
;; (doc "map")                  — string search across the doc index
;; -------------------------------------------------------------------

(define-syntax (doc stx)
  (syntax-case stx ()
    [(_ id #:from lib)
     #'(do-doc 'id 'lib)]
    [(_ str)
     (string? (syntax-e #'str))
     #'(do-search str)]
    [(_ id)
     #'(do-doc 'id #f)]))

;; -------------------------------------------------------------------
;; do-doc: symbol, (or/c #f module-path) → void
;;
;; The runtime orchestrator: lookup → enrich with prose → render.
;; -------------------------------------------------------------------

(define (do-doc sym mod)
  (define effective-mod (or mod 'racket/base))
  (define entry (lookup-doc-entry sym effective-mod))
  (cond
    [(not entry)
     (printf "~a: not found in ~a\n" sym effective-mod)]
    [else
     (define enriched (enrich-with-prose entry))
     (render-doc-entry enriched)]))

;; Enrich a doc-entry with prose extracted from its HTML docs
(define (enrich-with-prose entry)
  (cond
    [(and (doc-entry-html-path entry)
          (doc-entry-anchor entry))
     (define prose
       (with-handlers ([exn:fail? (λ (_) #f)])
         (extract-doc-prose (doc-entry-html-path entry)
                            (doc-entry-anchor entry))))
     (if prose
         (struct-copy doc-entry entry [prose prose])
         entry)]
    [else entry]))

;; -------------------------------------------------------------------
;; do-search: string → void
;;
;; Search the documentation index for entries matching a string.
;; -------------------------------------------------------------------

(define (do-search str)
  (printf "Search for \"~a\" is not yet implemented.\n" str))
