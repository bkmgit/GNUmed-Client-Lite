;; SPDX identifier GPL-3.0-or-later

(define db #f)

(define GNUmed-client-lite (list->table `(
  (main
   "GNUmed Client Lite"
   ("About" about)
   #f
   (spacer height 10)
   (image file "artwork.png")
   (spacer height 20)
   (button color ,Black text "Record Vitals" action record-vitals)
   (spacer height 10)
   (button color ,Black text "Export Vitals" action export-vitals)
   (spacer)
  )
  (record-vitals
   "Record Vitals"
   ("Back" main)
   #f
   (spacer height 5)
   (label text "Name")
   (spacer height 5)
   (textentry id name-id name #t location ui)
   (spacer height 5)
   (label text "Systolic blood pressure (mm Hg)")
   (spacer height 5)
   (textentry id bp-s-id keypad numint location ui)
   (spacer height 5)
   (label text "Diastolic blood pressure (mm Hg)")
   (spacer height 5)
   (textentry id bp-d-id keypad numint location ui)
   (spacer height 5)
   (label text "Body temperature (Celsius)")
   (spacer height 5)
   (textentry id temperature-id keypad numfloat location ui)
   (spacer height 5)
   (label text "Heart rate (Beats per minute)")
   (spacer height 5)
   (textentry id heart-rate-id keypad numint location ui)
   (spacer height 5)
   (label text "Respiratory rate (Breaths per minute)")
   (spacer height 5)
   (textentry id respiratory-rate-id keypad numint location ui)
   (spacer height 10)
   (button color ,Black text "Save"
      action ,(lambda ()
                (let* ((name (uiget 'name-id ""))
                       (blood-pressure-systolic (uiget 'bp-s-id "0"))
                       (blood-pressure-diastolic (uiget 'bp-d-id "0"))
                       (body-temperature (uiget 'temperature-id "0"))
                       (heart-rate (uiget 'heart-rate-id "0"))
                       (respiratory-rate (uiget 'respiratory-rate-id "0"))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalstbl values('"
                                                    name
                                                    "',"
                                                    blood-pressure-systolic
                                                    ","
                                                    blood-pressure-diastolic
                                                    ","
                                                    body-temperature
                                                    ","
                                                    heart-rate
                                                    ","
                                                    respiratory-rate
                                                    ",'"
                                                    ts
                                                    "')")))
                     (sqlite-query db "create table if not exists vitalstbl(name text, bps smallint, bpd smallint, bt float, hr smallint, rr smalint, ts text)")
                                     ;; If get defaults, assume an erroneous recording
                     (if (and (not (eq? blood-pressure-systolic "0"))
                              (not (eq? blood-pressure-diastolic "0"))
                              (not (eq? blood-temperature "0"))
                              (not (eq? blood-pressure-diastolic "0")))
                         (sqlite-query db add-record))
                     (uiset 'name-id "")
                     (uiset 'bp-s-id "")
                     (uiset 'bp-d-id "")
                     (uiset 'temperature-id "")
                     (uiset 'heart-rate-id "")
                     (uiset 'respiratory-rate-id "")
                'main)))
  )
  (export-vitals
   "Vital records as csv"
   ("Back" main)
   #f
   (spacer height 50)
   (label text ,(lambda () (object->string (system-shareddirectory))))
   (spacer height 20)
   (button color ,Black text "Export data"
       action ,(lambda ()
                  (let* ((file (string-append (system-shareddirectory)
                                              (system-pathseparator)
                                              "vitals.csv"))
                         (vitals-data (sqlite-query db "SELECT * FROM vitalstbl")))
                        (if (not (file-exists? (system-shareddirectory)))
                            (create-directory (system-shareddirectory)))
                        (csv-write file vitals-data)
                'main)))
   )
   (about
    "About"
    ("Back" main)
    #f
    (spacer height 50)
    (label text "Read records from GNUmed and record vitals.")
   )
   )))

(define gui #f)
(define form #f)

(main
;; initialization
(lambda (w h)
    (make-window 480 800)
    (glgui-orientation-set! GUI_PORTRAIT)
    (set! gui (make-glgui))
    (set! db (sqlite-open (string-append (system-directory) (system-pathseparator) "vitals.sqlite")))
    (if (not db) (error "Cannot open database"))
    (let* ((w (glgui-width-get))
        (h (glgui-height-get)))
    (glgui-box gui 0 0 w h Purple)
    (set! form (glgui-uiform gui 0 0 w h)))

    (glgui-widget-set! gui form 'sandbox (system-directory))
    (glgui-widget-set! gui form 'uiform GNUmed-client-lite)

    ;; Set font
    (glgui-widget-set! gui form 'fnt ascii_18.fnt)

)
;; events
(lambda (t x y)
    (if (= t EVENT_KEYPRESS) (begin
    (if (= x EVENT_KEYESCAPE) (terminate))))
    (glgui-event gui t x y))

;; termination
(lambda () (when db (sqlite-close db) (set! db #f)) #t)
;; suspend
(lambda () (glgui-suspend))
;; resume
(lambda () (glgui-resume))
)

;; eof
