(** A toolkit used by {!val:Compiler_of_doc.nmm_of_tr_doc} for printing
    formatted nmm source-code. *)

exception Error of string

(* indentation and labels *)

val nmm_indent_of_path :
  Common_utils.t_doc_settings -> Common_utils.t_path -> int

val nmm_insert_label :
  Common_utils.t_doc_settings -> Common_utils.t_path -> string -> string

val nmm_pos_of_label : Common_utils.t_doc_settings -> Common_utils.t_path -> int

(* preamble *)

val nmm_lines_of_ts_preamble_opt :
  Common_utils.t_doc_settings -> Doc_types.ts_preamble option -> string list

(* title *)

val nmm_lines_of_ts_title_opt :
  Common_utils.t_doc_settings -> Doc_types.ts_title option -> string list

(* authors *)

val nmm_lines_of_ts_authors_opt :
  Common_utils.t_doc_settings -> Doc_types.ts_authors option -> string list

(* date *)

val nmm_lines_of_tu_date_opt :
  Common_utils.t_doc_settings -> Doc_types.tu_date option -> string list

(* abstract *)

(* hdr *)

val nmm_lines_of_ts_hdr_opt :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_hdr option ->
  string list

(* blk_txt *)

val nmm_lines_of_ts_blk_txt :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_blk_txt ->
  string list

(* dsp_line *)

val nmm_lines_of_tr_dsp_line :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.tr_dsp_line ->
  string list

(* blk_qtn *)

val nmm_lines_of_ts_blk_qtn :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_blk_qtn ->
  string list

(* blk_vrb *)

val nmm_lines_of_ts_blk_vrb :
  Common_utils.t_doc_settings ->
  Common_utils.t_path ->
  Doc_types.ts_blk_vrb ->
  string list

(* options *)

val doc_settings_of_nmm_options :
  Common_utils.t_nmm_options -> Common_utils.t_doc_settings
