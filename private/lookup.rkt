#lang racket/base

(require setup/xref
         scribble/xref
         scribble/blueboxes
         "data.rkt")

(provide resolve-binding
         lookup-doc-entry)

;; -------------------------------------------------------------------
;; Lazy-initialized caches
;; -------------------------------------------------------------------

(define xref-cache #f)
(define bb-cache #f)

(define (get-xref)
  (unless xref-cache
    (set! xref-cache (load-collections-xref)))
  xref-cache)

(define (get-bb-cache)
  (unless bb-cache
    (set! bb-cache (make-blueboxes-cache #t)))
  bb-cache)

;; -------------------------------------------------------------------
;; resolve-binding: symbol, module-path → binding or #f
;; -------------------------------------------------------------------

(define (resolve-binding sym mod)
  (with-handlers ([exn:fail? (λ (_) #f)])
    (define ns (make-base-namespace))
    (parameterize ([current-namespace ns])
      (namespace-require `(for-label ,mod))
      (define id (namespace-symbol->identifier sym))
      (identifier-label-binding id))))

;; -------------------------------------------------------------------
;; lookup-doc-entry: symbol, module-path → doc-entry? or #f
;;
;; Pipeline: resolve-binding → xref tag → blueboxes → doc-entry
;; Each step can fail, yielding #f.
;; -------------------------------------------------------------------

(define (lookup-doc-entry sym mod)
  (define binding (resolve-binding sym mod))
  (and binding
       (let ()
         (define xref (get-xref))
         (define tag (xref-binding->definition-tag xref binding 0))
         (and tag
              (let ()
                (define-values (html-path anchor)
                  (with-handlers ([exn:fail? (λ (_) (values #f #f))])
                    (xref-tag->path+anchor xref tag)))
                (define bb-strs
                  (fetch-blueboxes-strs tag #:blueboxes-cache (get-bb-cache)))
                (and bb-strs
                     (doc-entry sym
                                (car bb-strs)
                                (cdr bb-strs)
                                mod
                                #f
                                html-path
                                anchor)))))))
