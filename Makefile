# SPDX-FileCopyrightText: Copyright (c) 2021-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

.SHELLFLAGS := -e -o pipefail -c
.ONESHELL:
SHELL := bash
.PHONY: all clean test test-missing-depends

all: test

test: test-missing-depends
	docker build . -t latexmk-action
	docker run --rm -v "$$(pwd):/w" -e HOME -e INPUT_BEFORE='echo before > /tmp/before.txt' -e INPUT_CMD='test "$$(cat /tmp/before.txt)" = before' -e INPUT_PACKAGES=xcolor latexmk-action
	docker rmi latexmk-action

test-missing-depends:
	directory="$$(mktemp -d "$(CURDIR)/.depends.XXXXXXXX")"
	trap 'rmdir "$$directory"' EXIT
	! GITHUB_WORKSPACE="$$directory" INPUT_DEPENDS=typo-DEPENDS.txt INPUT_CMD=true \
	  INPUT_BEFORE= INPUT_DEBS= INPUT_DOCUMENT= INPUT_OPTS= INPUT_PACKAGES= INPUT_PATH=. \
	  bash ./entry.sh || { echo 'The action succeeded with a missing dependency file' >&2; exit 1; }

clean:
	rm -f *.dvi *.pdf *.fls *.aux *.fdb_latexmk *.log
