;; -*- lexical-binding: nil -*-

(load "org-journal-test.el")                ;; TODO: right way to do this? This is just to get the various macros
(setq ert-batch-backtrace-right-margin 170) ;; TODO: keep this?

;; Global variables for debugging tests.
(setq org-journal-debug-state nil)
(defun org-journal-debug-msg (msg)
  (if org-journal-debug-state (message "%s" msg)))

;; Implement `expect' using global variables and a replacement for the
;; function `message'.
(setq org-journal-test--message-count 0)
(setq org-journal-test--message-msg "")
(defun org-journal-test--message--expect (&rest msg)
  "Expect MSG and increment `org-journal-test--message-count'.

This is a lazy implementation of \"expect\" functionality.

Before it can be called, be sure to set `org-journal-test--message-msg'
to the string you expect to be sent to `message'.

After it has been called, you can use `should' with the variable
`org-journal-test--message-count' to see how many times this function
was called.

Implement this function for e.g. `message' by using a `let', like:
(cl-letf (((symbol-function 'message) 'org-journal-test--message-expect))
  (setq org-journal-test--message-msg \"Expected message string\")
  (function-under-test-that-calls-message)
  (should (= 1 org-journal-test--message-count)))"
  (setq org-journal-test--message-count (1+ org-journal-test--message-count))
  (should (string-equal org-journal-test--message-msg (car msg))))

(ert-deftest org-journal-display-types--yearly-file--test ()
  "Provide the test cases listed below.

|------------------------+------+-------+------+-------+------+-------|
| display-type---------> | day  | day   | day  | week  | week | month |
| file-type------------> | week | month | year | month | year | year  |
|              TEST CASE |      |       |      |       |      |       |
|------------------------+------+-------+------+-------+------+-------|
|        MOVING BACKWARD |      |       |      |       |      |       |
| from/to the middle     |      |       | dyb1 |       | wyb1 | myb1  |
| already at first*      |      |       | dyb2 |       | wyb2 | myb2  |
| to the first           |      |       | dyb3 |       | wyb3 | myb3  |
| to first of this file  |      |       | dyb4 |       | wyb4 | myb4  |
| into previous file     |      |       | dyb5 |       | wyb5 | myb5  |
| repeat inside file     |      |       | dyb6 |       | wyb6 | myb6  |
| repeat past the first  |      |       | dyb7 |       | wyb7 | myb7  |
| repeat from the first* |      |       | dyb8 |       | wyb8 | myb8  |
| repeat across partial  |  n/a |  n/a  |  n/a |       | wyb9 |  n/a  |
|------------------------+------+-------+------+-------+------+-------|
|         MOVING FORWARD |      |       |      |       |      |       |
| from/to the middle     |      |       | dyf1 |       | wyf1 | myf1  |
| already at last*       |      |       | dyf2 |       | wyf2 | myf2  |
| to the last            |      |       | dyf3 |       | wyf3 | myf3  |
| to last of this file   |      |       | dyf4 |       | wyf4 | myf4  |
| into next file         |      |       | dyf5 |       | wyf5 | myf5  |
| repeat inside file     |      |       | dyf6 |       | wyf6 | myf6  |
| repeat past the last   |      |       | dyf7 |       | wyf7 | myf7  |
| repeat from the last*  |      |       | dyf8 |       | wyf8 | myf8  |
| repeat across partial  |  n/a |  n/a  |  n/a |       | wyf9 |  n/a  |
|------------------------+------+-------+------+-------+------+-------|
|        REFRESH DISPLAY |      |       |      |       |      |       |
| in the middle          |      |       | dyr1 |       | wyr1 | myr1  |
| already at first       |      |       | dyr2 |       | wyr2 | myr2  |
| already at last        |      |       | dyr3 |       | wyr3 | myr3  |
| at first AND last      |      |       |      |       |      |       |
| into previous file     |  n/a |  n/a  |  n/a |       | wyr5 |  n/a  |
| into next file         |  n/a |  n/a  |  n/a |       | wyr6 |  n/a  |
|------------------------+------+-------+------+-------+------+-------|
  * starred tests won't actually move and thus won't narrow.
Empty test cases need to be covered by a different function."
  (org-journal-test-macro
      (let ((org-journal-file-type 'yearly)
            (org-journal-file-format "%Y")
            (test-case-count 0)
            org-journal-display-type
            (org-journal-debug-state nil) ;; set to t for failure hints
            ;;            |<-------------- inputs ------------>|<-- outputs -->|
            ;;cases:  id   run disp     start-date    pt action msg  pt min max
            (tests '((dyb1     daily   (01 08 2026)  219  prev   0   80  80 156)
                     (dyb2     daily   (11 30 2025)   61  prev   1   61   1 381)
                     (dyb3     daily   (12 23 2025)  163  prev   0    1   1 101)
                     (dyb4     daily   (01 02 2026)  140  prev   0    1   1  79)
                     (dyb5     daily   (01 01 2026)   63  prev   0  294 294 381)
                     (dyb6     daily   (02 03 2026)  297  prev2  0   80  80 156)
                     (dyb7     daily   (12 23 2025)  163  prev2  0    1   1 101)
                     (dyb8     daily   (11 30 2025)   61  prev2  1   61   1 381)
                     (dyf1     daily   (01 08 2026)  219  next   0  236 236 313)
                     (dyf2     daily   (04 09 2026)  452  next   1  452   1 469)
                     (dyf3     daily   (03 03 2026)  374  next   0  391 391 469)
                     (dyf4     daily   (12 29 2025)  258  next   0  294 294 381)
                     (dyf5     daily   (12 30 2025)  355  next   0    1   1  79)
                     (dyf6     daily   (01 02 2026)  140  next2  0  236 236 313)
                     (dyf7     daily   (03 03 2026)  374  next2  0  391 391 469)
                     (dyf8     daily   (04 09 2026)  452  next2  1  452   1 469)
                     (dyr1     daily   (01 08 2026)  219  narr   0  219 157 235)
                     (dyr2     daily   (11 30 2025)   61  narr   0   61   1 101)
                     (dyr3     daily   (04 09 2026)  452  narr   0  452 391 469)
                     ;; --- weekly display type tests:
                     (wyb1     weekly  (01 08 2026)  219  prev   0   80   1 156)
                     (wyb2     weekly  (11 30 2025)   61  prev   1   61   1 381)
                     (wyb3     weekly  (12 23 2025)  163  prev   0    1   1 101)
                     (wyb4     weekly  ( 1  8 2026)  219  prev   0   80   1 156)
                     (wyb5     weekly  ( 1  2 2026)  140  prev   0  294 198 381)
                     (wyb6     weekly  ( 3  3 2026)  374  prev2  0  157 157 235)
                     (wyb7     weekly  (12 23 2025)  163  prev2  0    1   1 101)
                     (wyb8     weekly  (11 30 2025)   61  prev2  1   61   1 381)
                     (wyb9     weekly  ( 1  8 2026)  219  prev2  0  294 198 381)
                     (wyf1     weekly  ( 1  8 2026)  219  next   0  236 236 313)
                     (wyf2     weekly  ( 4  9 2026)  452  next   1  452   1 469)
                     (wyf3     weekly  ( 3  3 2026)  374  next   0  391 391 469)
                     (wyf4     weekly  (12 23 2025)  163  next   0  198 198 381)
                     (wyf5     weekly  (12 29 2025)  258  next   0    1   1 156)
                     (wyf6     weekly  ( 1  2 2026)  140  next2  0  236 236 313)
                     (wyf7     weekly  ( 3  3 2026)  374  next2  0  391 391 469)
                     (wyf8     weekly  ( 4  9 2026)  452  next2  1  452   1 469)
                     (wyf9     weekly  (12 29 2025)  258  next2  0  157 157 235)
                     (wyr1     weekly  ( 2  3 2026)  297  narr   0  297 236 313)
                     (wyr2     weekly  (11 30 2025)   61  narr   0   61   1 101)
                     (wyr3     weekly  ( 4  9 2026)  452  narr   0  452 391 469)
                     ;wyr4: not tested in this function
                     (wyr5     weekly  ( 1  1 2026)   63  narr   0   63   1 156)
                     (wyr6     weekly  (12 30 2025)  355  narr   0  355 198 381)
                     ;; --- monthly display type tests:
                     (myb1     monthly (02 03 2026)  297  prev   0  157   1 235)
                     (myb2     monthly (11 30 2025)   61  prev   1   61   1 381)
                     (myb3     monthly (12 29 2025)  258  prev   0    1   1 101)
                     (myb4     monthly (02 03 2026)  297  prev   0  157   1 235)
                     (myb5     monthly (01 02 2026)  140  prev   0  294 102 381)
                     (myb6     monthly (03 03 2026)  374  prev2  0  157   1 235)
                     (myb7     monthly (12 29 2025)  258  prev2  0    1   1 101)
                     (myb8     monthly (11 30 2025)   61  prev2  1   61   1 381)
                     (myf1     monthly (02 03 2026)  297  next   0  314 314 390)
                     (myf2     monthly (04 09 2026)  452  next   1  452   1 469)
                     (myf3     monthly (03 03 2026)  374  next   0  391 391 469)
                     (myf4     monthly (11 30 2025)   61  next   0  102 102 381)
                     (myf5     monthly (12 29 2025)  258  next   0    1   1 235)
                     (myf6     monthly (01 02 2026)  140  next2  0  314 314 390)
                     (myf7     monthly (03 03 2026)  374  next2  0  391 391 469)
                     (myf8     monthly (04 09 2026)  452  next2  1  452   1 469)
                     (myr1     monthly (02 03 2026)  297  narr   0  297 236 313)
                     (myr2     monthly (11 30 2025)   61  narr   0   61   1 101)
                     (myr3     monthly (04 09 2026)  452  narr   0  452 391 469))))
        ;; Copy test files to temporary directory -- doesn't need to
        ;; be within loop because no tests modify any of them.
        (copy-directory
         (directory-file-name "tests/journals/display")
         (file-name-as-directory org-journal-dir-test) nil nil t)

        (dolist (tc tests) ;; run each test case in sequence
          (org-journal-debug-msg (format "Starting test %s." (nth 0 tc)))
          (when (nth 1 tc) ;; skip a test case by putting nil 2nd

            ;; initialize per-test case variables and go to start point
            (setq org-journal-test--message-count 0)
            (setq org-journal-test--message-msg "")
            (org-journal-read-or-display-entry (org-journal--calendar-date->time (nth 2 tc)))
            (org-end-of-meta-data)
            (should (= (nth 3 tc) (point))) ;; safety check: is test case written properly

            (let ((org-journal-display-type (nth 1 tc)))
              (cl-letf (((symbol-function 'message) 'org-journal-test--message--expect))
                (pcase (nth 4 tc)
                  ('prev (when (> (nth 5 tc) 0)
                           (setq org-journal-test--message-msg
                                 "No journal display unit before this one"))
                         (org-journal-previous-display-type 1))
                  ('prev2 (when (> (nth 5 tc) 0)
                            (setq org-journal-test--message-msg
                                  "No journal display unit before this one"))
                          (org-journal-previous-display-type 2))
                  ('next (when (> (nth 5 tc) 0)
                           (setq org-journal-test--message-msg
                                 "No journal display unit after this one"))
                         (org-journal-next-display-type 1))
                  ('next2 (when (> (nth 5 tc) 0)
                           (setq org-journal-test--message-msg
                                 "No journal display unit after this one"))
                         (org-journal-next-display-type 2))
                  ('narr (org-journal--narrow-to-display-selection))
                  (_ (should nil))) ;; test case is incorrect
                (should (= (nth 5 tc) org-journal-test--message-count))
                (should (= (nth 6 tc) (point)))
                (should (= (nth 7 tc) (point-min)))
                (should (= (nth 8 tc) (point-max)))))
            (setq test-case-count (1+ test-case-count))))
        (if (> test-case-count 1)
            (message "                  Finished %d test cases:" test-case-count)))))


;; TODO: tests for weekly, monthly files
;; TODO: tests for (org-journal--display-dates-equalp)
;; TODO: add tests for narrowing with different values for `org-journal-start-on-weekday'
