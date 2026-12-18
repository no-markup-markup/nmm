#! /usr/bin/env bash

# Test files in test/features/well-formed/ named exclude-mercury_*,
# exclude-ocaml_* or exclude-all_* are skipped for one or both parser
# backends; see test/README.md.

cd "$(dirname "$0")/.."
exit_code=0
for nmm_file in ./test/features/well-formed/*.nmm; do

    # Mercury backend
    if ! [[ $nmm_file == ./test/features/well-formed/exclude-mercury_* || $nmm_file == ./test/features/well-formed/exclude-all_* ]]; then
      nmm_output_file="$(mktemp)"
      expected_output_file="${nmm_file%.nmm}.txt"
      ./bin/nmm nmm2txt --margin 0 "$nmm_file" > "$nmm_output_file"
      diff --brief "$nmm_output_file" "$expected_output_file" > /dev/null
      if [[ "$?" -ne 0 ]]; then
          >&2 echo "output from"
          >&2 echo "  nmm nmm2txt --margin 0 $nmm_file"
          >&2 echo "differs from expected output in"
          >&2 echo "  $expected_output_file"
          exit_code=1
      fi
      rm "$nmm_output_file"
    else
      >&2 echo "warning: nmm2txt $nmm_file not tested for the Mercury backend"
    fi

    # OCaml backend
    if ! [[ $nmm_file == ./test/features/well-formed/exclude-ocaml_* || $nmm_file == ./test/features/well-formed/exclude-all_* ]]; then
      nmm_output_file="$(mktemp)"
      expected_output_file="${nmm_file%.nmm}.txt"
      ./bin/nmm nmm2txt --parser-backend 'OCaml' --margin 0 "$nmm_file" > "$nmm_output_file"
      diff --brief "$nmm_output_file" "$expected_output_file" > /dev/null
      if [[ "$?" -ne 0 ]]; then
          >&2 echo "output from"
          >&2 echo "  nmm nmm2txt --margin 0 --parser-backend 'OCaml' $nmm_file"
          >&2 echo "differs from expected output in"
          >&2 echo "  $expected_output_file"
          exit_code=1
      fi
      rm "$nmm_output_file"
    else
      >&2 echo "warning: nmm2txt $nmm_file not tested for the OCaml backend"
    fi
done
exit $exit_code
