(import (chezscheme)
        (unifio))

(define *args* #f)
(define *callbacks* #f)
(define *grid* #f)
(define *background-color* (make-color 128 128 255))

(define init
  (lambda ()
    (let ([grid
           (make-grid
             "UnifIO Example"
             600
             800
             (cadr *args*)
             (inexact (string->number (caddr *args*))))])
      (if grid
        (begin
          (set! *grid* grid)
          app-proceed)
        app-exit-failure))))

(define iterate
  (lambda ()
    (grid-clear *grid* *background-color*)

    (when (and (>= (grid-height *grid*) 3) (>= (grid-width *grid*) 4))
      (grid-draw-char *grid* #\u (make-color 255 255 255) (make-color 0 0 0) 2 2))

    (grid-present *grid*)
    app-proceed))

(define event
  (lambda (e)
    (cond
      [(= e event-resized) (grid-resize *grid*) app-proceed]
      [(= e event-rescaled) (grid-rescale *grid*) app-proceed]
      [(= e event-quit) app-exit-success]
      [else app-proceed])))

(define quit
  (lambda (_result)
    (if *grid*
      (grid-deinit *grid*))))

(define main
  (lambda (args)
    (set! *args* args)
    (set! *callbacks* (make-callbacks init iterate event quit))
    (app-run *callbacks*)))

(main (command-line))
