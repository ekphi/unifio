(import (chezscheme)
        (unifio))

(define *args* #f)
(define *callbacks* #f)
(define *grid* #f)

(define init
  (lambda ()
    (let ([grid
           (make-grid
             "UnifIO Example"
             600
             800
             (make-color 128 128 255)
             (cadr *args*)
             (inexact (string->number (caddr *args*))))])
      (if grid
        (begin
          (set! *grid* grid)
          app-proceed)
        app-exit-failure))))

(define iterate
  (lambda ()
    (grid-clear *grid*)
    (grid-present *grid*)
    app-proceed))

(define event
  (lambda (e)
    (if (= e event-quit)
      app-exit-success
      app-proceed)))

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
