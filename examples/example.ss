(import (chezscheme)
        (unifio))

(define *args* #f)
(define *grid* #f)
(define *background-color* (make-color 255 255 255))
(define *pi* (* 4 (atan 1.0)))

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

    (let* ([now (/ (app-milliseconds) 1000)]
           [r (+ 0.5 (* 0.5 (sin now)))]
           [g (+ 0.5 (* 0.5 (sin (+ now (* 2/3 *pi*)))))]
           [b (+ 0.5 (* 0.5 (sin (+ now (* 4/3 *pi*)))))]
           [re (exact (fltruncate (* r 255)))]
           [ge (exact (fltruncate (* g 255)))]
           [be (exact (fltruncate (* b 255)))]
           [char-at
            (lambda (c y x)
              (grid-draw-char *grid* c (make-color 255 255 255) (make-color re ge be) y x))]
           [unifio-at
            (lambda (y x)
              (let next ([x x] [chars (string->list "UnifIO")])
                (unless (null? chars)
                  (char-at (car chars) y x)
                  (next (+ x 1) (cdr chars)))))])

      (when (and (>= (grid-height *grid*) 1) (>= (grid-width *grid*) 6))
        (unifio-at 0 0)))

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
    (app-run (make-callbacks init iterate event quit))))

(main (command-line))
