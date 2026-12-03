;; SPDX identifier GPL-3.0-or-later

(define db #f)
(define patient-name "")
(define patient-names #f)
(define remote-db-connected #f)
(define connection-error-message #f)

(define GNUmed-client-lite (list->table `(
  (main
   "GNUmed Client Lite"
   ("About" about)
   #f
   (spacer height 10)
   (image file "artwork.png")
   (spacer height 20)
   (button color ,Black text "Record Vitals" action get-patient-name)
   (spacer height 10)
   (button color ,Black text "Export Vitals" action export-vitals)
   (spacer)
  )
  (get-patient-name
    "Get Patient Name"
  ("Back" main)
  #f
  (spacer height 5)
  (button color ,Black text "Get name from GNUmed"
      action ,(lambda () 'name-from-GNUmed))
  (spacer height 5)
  (button color, Black text "Enter name manually"
      action ,(lambda () 'manual-name-entry))
  )
  (manual-name-entry
    "Enter name manually"
  ("Cancel" main)
  #f
  (spacer height 5)
  (textentry id name-id name #t location ui)
  (spacer height 10)
  (button color, Black text "Store name"
      action ,(lambda ()
                 (begin
		   (set! patient-name (uiget 'name-id ""))
                   'record-vitals)))
  )
 (name-from-GNUmed
    "Get Patient Names from GNUmed"
  ("Cancel" main)
  #f
  (spacer height 5)
  (label id info-id text "")
  (spacer height 5)
  (label text "Host address")
  (textentry id host-address-id default "publicdb.gnumed.de" keypad full location ui)
  (spacer height 5)
  (label text "Database name")
  (textentry id database-name-id default "gnumed_v23" keypad full location ui)
  (spacer height 5)
  (label text "Server port")
  (textentry id server-port-id keypad numint default "5432" location ui)
  (spacer height 5)
  (label text "User name")
  (textentry id user-name-id default "any-doc" keypad full location ui)
  (spacer height 5)
  (label text "Password")
  (textentry id password-id password #t default "any-doc" keypad full location ui)
  (spacer height 5)
  (button color, Black text "Get names from server"
      action ,(lambda ()
                 (let* ((host-address (uiget 'host-address-id "publicdb.gnumed.de"))
			(database-name (uiget 'database-name-id "gnumed_v23"))
			(server-port (uiget 'server-port-id "5432"))
			(user-name (uiget 'user-name-id "any-doc"))
			(user-password (uiget 'password-id "any-doc"))
			(conn-info (string-append "dbname="
                                                   database-name
                                                   " user="
                                                   user-name
                                                   " password="
                                                   user-password
                                                   " host="
                                                   host-address
                                                   " port="
                                                   server-port))
                        (conn (pq-connect conn-info))
			(conn-status (pq-status conn)))
                        (if (eq? conn-status CONNECTION_OK)
                          (let* ((query "SELECT pk_patient, title, firstnames, lastnames, preferred_name FROM dem.v_message_inbox WHERE pk_patient IS NOT NULL AND category='clinical'")
                                 (query-result (pq-query conn query)))
			    (if (eq? query-result #f)
			      (set! connection-error-message (pq-error-message conn))
			      (set! patient-names (let loop ((i 0)(out '()))
                                                     (if (fx= (length query-result) i) out
						       (loop (fx+ i 1)
                                                             (append out (list (string-mapconcat (list-ref query-result i) ", ")))))))))
			  (set! connection-error-message (pq-error-message conn)))
		        (pq-finish conn))
                 'select-name))
  )
  (select-name
    "Choose name from GNUmed"
    ("Cancel" main)
    #f
    (spacer height 5)
    (label text "Patient id, Title, First name, Last name, Preferred name")
    (spacer height 5)
    (dropdown text "Choose a name" id name-gnumed-id location ui entries ,(lambda  () patient-names))
    (spacer height 5)
    (button color, Black text "Store choosen name"
      action ,(lambda ()
                 (begin
                   (set! patient-name (uiget 'name-gnumed-id ""))
		   (if (not (eq? patient-name ""))
                     'record-vitals))))
   )
  (record-vitals
   "Record Vitals"
   ("Cancel" main)
   #f
   (spacer height 5)
   ,(lambda () `(label text ,(string-append "Vitals for: " patient-name)))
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
                (let* ((blood-pressure-systolic (uiget 'bp-s-id "0"))
                       (blood-pressure-diastolic (uiget 'bp-d-id "0"))
                       (body-temperature (uiget 'temperature-id "0"))
                       (heart-rate (uiget 'heart-rate-id "0"))
                       (respiratory-rate (uiget 'respiratory-rate-id "0"))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalstbl values('"
                                                    patient-name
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
                     (set! patient-name "")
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
