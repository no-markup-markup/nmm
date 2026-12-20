exception Error of string

let xml_right_test (format : string) (xml : Xml.xml) : unit =
  let xml_string : string = Xml_right.to_string xml in
  let xml_of_string : Xml.xml = Xml_right.parse_string false xml_string in
  match xml = xml_of_string with
  | true -> ()
  | false ->
      raise
        (Error
           (String.concat " "
              [
                format;
                "!= Xml_right.parse_string (Xml_right.to_string";
                format;
                ")";
              ]))

let xml_right_test_fmt (format : string) (xml : Xml.xml) : unit =
  let xml_string : string = Xml_right.to_string_fmt xml in
  let xml_of_string : Xml.xml = Xml_right.parse_string false xml_string in
  match xml = xml_of_string with
  | true -> ()
  | false ->
      raise
        (Error
           (String.concat " "
              [
                format;
                "!= Xml_right.parse_string (Xml_right.to_string_fmt";
                format;
                ")";
              ]))

let test_line_break_with_file (width : int) (path : string) : unit =
  let s =
    String.concat " " (String.split_on_char '\n' (IO.string_of_file path))
  in
  let lines : string list = Txt_utils.line_break_gen [ " " ] width s in
  match String.concat " " lines = s with
  | true -> ()
  | false ->
      raise (Error (String.concat " " [ path; "->"; "line_break test failed" ]))

let test_with_nmm_file (options : Common_utils.t_exml_options) (path : string) :
    unit =
  try
    let doc : Doc_types.tr_doc =
      Main.doc_of_nmm (Common_utils.axml_options_of_exml_options options) path
    in
    let axml : Xml.xml = Axml_of_doc.axml_of_tr_doc doc in
    let doc_of_axml : Doc_types.tr_doc = Doc_of_axml.f_tr_doc_of_axml axml in
    let exml : Xml.xml = Compiler_of_doc.exml_of_tr_doc options doc in
    let _ : unit =
      match doc_of_axml = doc with
      | true -> ()
      | false -> raise (Error "doc_of_axml (axml_of_doc doc) != doc")
    in
    let _ : unit = xml_right_test "axml" axml in
    let _ : unit = xml_right_test "exml" exml in
    let _ : unit = xml_right_test_fmt "axml" axml in
    let _ : unit = xml_right_test_fmt "exml" exml in
    let _ : unit = Main.validate_axml axml in
    let _ : unit = Main.validate_exml exml in
    let _ : unit = test_line_break_with_file 80 path in
    print_endline (path ^ " -> All tests PASSED")
  with
  | Error e -> raise (Error (String.concat " " [ path; "->"; "Error:"; e ]))
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))
  | Main.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Main.Error:"; e ]))
  | Compiler_of_doc.Error e ->
      raise
        (Error (String.concat " " [ path; "->"; "Compiler_of_doc.Error:"; e ]))
  | Doc_of_axml.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Doc_of_axml.Error:"; e ]))

let test_with_axml_file (options : Common_utils.t_exml_options) (path : string)
    : unit =
  try
    let axml : Xml.xml = Xml_right.parse_file false path in
    let doc : Doc_types.tr_doc = Doc_of_axml.f_tr_doc_of_axml axml in
    let axml_of_doc : Xml.xml = Axml_of_doc.axml_of_tr_doc doc in
    let exml : Xml.xml = Compiler_of_doc.exml_of_tr_doc options doc in
    let _ : unit =
      match axml_of_doc = axml with
      | true -> ()
      | false -> raise (Error "axml_of_doc (doc_of_axml axml) != axml")
    in
    let _ : unit = xml_right_test "axml" axml in
    let _ : unit = xml_right_test "exml" exml in
    let _ : unit = xml_right_test_fmt "axml" axml in
    let _ : unit = xml_right_test_fmt "exml" exml in
    let _ : unit = Main.validate_axml axml in
    let _ : unit = Main.validate_exml exml in
    print_endline (path ^ " -> All tests PASSED")
  with
  | Error e -> raise (Error (String.concat " " [ path; "->"; "Error:"; e ]))
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))
  | Main.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Main.Error:"; e ]))
  | Compiler_of_doc.Error e ->
      raise
        (Error (String.concat " " [ path; "->"; "Compiler_of_doc.Error:"; e ]))
  | Doc_of_axml.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Doc_of_axml.Error:"; e ]))

let test_with_legacy_axml_file (options : Common_utils.t_exml_options)
    (path : string) : unit =
  try
    let legacy_axml : Xml.xml = Xml_right.parse_file false path in
    let axml : Xml.xml = Axml_of_doc.axml_of_legacy_axml legacy_axml in
    let doc : Doc_types.tr_doc = Doc_of_axml.f_tr_doc_of_axml axml in
    let axml_of_doc : Xml.xml = Axml_of_doc.axml_of_tr_doc doc in
    let legacy_axml_of_doc : Xml.xml =
      Axml_of_doc.legacy_axml_of_axml axml_of_doc
    in
    let exml : Xml.xml = Compiler_of_doc.exml_of_tr_doc options doc in
    let _ : unit =
      match legacy_axml_of_doc = legacy_axml with
      | true -> ()
      | false ->
          raise
            (Error
               "legacy_axml_of_doc (doc_of_legacy_axml legacy_axml) != legacy_axml")
    in
    let _ : unit = xml_right_test "axml" legacy_axml in
    let _ : unit = xml_right_test "exml" exml in
    let _ : unit = xml_right_test_fmt "axml" legacy_axml in
    let _ : unit = xml_right_test_fmt "exml" exml in
    let _ : unit = Main.validate_legacy_axml legacy_axml in
    let _ : unit = Main.validate_exml exml in
    print_endline (path ^ " -> All tests PASSED")
  with
  | Error e -> raise (Error (String.concat " " [ path; "->"; "Error:"; e ]))
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))
  | Main.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Main.Error:"; e ]))
  | Compiler_of_doc.Error e ->
      raise
        (Error (String.concat " " [ path; "->"; "Compiler_of_doc.Error:"; e ]))
  | Doc_of_axml.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Doc_of_axml.Error:"; e ]))
