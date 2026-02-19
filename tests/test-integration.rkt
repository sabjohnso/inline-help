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
