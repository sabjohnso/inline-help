#lang racket/base

(require rackunit
         racket/string
         "../private/data.rkt"
         "../private/lookup.rkt"
         "../private/html-extract.rkt")

;; Use lookup to get the actual HTML path for map portably
(define map-entry (lookup-doc-entry 'map 'racket/base))
(define html-path (and map-entry (doc-entry-html-path map-entry)))
(define map-anchor (and map-entry (doc-entry-anchor map-entry)))

(when (and html-path map-anchor)
  (test-case "extract-doc-prose returns non-empty string for map"
    (define result (extract-doc-prose html-path map-anchor))
    (check-not-false result)
    (check-true (> (string-length result) 0)))

  (test-case "extract-doc-prose for map mentions applying proc"
    (define result (extract-doc-prose html-path map-anchor))
    (check-true (string-contains? result "proc")))

  (test-case "extract-doc-prose returns #f for nonexistent anchor"
    (define result (extract-doc-prose html-path "nonexistent-anchor-xyz"))
    (check-false result))

  (test-case "extract-doc-prose result contains no HTML tags"
    (define result (extract-doc-prose html-path map-anchor))
    (when result
      (check-false (regexp-match? #rx"<[a-zA-Z]" result)))))
