(** For translating parsed nmm source-code (an abstract syntax tree in the
    format specified by {!module:Doc_types}) to an abstract syntax tree in the
    XML-format specified by {{:specs/axml.dtd.txt}axml.dtd}. *)

val axml_of_tr_doc : Doc_types.tr_doc -> Xml.xml
(** [axml_of_tr_doc doc] evaluates to an object of the
    {{:https://github.com/ncannasse/xml-light}Xml-light} type [Xml.xml] that is
    also an instance of the xml-schema {{:specs/axml.dtd.txt}axml.dtd}.

    Ideally, if [axml] is an object of the
    {{:https://github.com/ncannasse/xml-light}Xml-light} type [Xml.xml] that is
    also an instance of {{:specs/axml.dtd.txt}axml.dtd}, then
    [axml_of_tr_doc (]{!val:Doc_of_axml.f_tr_doc_of_axml}[ axml)] should
    evaluate to [axml].

    Test of this property is included in {!val:Test.test_with_nmm_file},
    {!val:Test.test_with_axml_file}, and {!val:Test.test_with_legacy_axml_file}.
*)
val normalize_legacy_axml : Xml.xml -> Xml.xml
(** Unites adjacent elements with tag [cu_txt_unit_wysiwyg]. *)

val axml_schema : unit -> string
(** [axml_schema ()] evaluates to a string representing
    {{:specs/axml.dtd.txt}axml.dtd}. *)
(* legacy axml *)


exception Error of string

val legacy_axml_of_axml : Xml.xml -> Xml.xml

val axml_of_legacy_axml : Xml.xml -> Xml.xml

val legacy_axml_schema : unit -> string
(** [legacy_axml_schema ()] evaluates to a string representing
    {{:specs/legacy_axml.dtd.txt}legacy_axml.dtd}.
*)
