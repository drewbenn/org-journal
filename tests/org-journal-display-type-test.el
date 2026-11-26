
(load "org-journal-test.el")
(setq ert-batch-backtrace-right-margin 170)


(setq org-journal-debug-state nil)
(defun org-journal-debug-msg (msg)
  (if org-journal-debug-state (message "%s" msg)))

(setq org-journal-display-type-test--message-count 0)
(setq org-journal-display-type-test--message-msg "")
(defun org-journal-display-type-test--message--expect (&rest msg)
  "Expect MSG and increment message-count."
  (setq org-journal-display-type-test--message-count (1+ org-journal-display-type-test--message-count))
  msg)
;  (should (string-equal org-journal-display-type-test--message-msg msg)))

(ert-deftest org-journal-display-types--yearly-file--test ()
  "Provides test cases:
|------------------------+------+-------+------+-------+------+-------|
| file-type------------> | week | month | year | month | year | year  |
| display-type---------> | day  | day   | day  | week  | week | month |
|              TEST CASE |      |       |      |       |      |       |
|------------------------+------+-------+------+-------+------+-------|
|        MOVING BACKWARD |      |       |      |       |      |       |
| from/to the middle     |      |       | dyb1 |       |      |       |
| already at first*      |      |       | dyb2 |       |      |       |
| to the first           |      |       |      |       |      |       |
| to first of this file  |      |       |      |       |      |       |
| into previous file     |      |       |      |       |      |       |
| repeat inside file     |      |       |      |       |      |       |
| repeat past the first  |      |       |      |       |      |       |
| across a partial       | n/a  | n/a   | n/a  |       |      | n/a   |
|------------------------+------+-------+------+-------+------+-------|
|         MOVING FORWARD |      |       |      |       |      |       |
| from/to the middle     |      |       | dyf1 |       |      |       |
| already at last*       |      |       |      |       |      |       |
| to the last            |      |       |      |       |      |       |
| to last of this file   |      |       |      |       |      |       |
| into next file         |      |       |      |       |      |       |
| repeat inside file     |      |       |      |       |      |       |
| repeat past the last   |      |       |      |       |      |       |
| across a partial       | n/a  | n/a   | n/a  |       |      | n/a   |
|------------------------+------+-------+------+-------+------+-------|
|        REFRESH DISPLAY |      |       |      |       |      |       |
| in the middle          |      |       | dyr1 |       |      |       |
| already at first       |      |       |      |       |      |       |
| already at last        |      |       |      |       |      |       |
| at first AND last      |      |       |      |       |      |       |
| into previous file     |  n/a |  n/a  |  n/a |       |      | n/a   |
| into next file         |  n/a |  n/a  |  n/a |       |      | n/a   |
|------------------------+------+-------+------+-------+------+-------|
  * note that these two tests won't actually move and thus won't narrow
"
  (org-journal-test-macro
      (let ((org-journal-debug-state nil) ;; set to t for failure hints
            ;;            |<--------- inputs ------------>|<------ outputs ------->|
            ;;cases:  id   disp   start-date   s-pt action msg-cnt pt pt-min pt-max
            (tests '((dyb1 daily (01 08 2026)  219  prev   0       80     80    156)
                     (dyb2 daily (11 30 2025)   61  prev   1       61      1    381)
                     (dyf1 daily (01 08 2026)  219  next   0      236    236    313)
                     (dyr1 daily (01 08 2026)  219  narr   0      219    157    235))))
        ;; Copy test files to temporary directory -- doesn't need to
        ;; be within loop because we don't modify any files.
        (let ((org-journal-file-type 'yearly)
              (org-journal-file-format "%Y")
              org-journal-display-type)
          (copy-directory
           (directory-file-name "tests/journals/display")
           (file-name-as-directory org-journal-dir-test) nil nil t)

          (dolist (tc tests) ;; run each test case in sequence
            (org-journal-debug-msg (format "Starting test %s." (nth 0 tc)))

            ;; initialize per-test case variables and go to start point
            (setq org-journal-display-type-test--message-count 0)
            (setq org-journal-display-type-test--message-msg "")
            (org-journal-read-or-display-entry (org-journal--calendar-date->time (nth 2 tc)))
            (org-end-of-meta-data)
            (should (= (nth 3 tc) (point))) ;; safety check: is test case written properly
            
            (let ((org-journal-display-type (nth 1 tc)))
              (cl-letf (((symbol-function 'message) 'org-journal-display-type-test--message--expect))
                (pcase (nth 4 tc)
                  ('prev (when (> (nth 5 tc) 0)
                           (setq org-journal-display-type-test--message-msg
                                 "No journal display unit before this one"))
                         (org-journal-previous-display-type 1))
                  ('next (when (> (nth 5 tc) 0)
                           (setq org-journal-display-type-test--message-msg
                                 "No journal entry after this one"))
                         (org-journal-next-display-type 1))
                  ('narr (org-journal--narrow-to-display-selection))
                  (_ (should nil))) ;; test case is incorrect
                (should (= (nth 5 tc) org-journal-display-type-test--message-count))
                (should (= (nth 6 tc) (point)))
                (should (= (nth 7 tc) (point-min))) ;; point in true (not narrowed) buffer
                (should (= (nth 8 tc) (point-max))))))))))


;; TODO: tests to finish filling out the table of test cases
;; TODO: tests for (org-journal--display-dates-equalp)
;; TODO: add tests for narrowing with different values for `org-journal-start-on-weekday'

;; (defun DJB/one (msg)
;;   (concat ">" (format "%s" msg) "<."))
;; (defun DJB/two (msg)
;;   (message (concat "_" (format "%s" msg) "_")))
;; (cl-letf (((symbol-function 'message) 'DJB/one))
;;   (DJB/two "Hi"))
