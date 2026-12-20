(** For testing various properties of {!module:Xml_right},
    {!module:Axml_of_doc}, {!module:Doc_of_axml}, and
    {!val:Txt_utils.line_break_gen}
*)

exception Error of string

val test_with_axml_file : Common_utils.t_exml_options -> string -> unit
val test_with_legacy_axml_file : Common_utils.t_exml_options -> string -> unit

val test_with_nmm_file : Common_utils.t_exml_options -> string -> unit

