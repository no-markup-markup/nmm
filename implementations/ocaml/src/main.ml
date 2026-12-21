exception Error of string

(* version *)

let version () : string = "17"

(* parsing nmm *)

let parser_env_of_options (options : Common_utils.t_axml_options) : unit =
  let _ : unit =
    Nmm_parser.parser_env.blk_itm_tag_patch <-
      Tags.tag_blk_itm_of_path_opt options.tags
  in
  let _ : unit =
    Nmm_parser.parser_env.c_ref_tag_patch <-
      Tags.c_ref_or_wysiwyg_of_path_opt options.tags
  in
  ()

let doc_of_nmm (options : Common_utils.t_axml_options) (path : string) :
    Doc_types.tr_doc =
  let _ : unit = parser_env_of_options options in
  try
    match path with
    | "-" -> Doc_of_nmm.doc_of_nmm_stdin false
    | _ -> Doc_of_nmm.doc_of_nmm_file false path
  with Doc_of_nmm.Error e ->
    raise (Error (String.concat " " [ path; "->"; "Doc_of_nmm.Error:"; e ]))

(* txt semantics *)

let txt_of_doc (options : Common_utils.t_txt_options) (doc : Doc_types.tr_doc) :
    string =
  try Compiler_of_doc.txt_of_tr_doc options doc
  with Compiler_of_doc.Error e ->
    raise (Error (String.concat " " [ "Compiler_of_doc.Error:"; e ]))

let txt_of_nmm (options : Common_utils.t_txt_options) (path : string) : string =
  let doc : Doc_types.tr_doc =
    doc_of_nmm (Common_utils.axml_options_of_txt_options options) path
  in
  try txt_of_doc options doc
  with Error e -> raise (Error (String.concat " " [ path; "->"; e ]))

(* html semantics *)

let internal_css_of_doc (options : Common_utils.t_html_options)
    (doc : Doc_types.tr_doc) : string =
  let preamble_options : Common_utils.t_preamble_options =
    Common_utils.preamble_options_of_tr_doc doc
  in
  let doc_settings_preamble : Common_utils.t_doc_settings =
    Common_utils.doc_settings_of_preamble_options preamble_options
  in
  let margin_left : string =
    match
      ( Html_utils.margin_left_of_tr_doc doc,
        preamble_options.left_margin,
        options.margin )
    with
    | 0., _, _ -> "0"
    | _, _, Some m | _, Some m, None -> string_of_int m ^ "rem"
    | margin, None, None ->
        String.concat "" [ Printf.sprintf "%.2f" margin; "rem" ]
  in
  let indent : string =
    match options.indent with
    | None -> string_of_int doc_settings_preamble.tab_length ^ "ch"
    | Some n -> string_of_int n ^ "ch"
  in
  String.concat "\n"
    [
      Html_utils.default_css indent margin_left;
      String.concat "\n"
        (List.map Html_utils.internal_css_of_file options.internal_css);
    ]

let html_body_of_doc (options : Common_utils.t_html_options)
    (doc : Doc_types.tr_doc) : string =
  let exml_options : Common_utils.t_exml_options =
    Common_utils.exml_options_of_html_options options
  in
  let exml : Xml.xml = Compiler_of_doc.exml_of_tr_doc exml_options doc in
  let doc_class : Common_utils.t_doc_class = Common_utils.class_of_tr_doc doc in
  Xml_right.to_string_fmt (Html_utils.html_of_exml doc_class exml)

let html_of_doc (options : Common_utils.t_html_options) (doc : Doc_types.tr_doc)
    : string =
  try
    let body : string = html_body_of_doc options doc in
    let title : string =
      match doc.fld_doc_title with
      | None -> String.concat "" [ "<title>"; "untitled"; "</title>" ]
      | Some (Cs_title s) -> String.concat "" [ "<title>"; s; "</title>" ]
    in
    let authors : string =
      match (doc.fld_doc_authors, options.blind) with
      | _, true -> ""
      | None, _ -> ""
      | Some (Cs_authors (author_list : Doc_types.ts_author list)), false ->
          let map (author : Doc_types.ts_author) : string =
            match author with
            | Cs_author s ->
                String.concat ""
                  [ "<meta name=\"author\" content=\""; s; "\">" ]
          in
          String.concat "\n" (List.map map author_list)
    in
    let lang_code : string =
      match options.lang with None -> "en" | Some s -> s
    in
    let lang_attr : string = " lang=\"" ^ lang_code ^ "\"" in
    let internal_css : string =
      String.concat "\n"
        [ "<style>"; internal_css_of_doc options doc; "</style>" ]
    in
    let external_css : string =
      let map (uri : string) : string =
        "<link rel=\"stylesheet\" href=\"" ^ uri ^ "\">"
      in
      String.concat "\n" (List.map map options.external_css)
    in
    String.concat "\n"
      [
        "<!DOCTYPE html>";
        "<html" ^ lang_attr ^ ">";
        "<head>";
        "<meta charset=\"UTF-8\">";
        "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">";
        "<meta name=\"generator\" content=\"nmm-ocaml v." ^ version () ^ "\">";
        title;
        authors;
        internal_css;
        external_css;
        "</head>";
        "<body>";
        body;
        "</body>";
        "</html>";
      ]
  with
  | Common_utils.Error e ->
      raise (Error (String.concat " " [ "Common_utils.Error:"; e ]))
  | Html_utils.Error e ->
      raise (Error (String.concat " " [ "Html_utils.Error:"; e ]))
  | Compiler_of_doc.Error e ->
      raise (Error (String.concat " " [ "Compiler_of_doc.Error:"; e ]))
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ "Xml_right.Error:"; e ]))

let html_of_nmm (options : Common_utils.t_html_options) (path : string) : string
    =
  let doc : Doc_types.tr_doc =
    doc_of_nmm (Common_utils.axml_options_of_html_options options) path
  in
  try html_of_doc options doc
  with Error e -> raise (Error (String.concat " " [ path; "->"; e ]))

let default_css () : string =
  Html_utils.default_css
    (string_of_int (Common_utils.doc_settings_default ()).tab_length ^ "ch")
    "0rem"

let internal_css_of_nmm (options : Common_utils.t_html_options) (path : string)
    : string =
  let axml_options : Common_utils.t_axml_options =
    Common_utils.axml_options_of_html_options options
  in
  let doc : Doc_types.tr_doc = doc_of_nmm axml_options path in
  internal_css_of_doc options doc

let html_body_of_nmm (options : Common_utils.t_html_options) (path : string) :
    string =
  let axml_options : Common_utils.t_axml_options =
    Common_utils.axml_options_of_html_options options
  in
  let doc : Doc_types.tr_doc = doc_of_nmm axml_options path in
  html_body_of_doc options doc

(* axml *)

let doc_of_axml (path : string) : Doc_types.tr_doc =
  try
    let axml : Xml.xml =
      match path with
      | "-" -> Xml_right.parse_stdin false
      | _ -> Xml_right.parse_file false path
    in
    Doc_of_axml.f_tr_doc_of_axml axml
  with
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))
  | Doc_of_axml.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Doc_of_axml.Error:"; e ]))

let axml_of_doc (doc : Doc_types.tr_doc) : string =
  "<?xml version=\"1.0\"?>\n"
  ^ Xml_right.to_string_fmt
      (Axml_of_doc.normalize_axml (Axml_of_doc.axml_of_tr_doc doc))

let axml_of_nmm (options : Common_utils.t_axml_options) (path : string) : string
    =
  axml_of_doc (doc_of_nmm options path)

let txt_of_axml (options : Common_utils.t_txt_options) (path : string) : string
    =
  txt_of_doc options (doc_of_axml path)

let html_of_axml (options : Common_utils.t_html_options) (path : string) :
    string =
  html_of_doc options (doc_of_axml path)

let html_body_of_axml (options : Common_utils.t_html_options) (path : string) :
    string =
  html_body_of_doc options (doc_of_axml path)

let internal_css_of_axml (options : Common_utils.t_html_options) (path : string)
    : string =
  internal_css_of_doc options (doc_of_axml path)

let normalize_axml_file (path : string) : string =
  let axml : Xml.xml =
    match path with
    | "-" -> Xml_right.parse_stdin false
    | _ -> Xml_right.parse_file false path
  in
  "<?xml version=\"1.0\"?>\n"
  ^ Xml_right.to_string_fmt (Axml_of_doc.normalize_axml axml)

(* exml *)

let exml_of_doc (options : Common_utils.t_exml_options) (doc : Doc_types.tr_doc)
    : string =
  "<?xml version=\"1.0\"?>\n"
  ^ Xml_right.to_string_fmt
      (Exml_utils.normalize_exml (Compiler_of_doc.exml_of_tr_doc options doc))

let exml_of_nmm (options : Common_utils.t_exml_options) (path : string) : string
    =
  exml_of_doc options
    (doc_of_nmm (Common_utils.axml_options_of_exml_options options) path)

let exml_of_axml (options : Common_utils.t_exml_options) (path : string) :
    string =
  exml_of_doc options (doc_of_axml path)

(* general xml-validation *)

let check_xml_schema (path : string) : string =
  try
    let dtd : Dtd.dtd = Dtd.parse_file path in
    let _ : Dtd.checked = Dtd.check dtd in
    String.concat " " [ path; "is a well-defined xml-schema" ]
  with
  | Xml_light_errors.Dtd_check_error e ->
      raise
        (Error
           (String.concat " "
              [
                path;
                "->";
                "Xml_light_errors.Dtd_check_error:";
                Dtd.check_error e;
              ]))
  | Xml_light_errors.Dtd_parse_error e ->
      raise
        (Error
           (String.concat " "
              [
                path;
                "->";
                "Xml_light_errors.Dtd_parse_error:";
                Dtd.parse_error e;
              ]))

let validate_xml (path_to_dtd : string) (path_to_xml : string) : string =
  try
    let dtd : Dtd.dtd = Dtd.parse_file path_to_dtd in
    let checked_dtd : Dtd.checked = Dtd.check dtd in
    let xml : Xml.xml =
      match path_to_xml with
      | "-" -> Xml_right.parse_stdin false
      | path -> Xml_right.parse_file false path
    in
    match xml with
    | Xml.Element (entry_point, _, _) ->
        let _ = Dtd.prove checked_dtd entry_point xml in
        String.concat " "
          [
            path_to_xml;
            "is an instance of";
            path_to_dtd;
            "with entry-point";
            entry_point;
          ]
    | _ -> raise (Error (path_to_xml ^ " has no entry_point"))
  with
  | Xml_light_errors.Dtd_parse_error e ->
      raise
        (Error
           (String.concat " "
              [
                path_to_dtd;
                "->";
                "Xml_light_errors.Dtd_parse_error:";
                Dtd.parse_error e;
              ]))
  | Xml_light_errors.Dtd_check_error e ->
      raise
        (Error
           (String.concat " "
              [
                path_to_dtd;
                "->";
                "Xml_light_errors.Dtd_check_error:";
                Dtd.check_error e;
              ]))
  | Xml_light_errors.Dtd_prove_error e ->
      raise
        (Error
           (String.concat " "
              [
                path_to_dtd;
                path_to_xml;
                "->";
                "Xml_light_errors.Dtd_prove_error:";
                Dtd.prove_error e;
              ]))
  | Xml_light_errors.Xml_error e ->
      raise
        (Error
           (String.concat " "
              [ path_to_xml; "->"; "Xml_light_errors.Xml_error:"; Xml.error e ]))
  | Xml_light_errors.File_not_found e ->
      raise
        (Error (String.concat " " [ "Xml_light_errors.File_not_found:"; e ]))
  | Xml_right.Error e ->
      raise
        (Error (String.concat " " [ path_to_xml; "->"; "Xml_right.Error:"; e ]))

(* exml- and axml-validation *)

let exml_schema_string () : string = Exml_utils.exml_schema ()
let axml_schema_string () : string = Axml_of_doc.axml_schema ()

let exml_dtd_checked () : Dtd.checked =
  try Dtd.check (Dtd.parse_string (exml_schema_string ())) with
  | Xml_light_errors.Dtd_check_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_check_error:"; Dtd.check_error e ]))
  | Xml_light_errors.Dtd_parse_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_parse_error:"; Dtd.parse_error e ]))

let validate_exml (exml : Xml.xml) : unit =
  try
    let _ = Dtd.prove (exml_dtd_checked ()) "doc" exml in
    ()
  with Dtd.Prove_error e ->
    raise
      (Error (String.concat " " [ "exml Ddt.prove_error:"; Dtd.prove_error e ]))

let axml_dtd_checked () : Dtd.checked =
  try Dtd.check (Dtd.parse_string (axml_schema_string ())) with
  | Xml_light_errors.Dtd_check_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_check_error:"; Dtd.check_error e ]))
  | Xml_light_errors.Dtd_parse_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_parse_error:"; Dtd.parse_error e ]))

let validate_axml (axml : Xml.xml) : unit =
  try
    let _ = Dtd.prove (axml_dtd_checked ()) "cr_doc" axml in
    ()
  with Dtd.Prove_error e ->
    raise
      (Error (String.concat " " [ "axml Ddt.prove_error:"; Dtd.prove_error e ]))

let validate_exml_file (path : string) : unit =
  let xml : Xml.xml =
    match path with
    | "-" -> Xml_right.parse_stdin false
    | _ -> Xml_right.parse_file false path
  in
  validate_exml xml

let validate_axml_file (path : string) : unit =
  let xml : Xml.xml =
    match path with
    | "-" -> Xml_right.parse_stdin false
    | _ -> Xml_right.parse_file false path
  in
  validate_axml xml

(* nmm_of_nmm *)

let nmm_of_doc (options : Common_utils.t_nmm_options) (doc : Doc_types.tr_doc) :
    string =
  try Compiler_of_doc.nmm_of_tr_doc options doc with
  | Compiler_of_doc.Error e ->
      raise (Error (String.concat " " [ "Compiler_of_doc.Error:"; e ]))
  | Nmm_utils.Error e ->
      raise (Error (String.concat " " [ "Nmm_utils.Error:"; e ]))

let nmm_of_nmm (options : Common_utils.t_nmm_options) (path : string) : string =
  let doc : Doc_types.tr_doc =
    doc_of_nmm (Common_utils.axml_options_of_nmm_options options) path
  in
  try nmm_of_doc options doc
  with Error e -> raise (Error (String.concat " " [ path; "->"; e ]))

let nmm_of_axml (options : Common_utils.t_nmm_options) (path : string) : string
    =
  let doc : Doc_types.tr_doc = doc_of_axml path in
  try nmm_of_doc options doc
  with Error e -> raise (Error (String.concat " " [ path; "->"; e ]))

(* legacy axml *)

let legacy_axml_schema_string () : string = Axml_of_doc.legacy_axml_schema ()

let legacy_axml_dtd_checked () : Dtd.checked =
  try Dtd.check (Dtd.parse_string (legacy_axml_schema_string ())) with
  | Xml_light_errors.Dtd_check_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_check_error:"; Dtd.check_error e ]))
  | Xml_light_errors.Dtd_parse_error e ->
      raise
        (Error
           (String.concat " "
              [ "Xml_light_errors.Dtd_parse_error:"; Dtd.parse_error e ]))

let validate_legacy_axml (axml : Xml.xml) : unit =
  try
    let _ = Dtd.prove (legacy_axml_dtd_checked ()) "cr_doc" axml in
    ()
  with Dtd.Prove_error e ->
    raise
      (Error (String.concat " " [ "axml Ddt.prove_error:"; Dtd.prove_error e ]))

let validate_legacy_axml_file (path : string) : unit =
  try
    let xml : Xml.xml =
      match path with
      | "-" -> Xml_right.parse_stdin false
      | _ -> Xml_right.parse_file false path
    in
    validate_legacy_axml xml
  with Xml_right.Error e ->
    raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))

let doc_of_legacy_axml (path : string) : Doc_types.tr_doc =
  try
    let legacy_axml : Xml.xml =
      match path with
      | "-" -> Xml_right.parse_stdin false
      | _ -> Xml_right.parse_file false path
    in
    let axml : Xml.xml = Axml_of_doc.axml_of_legacy_axml legacy_axml in
    Doc_of_axml.f_tr_doc_of_axml axml
  with
  | Xml_right.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Xml_right.Error:"; e ]))
  | Axml_of_doc.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Axml_of_doc.Error:"; e ]))
  | Doc_of_axml.Error e ->
      raise (Error (String.concat " " [ path; "->"; "Doc_of_axml.Error:"; e ]))

let txt_of_legacy_axml (options : Common_utils.t_txt_options) (path : string) :
    string =
  txt_of_doc options (doc_of_legacy_axml path)

let html_of_legacy_axml (options : Common_utils.t_html_options) (path : string)
    : string =
  html_of_doc options (doc_of_legacy_axml path)

let html_body_of_legacy_axml (options : Common_utils.t_html_options)
    (path : string) : string =
  html_body_of_doc options (doc_of_legacy_axml path)

let internal_css_of_legacy_axml (options : Common_utils.t_html_options)
    (path : string) : string =
  internal_css_of_doc options (doc_of_legacy_axml path)

let exml_of_legacy_axml (options : Common_utils.t_exml_options) (path : string)
    : string =
  exml_of_doc options (doc_of_legacy_axml path)

let legacy_axml_of_doc (doc : Doc_types.tr_doc) : string =
  let axml : Xml.xml = Axml_of_doc.axml_of_tr_doc doc in
  let legacy_axml : Xml.xml = Axml_of_doc.legacy_axml_of_axml axml in
  String.concat "\n"
    [
      "<?xml version=\"1.0\"?>";
      Xml_right.to_string_fmt (Axml_of_doc.normalize_axml legacy_axml);
    ]

let legacy_axml_of_nmm (options : Common_utils.t_axml_options) (path : string) :
    string =
  let doc : Doc_types.tr_doc = doc_of_nmm options path in
  legacy_axml_of_doc doc
