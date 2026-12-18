#! /usr/bin/env bash

# Ill-formed feature tests: every test/features/ill-formed/X.nmm must fail to
# parse with both parser backends, and each backend must report the line
# pinned in X.lines. A warning is printed when the two backends report lines
# more than max_line_distance lines apart. Test files named exclude-mercury_*,
# exclude-ocaml_* or exclude-all_* are skipped for one or both parser
# backends. See test/README.md.
#
# Usage: test/test-ill-formed.sh [--update]
#
#   --update  write the lines the backends report now to the X.lines files,
#             instead of comparing with them

cd "$(dirname "$0")/.." || exit 2
test_dir=./test/features/ill-formed
max_line_distance=5

update=0
case "${1-}" in
  '')       ;;
  --update) update=1 ;;
  *)
    >&2 echo "usage: $0 [--update]"
    exit 2
    ;;
esac

# reported_line BACKEND FILE
#
# Print the line that BACKEND reports for the ill-formed FILE, or "none" if it
# reports no line. Return 1 if BACKEND parses FILE.
reported_line() {
  local backend="$1"
  local file="$2"
  local stderr_file
  local line=''
  stderr_file="$(mktemp)"
  if ./bin/nmm nmm2xml --parser-backend "$backend" "$file" \
      > /dev/null 2> "$stderr_file"; then
    rm "$stderr_file"
    return 1
  fi
  case "$backend" in
    Mercury)
      # "Parsing failed: the block starting at line N could not be parsed."
      # or, from the lexer, "line N: unsupported character ..."
      line="$(
        grep -oE -m 1 \
          '^(Parsing failed: the block starting at line [0-9]+|line [0-9]+: unsupported character)' \
          "$stderr_file" \
        | grep -oE '[0-9]+' \
        | head -n 1
      )"
      ;;
    OCaml)
      # on failure, the OCaml backend prints the tokens it read as "Line N: ..."
      line="$(
        grep -oE '^Line [0-9]+:' "$stderr_file" | tail -n 1 | grep -oE '[0-9]+'
      )"
      ;;
  esac
  rm "$stderr_file"
  echo "${line:-none}"
}

# pinned_line BACKEND LINES_FILE
#
# Print the line pinned for BACKEND in LINES_FILE, or nothing if there is none.
pinned_line() {
  if [[ -f "$2" ]]; then
    sed -n "s/^$1: //p" "$2" | head -n 1
  fi
}

exit_code=0
shopt -s nullglob
for nmm_file in "$test_dir"/*.nmm; do
  lines_file="${nmm_file%.nmm}.lines"
  name="$(basename "$nmm_file")"
  mercury_line=''
  ocaml_line=''

  for backend in Mercury OCaml; do
    if [[ $backend == Mercury ]]; then
      excluded_prefix=exclude-mercury_
    else
      excluded_prefix=exclude-ocaml_
    fi
    if [[ $name == "$excluded_prefix"* || $name == exclude-all_* ]]; then
      >&2 echo "warning: $nmm_file not tested for the $backend backend"
      continue
    fi

    if ! line="$(reported_line "$backend" "$nmm_file")"; then
      >&2 echo "$nmm_file is ill-formed, but parses with the $backend backend"
      exit_code=1
      continue
    fi
    if [[ $backend == Mercury ]]; then
      mercury_line="$line"
    else
      ocaml_line="$line"
    fi

    if [[ $update -eq 0 ]]; then
      expected_line="$(pinned_line "$backend" "$lines_file")"
      if [[ -z $expected_line ]]; then
        >&2 echo "no line pinned for the $backend backend in $lines_file"
        >&2 echo "  (run test/test-ill-formed.sh --update to pin the reported lines)"
        exit_code=1
      elif [[ $line != "$expected_line" ]]; then
        >&2 echo "for $nmm_file the $backend backend reports line $line,"
        >&2 echo "  but line $expected_line is pinned in $lines_file"
        exit_code=1
      fi
    fi
  done

  # with --update, write the reported lines, keeping the pinned lines of
  # excluded backends
  if [[ $update -eq 1 ]]; then
    new_lines="$(
      echo "Mercury: ${mercury_line:-$(pinned_line Mercury "$lines_file")}"
      echo "OCaml: ${ocaml_line:-$(pinned_line OCaml "$lines_file")}"
    )"
    if [[ ! -f "$lines_file" || "$(cat "$lines_file")" != "$new_lines" ]]; then
      echo "$new_lines" > "$lines_file"
      echo "updated $lines_file"
    fi
  fi

  # warn if the backends report lines far apart
  if [[ $mercury_line =~ ^[0-9]+$ && $ocaml_line =~ ^[0-9]+$ ]]; then
    distance=$(( mercury_line - ocaml_line ))
    distance=${distance#-}
    if [[ $distance -gt $max_line_distance ]]; then
      >&2 echo "warning: for $nmm_file the Mercury backend reports line $mercury_line"
      >&2 echo "  and the OCaml backend line $ocaml_line, $distance lines apart"
    fi
  fi
done

exit $exit_code
