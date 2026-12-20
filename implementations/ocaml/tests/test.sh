#! /usr/bin/env bash

test_default_css () {
  mkdir -p css_output
  ../bin/nmm-ocaml show-default-css > css_output/default.css
  diff --brief expected_css_output/default.css css_output/default.css
  if [ $? -gt 0 ]; then
    return $?
  else
   rm css_output/default.css
  fi
  rmdir css_output
}


check_xml_schemas () {
  local exit_code=0
  local curr_code=0
  mkdir -p dtd_output
  ../bin/nmm-ocaml show-exml-schema > dtd_output/exml.dtd
  ../bin/nmm-ocaml show-axml-schema > dtd_output/legacy_axml.dtd
  ../bin/nmm-ocaml show-new-axml-schema > dtd_output/axml.dtd
  for file in $(ls dtd_output/*.dtd)
  do
    ../bin/nmm-ocaml check-xml-schema $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]; then
      exit_code=$curr_code
    else
      rm $file
    fi
  done
  rmdir dtd_output
  return $exit_code
}

test_with_nmm () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  for file in $(ls ${input_dir}/*.nmm); do
    ../bin/nmm-ocaml test-with-nmm $@ $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]; then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}


test_with_legacy_axml () {
  local exit_code=0
  local curr_code=0
  local input_dir="expected_legacy_axml_output"
  for file in $(ls ${input_dir}/*.xml)
  do
    ../bin/nmm-ocaml test-with-axml $@ $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

test_with_axml () {
  local exit_code=0
  local curr_code=0
  local input_dir="expected_axml_output"
  for file in $(ls ${input_dir}/*.xml)
  do
    ../bin/nmm-ocaml test-with-new-axml $@ $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

make_txt_output () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="txt_output"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml txt-of-nmm $@ $file &> ${output_dir}/$(basename $file).txt
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

make_html_output () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="html_output"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml html-of-nmm $@ $file &> ${output_dir}/$(basename $file).html
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}


make_axml_output () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="axml_output"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml new-axml-of-nmm $@ $file &> ${output_dir}/$(basename $file).xml
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

make_legacy_axml_output () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="legacy_axml_output"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml axml-of-nmm $@ $file \
      &> ${output_dir}/$(basename $file).xml
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}


show_txt_diff () {
  local exit_code=0
  local curr_code=0
  local output_dir="txt_output"
  local expected_output_dir="expected_txt_output"
  for file in $(ls ${output_dir}/*.txt)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}

show_txt_diff_margin () {
  local exit_code=0
  local curr_code=0
  local output_dir="txt_output_margin"
  local expected_output_dir="expected_txt_output_margin"
  for file in $(ls ${output_dir}/*.txt)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}

show_txt_diff_trim () {
  local exit_code=0
  local curr_code=0
  local output_dir="txt_output_trim"
  local expected_output_dir="expected_txt_output_trim"
  for file in $(ls ${output_dir}/*.txt)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}

show_html_diff () {
  local exit_code=0
  local curr_code=0
  local output_dir="html_output"
  local expected_output_dir="expected_html_output"
  for file in $(ls ${output_dir}/*.html)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}

show_axml_diff () {
  local exit_code=0
  local curr_code=0
  local output_dir="axml_output"
  local expected_output_dir="expected_axml_output"
  for file in $(ls ${output_dir}/*.xml)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}

show_legacy_axml_diff () {
  local exit_code=0
  local curr_code=0
  local output_dir="legacy_axml_output"
  local expected_output_dir="expected_legacy_axml_output"
  for file in $(ls ${output_dir}/*.xml)
  do
    local expected_output_file="${expected_output_dir}/$(basename $file)"
    local output_file="${output_dir}/$(basename $file)"
    diff $expected_output_file $output_file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo $expected_output_file ≠ $output_file 1>&2
    else
      rm -f $output_file
    fi
  done
  rmdir $output_dir
  return $exit_code
}


test_auto_date () {
  local sys_date=$(date +'%Y-%m-%d %H:%M UTC%:::z')
  local doc_date=$(../bin/nmm-ocaml txt-of-nmm nmm_input/date_auto/date_auto.nmm | head -n 1)
  if [ "$doc_date" = "$sys_date" ]
  then
    return 0
  else
    echo "test_auto_date FAILED: document date $doc_date ≠ system date $sys_date" 1>&2
    return 2
  fi
}

test_normalize_legacy_axml () {
  local exit_code=0
  local curr_code=0

  local input_dir="nmm_input"
  local temp_dir_xml_of_nmm=$(mktemp -d)
  local temp_dir_txt_of_xml=$(mktemp -d)
  local temp_dir_txt_of_nmm=$(mktemp -d)

  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml txt-of-nmm $@ $file \
      > $temp_dir_txt_of_nmm/$(basename -s .nmm $file).txt
    ../bin/nmm-ocaml axml-of-nmm $file \
      > $temp_dir_xml_of_nmm/$(basename -s .nmm $file).xml
  done


  for file in $(ls ${temp_dir_xml_of_nmm}/*.xml)
  do
    ../bin/nmm-ocaml txt-of-axml $@ $file \
      > $temp_dir_txt_of_xml/$(basename -s .xml $file).txt
  done

  local output_dir=$temp_dir_txt_of_xml
  local expected_output_dir=$temp_dir_txt_of_nmm

  for file in $(ls ${output_dir}/*.txt)
  do
    diff ${expected_output_dir}/$(basename $file) \
      $output_dir/$(basename $file) > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
      echo "differs from expected output: $file" 1>&2
    fi
  done

  rm -rf $temp_dir_txt_of_nmm
  rm -rf $temp_dir_xml_of_nmm
  rm -rf $temp_dir_txt_of_xml

  return $exit_code
}

make_txt_output_margin () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="txt_output_margin"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml txt-of-nmm $@ $file > ${output_dir}/$(basename $file).txt
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

make_txt_output_trim () {
  local exit_code=0
  local curr_code=0
  local input_dir="nmm_input"
  local output_dir="txt_output_trim"
  mkdir -p $output_dir
  for file in $(ls ${input_dir}/*.nmm)
  do
    ../bin/nmm-ocaml txt-of-nmm $@ $file > ${output_dir}/$(basename $file).txt
    curr_code=$?
    if [ $curr_code -gt 0 ]
    then
      exit_code=$curr_code
    fi
  done
  return $exit_code
}

test_nmm_of_nmm () {
  local exit_code=0
  local curr_code=0

  local input_dir="nmm_input"
  local expected_output_dir="expected_html_output"
  local output_dir_nmm="nmm_output"
  local output_dir="html-of-nmm_output"
  mkdir -p $output_dir $output_dir_nmm

  for file in $(ls $input_dir/*.nmm); do
    ../bin/nmm-ocaml nmm-of-nmm --quiet $file \
      &> $output_dir_nmm/$(basename $file)
    ../bin/nmm-ocaml html-of-nmm --quiet --allow-custom-numbering \
      $output_dir_nmm/$(basename $file) \
      &> $output_dir/$(basename $file).html
  done


  for file in $(ls $output_dir/*.html); do
    diff $expected_output_dir/$(basename $file) $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]; then
      exit_code=$curr_code
      echo $expected_output_dir/$(basename $file) ≠ $file 1>&2
    else
      rm $file $output_dir_nmm/$(basename -s .html $file)
    fi
  done

  rmdir $output_dir $output_dir_nmm
  return $exit_code
}

test_nmm_of_nmm_monotonicity () {
  local exit_code=0
  local curr_code=0

  local input_dir="nmm_input"
  local expected_output_dir="nmm_output_monotonicity"
  local output_dir="nmm-of-nmm_output_monotonicity"
  mkdir -p $expected_output_dir $output_dir

  for file in $(ls $input_dir/*.nmm); do
    ../bin/nmm-ocaml nmm-of-nmm --quiet $file \
      &> $expected_output_dir/$(basename $file)
  done

  for file in $(ls $expected_output_dir/*.nmm); do
    ../bin/nmm-ocaml nmm-of-nmm --quiet $file \
      &> $output_dir/$(basename $file)
  done

  for file in $(ls $output_dir/*.nmm); do
    diff $expected_output_dir/$(basename $file) $file > /dev/null
    curr_code=$?
    if [ $curr_code -gt 0 ]; then
      exit_code=$curr_code
      echo $expected_output_dir/$(basename $file) ≠ $file 1>&2
    else
      rm $file $expected_output_dir/$(basename $file)
    fi
  done

  rmdir $expected_output_dir $output_dir
  return $exit_code
}


make_tests () {
  local exit_code=0
  local curr_code=0

  check_xml_schemas
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_default_css
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_with_nmm --quiet
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_with_axml --quiet
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_with_legacy_axml --quiet
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_txt_output --quiet --allow-custom-numbering
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_html_output --quiet --allow-custom-numbering
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_axml_output --tags tags/tags.tsv
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_legacy_axml_output --tags tags/tags.tsv
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_txt_diff
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_html_diff
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_axml_diff
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_legacy_axml_diff
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_auto_date
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_normalize_legacy_axml --quiet
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_txt_output_margin --quiet --allow-custom-numbering --margin 10
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_txt_diff_margin
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  make_txt_output_trim --quiet --trim
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  show_txt_diff_trim
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi


  test_nmm_of_nmm
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi

  test_nmm_of_nmm_monotonicity
  curr_code=$?
  if [ $curr_code -gt 0 ]
  then
    exit_code=$curr_code
  fi


  if [ $exit_code -gt 0 ]
  then
    printf '\e[1;31m%-6s\e[m\n' "*** nmm-ocaml: Some tests FAILED ***"
  else
    printf '\e[1;32m%-6s\e[m\n' "*** nmm-ocaml: All tests PASSED ***"
  fi

  return $exit_code
}

if [ "$1" = "verbose" ]; then
  make_tests
else
  make_tests 2> /dev/null
  if [ $? -gt 0 ]; then
    echo "run 'make test-verbose' for more info"
  fi
fi
