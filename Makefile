SHELL := bash
.ONESHELL:
.SHELLFLAGS := -eu -o pipefail -O globstar -c
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules

.PHONY: default clean test test-nmm2xml test-nmm2txt test-ill-formed check-flake.lock bin preview-readme

default:
	@echo 'no default target'

clean:
	# remove anything in .gitignore, including directories
	git clean -fdX
	cd specification
	make clean
	cd -
	cd implementations
	make clean
	cd -
	cd bin
	make clean
	cd -

readme:
	cd readme-template
	make
	cd -

preview-readme:
	gh-markdown-preview --markdown-mode

test: check-flake.lock test-nmm2xml test-nmm2txt test-ill-formed
	cd specification
	make test
	cd -
	cd implementations
	make test
	cd -
	nix build

bin:
	cd bin
	make
	cd -

test-nmm2xml: bin
	./test/test-nmm2xml.sh

test-nmm2txt: bin
	./test/test-nmm2txt.sh

test-ill-formed: bin
	./test/test-ill-formed.sh

check-flake.lock:
	auto-follow --check

share: share/bash-completion/completions share/fish/completions share/zsh/site-functions

share/bash-completion/completions:                           \
	implementations/ocaml/scripts/nmm-ocaml-bash-completion.sh \
	bin/nmm
	#
	mkdir -p share/bash-completion/completions
	cp implementations/ocaml/scripts/nmm-ocaml-bash-completion.sh share/bash-completion/completions/nmm-ocaml
	./bin/nmm show-completion bash > share/bash-completion/completions/nmm

share/fish/completions: bin/nmm
	mkdir -p share/fish/completions
	./bin/nmm show-completion fish > share/fish/completions/_nmm

share/zsh/site-functions: bin/nmm
	mkdir -p share/zsh/site-functions
	./bin/nmm show-completion zsh  > share/zsh/site-functions/_nmm
