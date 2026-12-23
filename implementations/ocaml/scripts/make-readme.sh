#!/usr/bin/bash

echo \
'# nmm-ocaml

An implementation of [the no-markup-markup markup language](https://github.com/no-markup-markup/nmm) in OCaml.
Primarily for parsing nmm source-code and compiling it to raw text and HTML.
Can also parse, produce and validate an XML-representation of parsed nmm source-code
(in the format specified by [axml.dtd](https://ericjohannesson.github.io/nmm-ocaml/specs/axml.dtd.txt)),
and an XML-representation of a compiled nmm-document with resolved cross-references and labels
(in the format specified by [exml.dtd](https://ericjohannesson.github.io/nmm-ocaml/specs/exml.dtd.txt)),
respectively.

The nmm-parser is generated with [Sedlex](https://github.com/ocaml-community/sedlex)
and [ocamlyacc](https://ocaml.org/manual/5.4/lexyacc.html),
and the XML-validation relies on [Xml-light](https://github.com/ncannasse/xml-light).

## Command-line interface

```' > README.md

bin/nmm-ocaml >> README.md

echo \
'```

## Install pre-built binary on debian-based linux with apt

Pre-built binaries for amd64 and arm64 are available at the following repository: https://ericjohannesson.github.io/apt-repo/

Add the repository, and run
```bash
sudo apt install nmm-ocaml
```


## Build and install from source

Clone this repository. In the root directory of the clone, you can either proceed with opam or nix:

### with opam

To install the opam package manager, see https://opam.ocaml.org/

(On debian-based linux with apt, it is sufficient to run `sudo apt install opam`, although you probably will not get the latest version)

To install the opam-dependencies, run
```bash
opam install ocaml ocamlfind sedlex uuseg xml-light
```

To make sure that everything works properly, run
```bash
make test
```

Alternatively, to install nmm-ocaml as a local opam package, simply run
```bash
opam install .
```
This will automatically install the opam-dependencies, and build the executable at `~/.opam/<your-opam-switch>/bin/nmm-ocaml`.

### with nix

To install the nix package manager, see https://nixos.org/

#### without experimental features

To open a nix-shell with the required packages, run
```bash
nix-shell
```

In that shell, to make sure that everything works properly, run
```bash
make test
```

To build and add the executable to your nix profile, run
```bash
nix-env --install --file .
```

#### with experimental features (flakes and nix-commands)

To open a nix-shell with the required packages, run
```bash
nix develop
```

In that shell, to make sure that everything works properly, run
```bash
make test
```

To build and add the executable to your nix profile, run
```bash
nix profile add .
```

## Documentation

Documentation for the opam package can be found at https://ericjohannesson.github.io/nmm-ocaml
' >> README.md
