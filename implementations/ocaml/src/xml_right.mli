(** For parsing XML-files containing parsed nmm source-code (abstract syntax
    trees in the format specified by {{:specs/axml.dtd.txt}axml.dtd}), and for
    printing compiled nmm-documents in XML- or HTML-format to file. *)

exception Error of string

val parse_file : bool -> string -> Xml.xml
(** [parse_file true "path/to/file"] reads from path/to/file (if such a file
    exists), prints read tokens to [stderr], and returns (if succesful) an
    object of the {{:https://github.com/ncannasse/xml-light}Xml-light} type
    [Xml.xml]. Raises [Error "cannot read from path/to/file: No such file"] if
    no file exists, and [Error "parsing failed"] on parsing failure.

    [parse_file false "path/to/file"] reads from path/to/file (if such a file
    exists), and returns (if succesful) an object of the
    {{:https://github.com/ncannasse/xml-light}Xml-light} type [Xml.xml]. Raises
    [Error "cannot read from path/to/file: No such file"] if no file exists, and
    evaluates to [parse_file true "path/to/file"] on parsing failure. *)

val parse_string : bool -> string -> Xml.xml
(** Same as [parse_file], except that it reads from the provided string. *)

val parse_stdin : bool -> Xml.xml
(** Same as [parse_file], except that it reads from [stdin]. *)

val to_string : Xml.xml -> string
(** [to_string xml] evaluates to a string containing an xml-document
    representing [xml], with no white-space between elements. *)

val to_string_fmt : Xml.xml -> string
(** [to_string_fmt xml] evaluates to a string containing an xml-document
    representing [xml], with elements separated by line feeds. *)

(** Ideally, if [xml] is an object of type [Xml.xml], both
    [parse_string print_tokens (to_string xml)] and
    [parse_string print_tokens (to_string_fmt xml)] should evaluate to [xml].

    Test of this property is included in {!val:Test.test_with_nmm_file},
    {!val:Test.test_with_axml_file}, and {!val:Test.test_with_legacy_axml_file}.
*)

(** {2 PCDATA} *)

val pcdata_of_string : string -> string
(** Replaces forbidden pcdata-characters (["&" "<" ">" "\'" "\""]) in a string
    with subsitutes (["&amp;" "&lt;" "&gt;" "&apos;" "&quot;"]). *)

val string_of_pcdata : string -> string
(** Replaces substitutes in a string with forbidden pcdata-characters. *)

(** {2 For debugging purposes} *)

val diff_of_xmls : Xml.xml -> Xml.xml -> (Xml.xml option * Xml.xml option) list
val xml_diff : Xml.xml -> Xml.xml -> string
val xml_diff_of_files : string -> string -> string
