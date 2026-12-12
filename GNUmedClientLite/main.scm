;; SPDX identifier GPL-3.0-or-later

(define db #f)
(define patient-name "")
(define patient-names #f)
(define remote-db-connected #f)
(define connection-error-message #f)

;; Heart rate variables
 
(define GNUmed-client-lite (list->table `(
  (main
   "GNUmed Client Lite"
   ("About" about)
   #f
   (spacer height 10)
   (image file "artwork.png")
   (spacer height 20)
   (button color ,Black text "Get Patient Name" action ,(lambda () 'get-patient-name))
   (spacer height 10)
   (button color ,Black text "Record blood pressure" action ,(lambda () 'record-blood-pressure))
   (spacer height 10)
   (button color ,Black text "Record body temperature" action ,(lambda () 'record-body-temperature))
   (spacer height 10)
   (button color ,Black text "Record heart rate" action ,(lambda () 'record-heart-rate))
   (spacer height 10)
   (button color ,Black text "Record respiratory rate" action ,(lambda () 'record-respiratory-rate))
   (spacer height 10)
   (label text ,(lambda () (object->string patient-name)))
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
  (button color, Black text "Store choosen name"
      action ,(lambda ()
                 (begin
                   (set! patient-name (uiget 'name-id ""))
                     'main)))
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
                       'main)))
   )
  (record-blood-pressure
   "Record Blood Pressure"
   ("Cancel" main)
   #f
   (spacer height 5)
   ,(lambda () `(label text ,(string-append "Blood pressure for: " patient-name)))
   (spacer height 5)
   (label text "Measurement device")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bpMeasDeviceVS.html
   ;; May want to have an other field
   (dropdown id blood-pressure-measurement-device-id
             text "No selection made"
             entries ("Aneroid sphygmomanometer"
                      "Doppler device"
                      "Invasive blood pressure monitor"
                      "Mercury sphygmomanometer"
                      "Non-invasive blood pressure monitor"
                      "Automatic-inflation electronic sphygmomanometer, non-portable"
                      "Automatic-inflation electronic sphygmomanometer, portable, arm/wrist"
                      "Automatic-inflation electronic sphygmomanometer, portable, finger")
             location ui)
   (spacer height 5)
   (label text "Measurement site on body")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bpmeasbodylocationprecoord.html
   ;; May want to add icons and an other field
   (dropdown id blood-pressure-measurement-site-id
             text "No selection made"
             entries ("Dorsal digital artery of foot"
                      "Proper volar digital arteries"
                      "Brachial artery"
                      "Left brachial artery"
                      "Right brachial artery"
                      "Femoral artery"
                      "Left femoral artery"
                      "Right femoral artery"
                      "Radial artery"
                      "Left radial artery"
                      "Right radial artery"
                      "Posterior tibial artery"
                      "Left posterior tibial artery"
                      "Right posterior tibial artery"
                      "Ascending aorta"
                      "Descending aorta"
                      "Aortic arch"
                      "Abdominal aorta")
	     location ui)
   (spacer height 5)
   (label text "Body position during measurement")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bodyPositionVS.html
   ;; Would be nice to have icons as well/instead
   (dropdown id blood-pressure-body-position-id
             text "No selection made"
             entries ("Fowler's position"
                      "Inverse Trendelenburg position"
                      "Left lateral decubitus position"
                      "Left lateral tilt"
                      "Prone body position"
                      "Recumbent body position"
                      "Reverse trendelenburg positioning"
                      "Right lateral decubitus position"
                      "Right lateral tilt"
                      "Sitting position"
                      "Supine body position"
                      "Trendelenburg position")
             location ui)
   (spacer height 5)
   (label text "Sleep status")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-sleepStatusVS.html
   (dropdown id blood-pressure-sleep-status-id
             text "No selection made"
             entries ("Awake"
                      "Asleep")
             location ui)
   (label text "Exercise status")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-exertionPhaseVS.html
   (dropdown id blood-pressure-exercise-status-id
             text "No selection made"
             entries ("After exercise"
                      "Before exercise"
                      "During exercise"
                      "At rest")
             location ui)
   (spacer height 5)
   (label text "Systolic blood pressure (mm Hg)")
   (spacer height 5)
   (textentry id blood-pressure-systolic-id keypad numint location ui)
   (spacer height 5)
   (label text "Diastolic blood pressure (mm Hg)")
   (spacer height 5)
   (textentry id blood-pressure-diastolic-id keypad numint location ui)
   (spacer height 5)
   (button color ,Black text "Save"
      action ,(lambda ()
                (let* ((blood-pressure-systolic (uiget 'blood-pressure-systolic-id "0"))
                       (blood-pressure-diastolic (uiget 'blood-pressure-diastolic-id "0"))
                       (blood-pressure-measurement-device (uiget 'blood-pressure-measurement-device-id ""))
                       (blood-pressure-measurement-site (uiget 'blood-pressure-measurement-site-id ""))
                       (blood-pressure-body-position (uiget 'blood-pressure-body-position-id ""))
                       (blood-pressure-sleep-status (uiget 'blood-pressure-sleep-status-id ""))
                       (blood-pressure-exercise-status (uiget 'blood-pressure-exercise-status-id ""))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalsbloodpressuretbl values('"
                                                    patient-name
                                                    "',"
                                                    blood-pressure-systolic
                                                    ","
                                                    blood-pressure-diastolic
                                                    ",'"
                                                    blood-pressure-measurement-device
                                                    "','"
                                                    blood-pressure-measurement-site
                                                    "','"
                                                    blood-pressure-body-position
                                                    "','"
                                                    blood-pressure-sleep-status
                                                    "','"
                                                    blood-pressure-exercise-status
                                                    "','"
                                                    ts
                                                    "')")))
                     (sqlite-query db "create table if not exists vitalsbloodpressuretbl(name text, bps smallint, bpd smallint, bpmd text, bpms text, bpbp text, bpss text, bpes text, ts text)")
                                     ;; If get defaults, assume an erroneous recording
                     (if (and (not (eq? blood-pressure-systolic "0"))
                              (not (eq? blood-pressure-diastolic "0")))
                         (sqlite-query db add-record))
                     (uiset 'blood-pressure-systolic-id "")
                     (uiset 'blood-pressure-diastolic-id "")
                     (uiset 'blood-pressure-measurement-device-id "")
                     (uiset 'blood-pressure-measurement-site-id "")
                     (uiset 'blood-pressure-body-position-id "")
                     (uiset 'blood-pressure-sleep-status-id "")
                     (uiset 'blood-pressure-exercise-status-id "")
                'main)))
 )
  (record-heart-rate
   "Record Heart Rate"
   ("Cancel" main)
   #f
   (spacer height 5)
   ,(lambda () `(label text ,(string-append "Heart rate for: " patient-name)))
   (spacer height 5)
   (label text "Measurement device")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-heartRateMeasDeviceVS.html
   ;; May want to have an other field
   (dropdown id heart-rate-measurement-device-id
             text "No selection made"
             entries ("Bedside heart rate monitor"
                      "Doppler device"
                      "Electrocardiographic monitor and recorder"
                      "Invasive blood pressure monitor"
                      "Non-invasive blood pressure monitor"
                      "Pulse oximeter"
                      "Automatic-inflation electronic sphygmomanometer, non-portable"
                      "Automatic-inflation electronic sphygmomanometer, portable, arm/wrist"
                      "Automatic-inflation electronic sphygmomanometer, portable, finger"
                      "Implantable pulmonary artery pressure monitoring system"
                      "Wearable neonatal heart rate meter")
             location ui)
   (spacer height 5)
   (label text "Measurement site on body")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-heartRateMeasBodyLocationPrecoordVS.html
   ;; May want to add icons and an other field
   (dropdown id heart-rate-measurement-site-id
             text "No selection made"
             entries ("Common carotid artery"
                      "Left common carotid artery"
                      "Right common carotid artery"
                      "Apex of heart"
                      "Brachial artery"
                      "Dorsalis pedis artery"
                      "Femoral artery"
                      "Left brachial artery"
                      "Left dorsalis pedis artery"
                      "Left femoral artery"
                      "Left popliteal artery"
                      "Left posterior tibial artery"
                      "Left pulmonary artery"
                      "Left radial artery"
                      "Left ulnar artery"
                      "Popliteal artery"
                      "Posterior tibial artery"
                      "Radial artery"
                      "Right brachial artery"
                      "Right dorsalis pedis artery"
                      "Right femoral artery"
                      "Right popliteal artery"
                      "Right radial artery"
                      "Right posterior tibial artery"
                      "Right pulmonary artery"
                      "Right ulnar artery"
                      "Superficial temporal artery"
                      "Right superficial temporal artery"
                      "Left superficial temporal artery"
                      "Ulnar artery")
          location ui)
   (spacer height 5)
   (label text "Body position during measurement")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bodyPositionVS.html
   ;; Would be nice to have icons as well/instead
   (dropdown id heart-rate-body-position-id
             text "No selection made"
             entries ("Fowler's position"
                      "Inverse Trendelenburg position"
                      "Left lateral decubitus position"
                      "Left lateral tilt"
                      "Prone body position"
                      "Recumbent body position"
                      "Reverse trendelenburg positioning"
                      "Right lateral decubitus position"
                      "Right lateral tilt"
                      "Sitting position"
                      "Supine body position"
                      "Trendelenburg position")
             location ui)
   (spacer height 5)
   (label text "Sleep status")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-sleepStatusVS.html
   (dropdown id heart-rate-sleep-status-id
             text "No selection made"
             entries ("Awake"
                      "Asleep")
             location ui)
   (label text "Exercise status")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-exertionPhaseVS.html
   (dropdown id heart-rate-exercise-status-id
             text "No selection made"
             entries ("After exercise"
                      "Before exercise"
                      "During exercise"
                      "At rest")
             location ui)
   (spacer height 5)
   (label text "Heart rate (Beats per minute)")
   (spacer height 5)
   (textentry id heart-rate-id keypad numint location ui)
   (spacer height 5)
   (button color ,Black text "Save"
      action ,(lambda ()
                (let* ((heart-rate (uiget 'heart-rate-id "0"))
                       (heart-rate-measurement-device (uiget 'heart-rate-measurement-device-id ""))
                       (heart-rate-measurement-site (uiget 'heart-rate-measurement-site-id ""))
                       (heart-rate-sleep-status (uiget 'heart-rate-sleep-status-id ""))
                       (heart-rate-exercise-status (uiget 'heart-rate-exercise-status-id ""))
                       (heart-rate-body-position (uiget 'heart-rate-body-position-id ""))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalsheartratetbl values('"
                                                    patient-name
                                                    "',"
                                                    heart-rate
                                                    ",'"
                                                    heart-rate-measurement-device
                                                    "','"
                                                    heart-rate-measurement-site
                                                    "','"
                                                    heart-rate-sleep-status
                                                    "','"
                                                    heart-rate-exercise-status
                                                    "','"
                                                    heart-rate-body-position
                                                    "','"
                                                    ts
                                                    "')")))
                     (sqlite-query db "create table if not exists vitalsheartrateetbl(name text, hr smallint, hrmd text, hrms text, hrss text, hres text, hrbp text, ts text)")
                                     ;; If get defaults, assume an erroneous recording
                     (if (not (eq? heart-rate "0"))
                         (sqlite-query db add-record))
                     (uiset 'heart-rate-id "0")
                     (uiset 'heart-rate-measurement-device-id "")
                     (uiset 'heart-rate-measurement-site-id "")
                     (uiset 'heart-rate-sleep-status-id "")
                     (uiset 'heart-rate-exercise-status-id "")
                     (uiset 'heart-rate-body-position-id "")
                'main)))
  )
  (record-body-temperature
   "Record Body Temperature"
   ("Cancel" main)
   #f
   (spacer height 5)
   ,(lambda () `(label text ,(string-append "Body temperature for: " patient-name)))
   (spacer height 5)
   (label text "Measurement device")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bodyTempMeasurementDeviceVS.html
   ;; May want to have an other field
   (dropdown id temperature-measurement-device-id
             text "No selection made"
             entries ("Capillary patient thermometer, mercury"
                      "Electronic patient thermometer"
                      "Forehead thermometer"
                      "Infrared patient thermometer, ear"
                      "Infrared patient thermometer, skin"
                      "Liquid-crystal patient thermometer"
                      "Thermocouple"
                      "Thermographic camera"
                      "Tympanic thermometer")
             location ui)
   (spacer height 5)
   (label text "Measurement site on body")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bodyTempMeasBodyLocationPrecoordVS.html
   ;; May want to add icons and an other field
   (dropdown id temperature-measurement-site-id
             text "No selection made"
             entries ("Ear"
                      "Finger"
                      "Forehead"
                      "Nasal cavity"
                      "Nasopharynx"
                      "Oral cavity"
                      "Rectum"
                      "Axillary fossa"
                      "Toe"
                      "Tympanic membrane"
                      "Urinary bladder")
             location ui)
   (spacer height 5)
   (label text "Body Temperature (Degrees Celsius)")
   (spacer height 5)
   (textentry id temperature-id keypad numfloat location ui)
   (spacer height 5)
   (button color ,Black text "Save"
      action ,(lambda ()
                (let* ((temperature (uiget 'temperature-id "0"))
                       (temperature-measurement-device (uiget 'temperature-measurement-device-id ""))
                       (temperature-measurement-site (uiget 'temperature-measurement-site-id ""))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalstemperaturetbl values('"
                                                    patient-name
                                                    "',"
                                                    temperature
                                                    ",'"
                                                    temperature-measurement-device
                                                    "','"
                                                    temperature-measurement-site
                                                    "','"
                                                    ts
                                                    "')")))
                     (sqlite-query db "create table if not exists vitalstemperaturetbl(name text, t float, tmd text, tms text, ts text)")
                                     ;; If get defaults, assume an erroneous recording
                     (if (not (eq? temperature "0"))
                         (sqlite-query db add-record))
                     (uiset 'temperature-id "0")
                     (uiset 'temperature-measurement-device-id "")
                     (uiset 'temperature-measurement-site-id "")
                'main)))
  )
  (record-respiratory-rate
   "Record Respiratory Rate"
   ("Cancel" main)
   #f
   (spacer height 5)
   ,(lambda () `(label text ,(string-append "Respiratory rate for: " patient-name)))
   (spacer height 5)
   (label text "Measurement method")
   (spacer height 5)
    ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-respiratoryRateMeasMethodVS.html
   (dropdown id respiratory-rate-measurement-method-id
             text "No selection made"
             entries ("Auscultation"
                      "Inspection"
                      "Monitoring procedure")
             location ui)
   (spacer height 5)
   (label text "Measurement device")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-respiratoryRateMeasDeviceVS.html
   (dropdown id respiratory-rate-measurement-device-id
             text "No selection made"
             entries ("Impedance pneumography recording/analysis system"
                      "Peak flow meter"
                      "Patient monitoring system module, electrocardiographic/respiratory"
                      "Patient monitoring system module, respiratory"
                      "Respiration strain gauge"
                      "Capnograph sensor device")
             location ui)
   (spacer height 5)
   (label text "Body position during measurement")
   (spacer height 5)
   ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-bodyPositionVS.html
   ;; Would be nice to have icons as well/instead
   (dropdown id respiratory-rate-body-position-id
             text "No selection made"
             entries ("Fowler's position"
                      "Inverse Trendelenburg position"
                      "Left lateral decubitus position"
                      "Left lateral tilt"
                      "Prone body position"
                      "Recumbent body position"
                      "Reverse trendelenburg positioning"
                      "Right lateral decubitus position"
                      "Right lateral tilt"
                      "Sitting position"
                      "Supine body position"
                      "Trendelenburg position")
             location ui)
   (spacer height 5)
   (label text "Exercise status")
   (spacer height 5)
    ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-exertionPhaseVS.html
   (dropdown id respiratory-rate-exercise-status-id
             text "No selection made"
             entries ("After exercise"
                      "Before exercise"
                      "During exercise"
                      "At rest")
             location ui)
   (spacer height 5)
   (label text "Measurement setting")
   (spacer height 5)
    ;; https://build.fhir.org/ig/HL7/cimi-vital-signs/ValueSet-MeasSettingVS.html
   (dropdown id respiratory-rate-measurement-setting-id
             text "No selection made"
             entries ("Hospital"
                      "Home"
                      "Clinic")
             location ui)
   (spacer height 5)
   (label text "Respiratory rate (Breaths per minute)")
   (spacer height 5)
   (textentry id respiratory-rate-id keypad numint location ui)
   (spacer height 10)
   (button color ,Black text "Save"
      action ,(lambda ()
                (let* ((respiratory-rate-measurement-method (uiget 'respiratory-rate-measurement-method-id ""))
                       (respiratory-rate-measurement-device (uiget 'respiratory-rate-measurement-device-id ""))
                       (respiratory-rate-body-position (uiget 'respiratory-rate-body-position-id ""))
                       (respiratory-rate-exercise-status (uiget 'respiratory-rate-exercise-status-id ""))
                       (respiratory-rate-measurement-setting (uiget 'respiratory-rate-measurement-setting-id ""))
                       (respiratory-rate (uiget 'respiratory-rate-id "-1"))
                       (ts (seconds->string (current-seconds) "%Y-%m-%d-%H:%M:%S"))
                       (add-record (string-append "insert into vitalsrespiratoryratetbl values('"
                                                    patient-name
                                                    "',"
                                                    respiratory-rate
                                                    ",'"
                                                    respiratory-rate-measurement-method
                                                    "','"
                                                    respiratory-rate-measurement-device
                                                    "','"
                                                    respiratory-rate-body-position
                                                    "','"
                                                    respiratory-rate-exercise-status
                                                    "','"
                                                    respiratory-rate-measurement-setting
                                                    "','"
                                                    ts
                                                    "')")))
                     (sqlite-query db "create table if not exists vitalsrespiratoryratetbl(name text, rr smallint, rrmm text, rrmd text, rrbp text, rres text, rrms text, ts text)")
                                     ;; If get defaults, assume an erroneous recording
                     (if (not (eq? respiratory-rate "-1"))
                         (sqlite-query db add-record))
                     (set! patient-name "")
                     (uiset 'respiratory-rate-measurement-method-id "")
                     (uiset 'respiratory-rate-measurement-device-id "")
                     (uiset 'respiratory-rate-body-position-id "")
                     (uiset 'respiratory-rate-exercise-status-id "")
                     (uiset 'respiratory-rate-measurement-setting-id "")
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
                  (let* ((temperature-file (string-append (system-shareddirectory)
                                                          (system-pathseparator)
                                                          "vitalstemperature.csv"))
                         (temperature-data (sqlite-query db "SELECT * FROM vitalstemperaturetbl"))
                         (blood-pressure-file (string-append (system-shareddirectory)
                                                             (system-pathseparator)
                                                             "vitalsbloodpressure.csv"))
                         (blood-pressure-data (sqlite-query db "SELECT * FROM vitalsbloodpressuretbl"))
                         (heart-rate-file (string-append (system-shareddirectory)
                                                         (system-pathseparator)
                                                         "vitalsheartrate.csv"))
                         (heart-rate-data (sqlite-query db "SELECT * FROM vitalsheartratetbl"))
                         (respiratory-rate-file (string-append (system-shareddirectory)
                                                               (system-pathseparator)
                                                               "vitalsresipratoryrate.csv"))
                         (respiratory-rate-data (sqlite-query db "SELECT * FROM vitalsrespiratoryratetbl")))
                        (if (not (file-exists? (system-shareddirectory)))
                            (create-directory (system-shareddirectory)))
                        (csv-write temperature-file temperature-data)
                        (csv-write blood-pressure-file blood-pressure-data)
                        (csv-write heart-rate-file heart-rate-data)
                        (csv-write respiratory-rate-file respiratory-rate-data)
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
