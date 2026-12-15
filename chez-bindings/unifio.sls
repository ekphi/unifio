(library (unifio (0 0 0))
  (export make-callbacks
          app-run
          app-proceed
          app-exit-success
          app-exit-failure

          event-resized
          event-rescaled
          event-quit
          event-unknown

          make-color

          make-grid
          grid-height
          grid-height
          grid-deinit
          grid-resize
          grid-rescale
          grid-draw-char-color-at
          grid-draw-char-fg-at
          grid-set-background-color
          grid-clear
          grid-present)

  (import (chezscheme))

  (define _pre-init (load-shared-object "libunifio.so"))

  (define make-callbacks
    (lambda (init iterate event quit)
      `(,(foreign-callable __collect_safe init () int)
        ,(foreign-callable __collect_safe iterate () int)
        ,(foreign-callable __collect_safe event (int) int)
        ,(foreign-callable __collect_safe quit (int) void))))

  (define app-run
    (lambda (callbacks)
      (let ([unifio-app-run
             (foreign-procedure __collect_safe "unifio_app_run"
               (void* void* void* void*) stdbool)])
        (apply unifio-app-run (map foreign-callable-entry-point callbacks)))))

  (define app-proceed 0)
  (define app-exit-success 1)
  (define app-exit-failure 2)

  (define event-resized 0)
  (define event-rescaled 1)
  (define event-quit 2)
  (define event-unknown 3)

  (define make-color
    (case-lambda
      [(r g b) (make-color r g b 255)]
      [(r g b a) (logior (ash r 24) (ash g 16) (ash b 8) a)]))

  (define make-grid
    (foreign-procedure "unifio_grid_init"
      (string unsigned-32 unsigned-32 unsigned-32 string single-float) void*))

  (define grid-height
    (foreign-procedure "unifio_grid_height" (void*) unsigned-32))

  (define grid-width
    (foreign-procedure "unifio_grid_width" (void*) unsigned-32))

  (define grid-deinit
    (foreign-procedure "unifio_grid_deinit" (void*) void))

  (define grid-resize
    (foreign-procedure "unifio_grid_resize" (void*) stdbool))

  (define grid-rescale
    (foreign-procedure "unifio_grid_rescale" (void*) stdbool))

  (define grid-draw-char-color-at
    (foreign-procedure "unifio_grid_draw_char_color_at"
      (void* unsigned-8 unsigned-32 unsigned-32 unsigned-32 unsigned-32) stdbool))

  (define grid-draw-char-fg-at
    (foreign-procedure "unifio_grid_draw_char_fg_at"
      (void* unsigned-8 unsigned-32 unsigned-32 unsigned-32) stdbool))

  (define grid-set-background-color
    (foreign-procedure "unifio_grid_set_background_color"
      (void* unsigned-32) void))

  (define grid-clear
    (foreign-procedure "unifio_grid_clear" (void*) stdbool))

  (define grid-present
    (foreign-procedure "unifio_grid_present" (void*) stdbool)))
