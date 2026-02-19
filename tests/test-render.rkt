#lang racket/base

(require rackunit
         racket/port
         racket/string
         "../private/data.rkt"
         "../private/render.rkt")

;; A sample doc-entry for testing
(define sample-entry
  (doc-entry 'map
             "procedure"
             '("(map proc lst ...+) -> list?"
               "  proc : procedure?"
               "  lst : list?")
             'racket/base
             "Applies proc to the elements of the lsts"
             #f
             #f))

(define sample-entry-no-prose
  (doc-entry 'map
             "procedure"
             '("(map proc lst ...+) -> list?")
             'racket/base
             #f
             #f
             #f))

;; Helper: capture render output as a string
(define (render-to-string entry #:color? [color? #f] #:width [width 80])
  (define out (open-output-string))
  (parameterize ([current-use-color? color?]
                 [current-terminal-width width])
    (render-doc-entry entry out))
  (get-output-string out))

;; -------------------------------------------------------------------
;; Tests
;; -------------------------------------------------------------------

(test-case "output contains the identifier name"
  (define out (render-to-string sample-entry))
  (check-true (string-contains? out "map")))

(test-case "output contains each signature line"
  (define out (render-to-string sample-entry))
  (check-true (string-contains? out "(map proc lst ...+) -> list?"))
  (check-true (string-contains? out "proc : procedure?"))
  (check-true (string-contains? out "lst : list?")))

(test-case "output contains the module source"
  (define out (render-to-string sample-entry))
  (check-true (string-contains? out "racket/base")))

(test-case "with color off, output contains no ESC characters"
  (define out (render-to-string sample-entry #:color? #f))
  (check-false (string-contains? out "\033")))

(test-case "with color on, output contains ESC characters"
  (define out (render-to-string sample-entry #:color? #t))
  (check-true (string-contains? out "\033")))

(test-case "prose appears in output when present"
  (define out (render-to-string sample-entry))
  (check-true (string-contains? out "Applies proc")))

(test-case "no prose section when prose is #f"
  (define out (render-to-string sample-entry-no-prose))
  (check-false (string-contains? out "Applies proc")))

(test-case "output contains kind label"
  (define out (render-to-string sample-entry))
  (check-true (string-contains? out "procedure")))

;; Non-breaking spaces (U+00A0) from blueboxes should be normalized
(define nbsp-entry
  (doc-entry 'map
             "procedure"
             (list "(map\u00a0proc\u00a0lst\u00a0...+)\u00a0->\u00a0list?"
                   "\u00a0\u00a0proc\u00a0:\u00a0procedure?")
             'racket/base
             #f
             #f
             #f))

(test-case "non-breaking spaces in signatures are replaced with regular spaces"
  (define out (render-to-string nbsp-entry))
  (check-false (string-contains? out "\u00a0"))
  (check-true (string-contains? out "(map proc lst ...+) -> list?"))
  (check-true (string-contains? out "proc : procedure?")))
