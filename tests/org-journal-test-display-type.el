;;; org-journal-test-display-type.el --- Test file for org-journal -*- lexical-binding: t; -*-

;; Copyright 2026 Andrew Bennett

;; Author: Andrew Bennett

;; URL: http://github.com/bastibe/org-journal
;; Version: 1.0
;; Package-Requires: ((emacs "26.1"))

;; Redistribution and use in source and binary forms, with or without
;; modification, are permitted provided that the following conditions are met:
;;
;; 1. Redistributions of source code must retain the above copyright notice,
;; this list of conditions and the following disclaimer.
;;
;; 2. Redistributions in binary form must reproduce the above copyright notice,
;; this list of conditions and the following disclaimer in the documentation
;; and/or other materials provided with the distribution.
;;
;; 3. Neither the name of the copyright holder nor the names of its contributors
;; may be used to endorse or promote products derived from this software without
;; specific prior written permission.
;;
;; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
;; AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
;; IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
;; ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
;; LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
;; CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
;; SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
;; INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
;; CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
;; ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
;; POSSIBILITY OF SUCH DAMAGE.

;;; Commentary:

;; Unit tests for display-type functionality in org-journal.

;; This file should be required by org-journal-display-test.el, which
;; provides `org-journal-test-macro', `org-journal-dir-test',
;; `org-journal-test--debug' and `org-journal-test--expect'.

;;; Code:


;;; Unit Tests start here
(ert-deftest org-journal-test-display-type--display-dates-equalp ()
  "Test internal function for proper behavior.

\"daily\" tests that the input day, month and year are exactly the same.
Show that, including that invalid days that might be equivalent still
return nil.

\"weekly\" is interesting because the date must be converted and is also
affected by `org-journal-start-on-weekday', so some simple tests are
performed here but more-exhaustive testing needs its own function.

\"monthly\" tests that the input month and year are exactly the same.
 Show that, including that the day value is always ignored.

\"yearly\" simply tests that the year is the same. Show that, including
that other values are always ignored."
  (org-journal-test-macro
      (let ((test-case-count 0)
            (org-journal-start-on-weekday 1)
            (org-journal-test--debug-state nil) ;; set to t for failure hints
            ;;       name type    day1         day2        expected
            (tests '(
                     ;; daily tests
                     (d1 daily   ( 5  7 2026) ( 5  7 2026) t)
                     (d2 daily   ( 2 30 2026) ( 2 30 2026) t)
                     (d3 daily   ( 2 28 2026) ( 2 29 2026) nil)
                     (d4 daily   ( 5  7 2026) ( 5  8 2026) nil)
                     (d5 daily   ( 5  7 2026) ( 5  7 2025) nil)
                     (d6 daily   ( 3 32 2026) ( 4  1 2026) nil)
                     ;; weekly tests
                     (w1 weekly  ( 5  7 2026) ( 5  7 2026) t)
                     (w2 weekly  ( 5  7 2026) ( 5  4 2026) t)
                     (w3 weekly  ( 5  7 2026) ( 5  3 2026) nil)
                     (w4 weekly  ( 5  7 2026) ( 5 11 2026) nil)
                     (w5 weekly  ( 5  7 2026) ( 5 10 2026) t)
                     (w6 weekly  ( 5  7 2026) ( 5  7 2025) nil)
                     (w7 weekly  ( 5  4 2026) ( 5 10 2026) t)
                     ;; monthly tests
                     (m1 monthly ( 5  1 2026) ( 5 31 2026) t)
                     (m2 monthly ( 5 -1 2026) ( 5 99 2026) t)
                     (m3 monthly ( 5  7 2026) ( 6  7 2026) nil)
                     (m4 monthly ( 5  7 2026) ( 5  7 2025) nil)
                     (m5 monthly ( 5  7 2026) ( 4  7 2026) nil)
                     (m6 monthly ( 5 32 2026) ( 6  1 2026) nil)
                     ;; yearly tests
                     (y1 yearly  ( 1  1 2026) (12 31 2026) t)
                     (y2 yearly  (12 32 2025) ( 1  1 2026) nil)
                     (y3 yearly  ( 5  7 2026) ( 5  7 2025) nil)
                     (y4 yearly  ( 5  7 2026) ( 5  7 2026) t)
                     (y5 yearly  (12 31 2025) ( 1  0 2026) nil)
                     ;; invalid display-types
                     (n1 nil     ( 5  7 2026) ( 5  7 2026) nil)
                     (n2 t       ( 5  7 2026) ( 5  7 2026) nil)
                     (n3 other   ( 5  7 2026) ( 5  7 2026) nil))))
        (dolist (tc tests)
          (org-journal-test--debug (format "Starting test %s:" (nth 0 tc)))
          (let ((org-journal-display-type (nth 1 tc))
                ret1 ret2)
            ;; try both orders (shouldn't matter, but easy to check)
            (setq ret1 (org-journal--display-dates-equalp (nth 2 tc) (nth 3 tc)))
            (setq ret2 (org-journal--display-dates-equalp (nth 3 tc) (nth 2 tc)))
            (should (equal (nth 4 tc) ret1))
            (should (equal (nth 4 tc) ret2)))
          (setq test-case-count (1+ test-case-count)))
        (if (> test-case-count 1)
            (message "                  Finished %d test cases:" test-case-count)))))


(ert-deftest org-journal-test-display-type--display-dates-equalp--weekly ()
  "REVISIT: need to create this.

\"weekly\" is interesting: not just because day, month and year
must be mapped onto a week but also because the start day of the week is
variable, as set by `org-journal-start-on-weekday'. So create tests
using this sample calendar, testing for all the allowed start days
1-7 (others would be accepted but are converted using `(% 7)' so we
don't need to exhaustively test all possible values):

       May 2026
 Su Mo Tu We Th Fr Sa
                 1  2
  3  4  5  6  7  8  9
 10 11 12 13 14 15 16
 17 18 19 20 21 22 23
 24 25 26 27 28 29 30
 31"
  t)

(ert-deftest org-journal-test-display-type--display-dates-equalp--invalid-weekday ()
  "Special test with invalid values.

Tries to force errors in:
- convert input day to a calendar date.
- mod of `org-journal-start-on-weekday."
  (let ((org-journal-start-on-weekday nil)
        (org-journal-display-type 'weekly)
        (day '(5 7 2026))
        (org-journal-start-on-weekday 1)
        (test-case-count 0)
        (org-journal-test--debug-state nil) ;; set to t for failure hints
        (tests-day '(nil
                     "string"
                     (lambda () (interactive) t)
                     0
                     1
                     (current-time)))
        (tests-display-type '(nil
                              "string"
                              (lambda () (interactive) t)
                              (current-time))))
    (dolist (tc tests-day)
      (org-journal-test--debug (format "Starting test for day %s:" tc))
      (should-error (org-journal--display-dates-equalp tc tc))
      (should-error (org-journal--display-dates-equalp tc day))
      (setq test-case-count (1+ test-case-count)))
    (dolist (tc tests-display-type)
      (org-journal-test--debug (format "Starting test for start-on-weekday %s:" tc))
      (setq org-journal-start-on-weekday tc)
      (should-error (org-journal--display-dates-equalp day day))
      (setq test-case-count (1+ test-case-count)))
    (if (> test-case-count 1)
        (message "                  Finished %d test cases:" test-case-count))))


(ert-deftest org-journal-test-display-type--yearly-file ()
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
Empty test cases are covered by other functions."
  (org-journal-test-macro
      (let ((org-journal-file-type 'yearly)
            (org-journal-file-format "%Y")
            org-journal-display-type
            (test-case-count 0)
            (org-journal-test--debug-state nil) ;; set to t for failure hints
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
          (org-journal-test--debug (format "Starting test %s:" (nth 0 tc)))
          (when (nth 1 tc) ;; skip a test case by putting nil 2nd

            ;; go to start point
            (org-journal-read-or-display-entry (org-journal--calendar-date->time (nth 2 tc)))
            (org-end-of-meta-data)
            (should (= (nth 3 tc) (point))) ;; safety check: is test case written properly

            (let ((org-journal-display-type (nth 1 tc))
                  (org-journal-test--expect-count 0)
                  (org-journal-test--expect-msg ""))
              (cl-letf (((symbol-function 'message) 'org-journal-test--expect))
                (pcase (nth 4 tc)
                  ('prev (when (> (nth 5 tc) 0)
                           (setq org-journal-test--expect-msg
                                 "No journal display unit before this one"))
                         (org-journal-previous-display-type 1))
                  ('prev2 (when (> (nth 5 tc) 0)
                            (setq org-journal-test--expect-msg
                                  "No journal display unit before this one"))
                          (org-journal-previous-display-type 2))
                  ('next (when (> (nth 5 tc) 0)
                           (setq org-journal-test--expect-msg
                                 "No journal display unit after this one"))
                         (org-journal-next-display-type 1))
                  ('next2 (when (> (nth 5 tc) 0)
                           (setq org-journal-test--expect-msg
                                 "No journal display unit after this one"))
                          (org-journal-next-display-type 2))
                  ('narr (org-journal--narrow-to-display-selection))
                  (_ (should nil))) ;; test case is incorrect
                (should (= (nth 5 tc) org-journal-test--expect-count))
                (should (= (nth 6 tc) (point)))
                (should (= (nth 7 tc) (point-min)))
                (should (= (nth 8 tc) (point-max)))))
            (setq test-case-count (1+ test-case-count))))
        (if (> test-case-count 1)
            (message "                  Finished %d test cases:" test-case-count)))))


(ert-deftest org-journal-test-display-type--monthly-file ()
  "REVISIT: Create these tests.
Use the table in `org-journal-test-display-type--yearly-file'."
  t)


(ert-deftest org-journal-test-display-type--weekly-file ()
  "REVISIT: Create these tests.
Use the table in `org-journal-test-display-type--yearly-file'."
  t)


(ert-deftest org-journal-test-display-type--single-entry ()
  "Provide the test cases listed below.

|------------------------+------+-------+------+-------+------+-------|
| display-type---------> | day  | day   | day  | week  | week | month |
| file-type------------> | week | month | year | month | year | year  |
|              TEST CASE |      |       |      |       |      |       |
|------------------------+------+-------+------+-------+------+-------|
|        MOVING BACKWARD |      |       |      |       |      |       |
|------------------------+------+-------+------+-------+------+-------|
|         MOVING FORWARD |      |       |      |       |      |       |
|------------------------+------+-------+------+-------+------+-------|
|        REFRESH DISPLAY |      |       |      |       |      |       |
| in the middle          |      |       |      |       |      |       |
| already at first       |      |       |      |       |      |       |
| already at last        |      |       |      |       |      |       |
| at first AND last      | dwr4 | dmr4  | dyr4 | wmr4  | wyr4 | myr4  |
| into previous file     |  n/a |  n/a  |  n/a |       |      |  n/a  |
| into next file         |  n/a |  n/a  |  n/a |       |      |  n/a  |
|------------------------+------+-------+------+-------+------+-------|
Empty test cases are covered by other functions."
  (org-journal-test-macro
      (let (buffer
            (org-journal-file-format "single%Y%m%d")
            org-journal-file-type
            org-journal-display-type
            (test-case-count 0)
            (org-journal-test--debug-state nil) ;; set to t for failure hints
            ;;cases:  id   run disp    file
            (tests '(
                     (dyr4     daily   yearly)
                     (dwr4     daily   weekly) ;; REVISIT: if this test case is first, things fail: why??
                     (dmr4     daily   monthly)
                     (wmr4     weekly  monthly)
                     (wyr4     weekly  yearly)
                     (myr4     monthly yearly))))
        ;; Copy test files to temporary directory -- doesn't need to
        ;; be within loop because no tests modify any of them.
        (copy-directory
         (directory-file-name "tests/journals/display")
         (file-name-as-directory org-journal-dir-test) nil nil t)

        ;;(message "files are %s" (directory-files org-journal-dir-test))
        ;;(message "entries are %s" (org-journal--list-dates))
        ;; REVISIT: fix this test
;;         (dolist (tc tests) ;; run each test case in sequence
;;           (org-journal-test--debug (format "Starting test %s:" (nth 0 tc)))
            
;;           (when (nth 1 tc) ;; skip a test case by putting nil 2nd
;;             (let ((org-journal-file-type (nth 2 tc))
;;                   (org-journal-display-type (nth 1 tc)))
;;               (message "trying %s from %s" (org-journal--get-entry-path (org-journal--calendar-date->time '(1 1 2024)))
;;                        (org-journal--calendar-date->time '(1 1 2024)))
;;               (message "trying %s from %s" (org-journal--get-entry-path (date-to-time "2024-01-01"))
;;                        (date-to-time "2024-01-01T19:37:00-0700"))

;; ;;(let ((org-journal-file-type 'weekly)) (org-journal--convert-time-to-file-type-time '(1 1 2024)))
;; ;;(mapcar 'string-to-number (split-string (format-time-string "1 1 %Y" (date-to-time "2024-01-01")) " "))
              
;;               ;;(org-journal-read-or-display-entry (org-journal--calendar-date->time '(1 1 2024)))
;;               (org-journal-read-or-display-entry (date-to-time "2024-01-01"))
;;               (message "buf is %s (from %s)" (current-buffer) (buffer-list))
;;               (widen)
;;               (org-end-of-meta-data)
;;               (message "look at buffer: %s" (buffer-string))
;;               (should (= 113 (point))) ;; safety check

;;               (org-journal--narrow-to-display-selection)
;;               (should (= 113 (point)))
;;               (should (= 53 (point-min)))
;;               (should (= 163 (point-max))))
;;             (setq test-case-count (1+ test-case-count))))
        (if (> test-case-count 1)
            (message "                  Finished %d test cases:" test-case-count)))))


(provide 'org-journal-test-display-type)

;;; org-journal-test-display-type.el ends here
