#lang info
(define collection "inline-help")
(define deps '("base" "scribble-lib" "racket-index"))
(define build-deps '("rackunit-lib" "racket-doc"))
(define scribblings '(("scribblings/inline-help.scrbl" ())))
(define pkg-desc "Terminal documentation for Racket — (doc map) in the REPL")
(define version "0.1")
(define pkg-authors '(sbj))
(define license 'MIT)
