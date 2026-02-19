#lang racket/base

(require rackunit
         racket/port
         racket/string
         "../main.rkt")

;; -------------------------------------------------------------------
;; do-doc
;; -------------------------------------------------------------------

(test-case "do-doc for map produces expected output"
  (define out
    (with-output-to-string
      (λ () (do-doc 'map 'racket/base))))
  (check-true (string-contains? out "map"))
  (check-true (string-contains? out "procedure"))
  (check-true (string-contains? out "list?")))

(test-case "do-doc for nonexistent symbol produces not-found message"
  (define out
    (with-output-to-string
      (λ () (do-doc 'nonexistent-symbol-xyz-zzz 'racket/base))))
  (check-true (string-contains? out "not found")))

(test-case "do-doc for define produces output"
  (define out
    (with-output-to-string
      (λ () (do-doc 'define 'racket/base))))
  (check-true (string-contains? out "define")))

(test-case "do-doc includes prose from HTML docs"
  (define out
    (with-output-to-string
      (λ () (do-doc 'map 'racket/base))))
  ;; The prose should mention "proc" or "elements"
  (check-true (or (string-contains? out "proc")
                  (string-contains? out "elements"))))

;; -------------------------------------------------------------------
;; do-doc without explicit module — should search beyond racket/base
;; -------------------------------------------------------------------

(test-case "do-doc finds second without explicit module"
  (define out
    (with-output-to-string
      (λ () (do-doc 'second #f))))
  (check-true (string-contains? out "second"))
  (check-false (string-contains? out "not found")))

(test-case "do-doc finds match without explicit module"
  (define out
    (with-output-to-string
      (λ () (do-doc 'match #f))))
  (check-true (string-contains? out "match"))
  (check-false (string-contains? out "not found")))

(test-case "do-doc finds string-join without explicit module"
  (define out
    (with-output-to-string
      (λ () (do-doc 'string-join #f))))
  (check-true (string-contains? out "string-join"))
  (check-false (string-contains? out "not found")))
