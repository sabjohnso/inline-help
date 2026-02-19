#lang racket/base

(require racket/string
         racket/port)

(provide extract-doc-prose)

;; -------------------------------------------------------------------
;; extract-doc-prose: path, anchor-string → string or #f
;;
;; Reads a Scribble-generated HTML file, finds the anchor, and
;; extracts the prose description that follows the definition's
;; blue box. Returns plain text with HTML tags stripped.
;; -------------------------------------------------------------------

(define (extract-doc-prose html-path anchor)
  (with-handlers ([exn:fail? (λ (_) #f)])
    (define html (file->string html-path))
    (define escaped-anchor (regexp-quote anchor))
    ;; Find the anchor tag: <a name="ANCHOR">
    (define anchor-pos
      (regexp-match-positions
       (regexp (string-append "<a name=\"" escaped-anchor "\">"))
       html))
    (and anchor-pos
         (extract-prose-after html (cdar anchor-pos)))))

;; Extract prose text from HTML starting after the anchor position.
;; Prose is in the content between the closing of the blue-box table
;; and the start of the next definition (next "boxed RBoxed" table)
;; or next section heading.
(define (extract-prose-after html start-pos)
  ;; Find the end of the enclosing blue-box table
  (define after-box
    (regexp-match-positions #rx"</table></blockquote>" html start-pos))
  (and after-box
       (let ()
         (define prose-start (cdar after-box))
         ;; Find the next definition block or section boundary
         (define next-def
           (regexp-match-positions
            #rx"<blockquote class=\"SVInsetFlow\"><table[^>]*class=\"boxed RBoxed\"|<section |<h[1-6] "
            html
            prose-start))
         (define prose-end
           (if next-def (caar next-def) (min (+ prose-start 5000) (string-length html))))
         (define raw-html (substring html prose-start prose-end))
         (define text (strip-html-to-text raw-html))
         (define trimmed (trim-at-examples text))
         (if (string=? (string-trim trimmed) "")
             #f
             (string-trim trimmed)))))

;; Strip HTML tags and decode common entities, normalize whitespace
(define (strip-html-to-text html-str)
  ;; Remove script and style blocks
  (define no-scripts (regexp-replace* #rx"<(script|style)[^>]*>.*?</(script|style)>" html-str ""))
  ;; Remove HTML tags
  (define no-tags (regexp-replace* #rx"<[^>]*>" no-scripts ""))
  ;; Decode common HTML entities
  (define decoded
    (let* ([s no-tags]
           [s (string-replace s "&amp;" "&")]
           [s (string-replace s "&lt;" "<")]
           [s (string-replace s "&gt;" ">")]
           [s (string-replace s "&quot;" "\"")]
           [s (string-replace s "&nbsp;" " ")]
           [s (string-replace s "&rarr;" "→")]
           [s (string-replace s "&rsquo;" "'")]
           [s (string-replace s "&lsquo;" "'")]
           [s (string-replace s "&rdquo;" "\"")]
           [s (string-replace s "&ldquo;" "\"")]
           [s (string-replace s "&mdash;" "—")]
           [s (string-replace s "&ndash;" "–")]
           [s (string-replace s "&#8594;" "→")]
           [s (regexp-replace* #rx"&#[0-9]+;" s "")])
      s))
  ;; Normalize whitespace: collapse runs of whitespace into single spaces
  (define normalized (regexp-replace* #rx"[ \t]+" decoded " "))
  ;; Collapse multiple newlines
  (define collapsed (regexp-replace* #rx"\n[ \n]+" normalized "\n"))
  collapsed)

;; Trim text at "Example:" or "Examples:" to keep prose clean
(define (trim-at-examples text)
  (define m (regexp-match-positions #rx"Examples?:" text))
  (if m
      (string-trim (substring text 0 (caar m)))
      text))

(define (file->string path)
  (call-with-input-file path
    (λ (in) (port->string in))))
