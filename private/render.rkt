#lang racket/base

(require racket/format
         racket/string
         "data.rkt")

(provide render-doc-entry
         current-use-color?
         current-terminal-width)

;; -------------------------------------------------------------------
;; Parameters
;; -------------------------------------------------------------------

(define current-use-color?
  (make-parameter (and (getenv "TERM")
                       (not (equal? (getenv "TERM") "dumb"))
                       #t)))

(define current-terminal-width
  (make-parameter
   (or (let ([cols (getenv "COLUMNS")])
         (and cols (string->number cols)))
       80)))

;; -------------------------------------------------------------------
;; ANSI helpers
;; -------------------------------------------------------------------

(define ESC "\033")

(define (ansi-bold s)
  (if (current-use-color?)
      (string-append ESC "[1m" s ESC "[0m")
      s))

(define (ansi-blue s)
  (if (current-use-color?)
      (string-append ESC "[34m" s ESC "[0m")
      s))

(define (ansi-dim s)
  (if (current-use-color?)
      (string-append ESC "[2m" s ESC "[0m")
      s))

;; -------------------------------------------------------------------
;; Whitespace normalization
;; -------------------------------------------------------------------

;; Blueboxes strings use U+00A0 (non-breaking space) which many
;; terminals render with a visible background color.
(define (normalize-whitespace s)
  (string-replace s "\u00a0" " "))

;; -------------------------------------------------------------------
;; Word-wrapping
;; -------------------------------------------------------------------

(define (word-wrap text width)
  (define words (string-split text))
  (cond
    [(null? words) ""]
    [else
     (define lines
       (let loop ([words (cdr words)]
                  [line (car words)]
                  [acc '()])
         (cond
           [(null? words) (reverse (cons line acc))]
           [else
            (define next (car words))
            (define trial (string-append line " " next))
            (if (> (string-length trial) width)
                (loop (cdr words) next (cons line acc))
                (loop (cdr words) trial acc))])))
     (string-join lines "\n")]))

;; -------------------------------------------------------------------
;; render-doc-entry: doc-entry, output-port → void
;; -------------------------------------------------------------------

(define (render-doc-entry entry [port (current-output-port)])
  (define width (current-terminal-width))
  (define name-str (symbol->string (doc-entry-name entry)))
  (define mod-str
    (if (doc-entry-from-lib entry)
        (format "[~a]" (doc-entry-from-lib entry))
        ""))

  ;; Header line: name left, module right
  (define header-name (ansi-bold name-str))
  (define header-mod (ansi-dim mod-str))
  (define pad-needed (max 1 (- width
                               (string-length name-str)
                               (string-length mod-str))))
  (fprintf port "~a~a~a\n" header-name (make-string pad-needed #\space) header-mod)

  ;; Kind
  (fprintf port "~a\n" (ansi-blue (doc-entry-kind entry)))

  ;; Blank separator
  (fprintf port "\n")

  ;; Signature lines (normalize U+00A0 non-breaking spaces from blueboxes)
  (for ([line (in-list (doc-entry-signature entry))])
    (fprintf port "  ~a\n" (normalize-whitespace line)))

  ;; Prose
  (when (doc-entry-prose entry)
    (fprintf port "\n")
    (fprintf port "~a\n" (word-wrap (doc-entry-prose entry) width))))
