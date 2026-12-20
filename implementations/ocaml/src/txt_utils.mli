(** A toolkit used by {!val:Compiler_of_doc.txt_of_tr_doc} when compiling raw
    text, for handling headers, text-decoration and line breaks. Relies on
    {{:https://ocaml.org/p/uuseg/15.0.0/doc/uuseg/Uuseg/index.html}Uuseg} for
    utf8-segmentation. *)

(* line breaks *)

val utf_8_length : string -> int

val line_break_gen : string list -> int -> string -> string list
(**

Ideally, if [String.concat " " (String.split_on_char '\n' s)] evaluates to [t],
then [String.concat " " (line_break_gen [ " " ] line_length t)]
should also evaluate to [t].

Test of this property is included in {!val:Test.test_with_nmm_file}.

*)

val line_break : int -> string -> string list
(**

[line_break line_length s] evaluates to
[line_break_gen [ " "; " \u{0332}" ] line_length s]

*)
(* indentation and labels *)

val indent_of_path :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  int

val pos_of_label :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  int

val insert_label :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  string ->
  string

(* title *)

val make_string : int -> string -> string

val lines_of_ts_title_opt :
  Common_utils.t_doc_settings ->
  Doc_types.ts_title option ->
  string list

(* authors *)

val lines_of_ts_authors_opt :
  Common_utils.t_doc_settings ->
  Doc_types.ts_authors option ->
  string list

(* date *)

val lines_of_tu_date_opt :
  Common_utils.t_doc_settings ->
  Doc_types.tu_date option ->
  string list

(* abstract *)

val lines_of_abstract_hdr :
  Common_utils.t_doc_settings ->
  Common_utils.t_doc_class ->
  string list

(* hdr *)

val lines_of_ts_hdr_opt :
  Common_utils.t_doc_settings ->
  Common_utils.t_cref_table ->
  Common_utils.t_nte_table ->
  Common_utils.t_path ->
  Doc_types.ts_hdr option ->
  string list

(* par_hdr *)

val copy_hdr_to_main :
  Common_utils.t_doc_settings ->
  Doc_types.tr_par_std ->
  Doc_types.tr_par_std

(* refs_hdr *)

val lines_of_refs_hdr :
  Common_utils.t_doc_settings ->
  Common_utils.t_doc_class ->
  string list

(* endnotes_hdr *)

val lines_of_endnotes_hdr :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  string list

(* blk_txt *)

val lines_of_ts_blk_txt :
  Common_utils.t_doc_settings ->
  Common_utils.t_cref_table ->
  Common_utils.t_nte_table ->
  Common_utils.t_path ->
  Doc_types.ts_blk_txt ->
  string list

(* dsp_line *)

val lines_of_tr_dsp_line :
  Common_utils.t_doc_settings ->
  Common_utils.t_cref_table ->
  Common_utils.t_nte_table ->
  Common_utils.t_path ->
  Doc_types.tr_dsp_line ->
  string list

(* blk_qtn *)

val lines_of_ts_blk_qtn :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_blk_qtn ->
  string list

(* blk_vrb *)

val lines_of_ts_blk_vrb :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_blk_vrb ->
  string list

(* margin labels *)

val max_length_of_margin_labels : string list -> int
val left_margin_of_margin_labels : string list -> int

(* doc settings *)

val doc_settings_of_options :
  Common_utils.t_doc_settings ->
  int ->
  Common_utils.t_preamble_options ->
  Common_utils.t_txt_options ->
  Common_utils.t_doc_settings
