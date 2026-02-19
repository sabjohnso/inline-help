#lang racket/base

(require rackunit
         "../private/data.rkt"
         "../private/lookup.rkt")

;; -------------------------------------------------------------------
;; resolve-binding
;; -------------------------------------------------------------------

(test-case "resolve-binding finds map in racket/base"
  (define result (resolve-binding 'map 'racket/base))
  (check-not-false result))

(test-case "resolve-binding returns #f for nonexistent symbol"
  (define result (resolve-binding 'nonexistent-symbol-xyz-zzz 'racket/base))
  (check-false result))

;; -------------------------------------------------------------------
;; lookup-doc-entry
;; -------------------------------------------------------------------

(test-case "lookup-doc-entry returns a doc-entry for map"
  (define entry (lookup-doc-entry 'map 'racket/base))
  (check-pred doc-entry? entry)
  (check-equal? (doc-entry-name entry) 'map)
  (check-equal? (doc-entry-kind entry) "procedure")
  (check-true (pair? (doc-entry-signature entry)))
  (check-true (andmap string? (doc-entry-signature entry))))

(test-case "lookup-doc-entry returns #f for nonexistent symbol"
  (define entry (lookup-doc-entry 'nonexistent-symbol-xyz-zzz 'racket/base))
  (check-false entry))

(test-case "lookup-doc-entry populates html-path and anchor for map"
  (define entry (lookup-doc-entry 'map 'racket/base))
  (check-not-false (doc-entry-html-path entry))
  (check-not-false (doc-entry-anchor entry)))

(test-case "lookup-doc-entry is idempotent"
  (define entry1 (lookup-doc-entry 'map 'racket/base))
  (define entry2 (lookup-doc-entry 'map 'racket/base))
  (check-equal? entry1 entry2))

(test-case "lookup-doc-entry works for syntax forms"
  (define entry (lookup-doc-entry 'define 'racket/base))
  (check-pred doc-entry? entry)
  (check-equal? (doc-entry-name entry) 'define))
