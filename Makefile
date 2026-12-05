EMACS = emacs
EASK = eask
BATCH = $(EMACS) -Q -batch -L .

export LC_ALL=C

all: clean compile gen-autoloads test

# Forcefully remove files ignored by Git.
clean:
	git clean -Xf

compile:
	$(EASK) compile

gen-autoloads:
	$(EASK) generate autoloads

test:
	$(EASK) test ert ./tests/*.el

cli-test:
	$(BATCH) --directory=tests --load=org-journal-test \
		--eval='(setq ert-batch-backtrace-right-margin 170)' \
		--eval='(ert-run-tests-batch-and-exit)'
