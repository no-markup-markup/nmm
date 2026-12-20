(** An abstract syntax tree specification for parsed nmm source-code. *)

(* doc *)

type tr_doc = {
  fld_doc_preamble : ts_preamble option;
  fld_doc_title : ts_title option;
  fld_doc_authors : ts_authors option;
  fld_doc_date : tu_date option;
  fld_doc_abstract : ts_abstract option;
  fld_doc_main : tu_doc_main;
  fld_doc_refs : ts_refs option;
}

(* preamble *)
and ts_preamble = Cs_preamble of ts_preamble_lines
and ts_preamble_lines = Cs_preamble_lines of ts_preamble_line list
and ts_preamble_line = Cs_preamble_line of string

(* title *)
and ts_title = Cs_title of string

(* authors *)
and ts_authors = Cs_authors of ts_author list
and ts_author = Cs_author of string

(* date *)
and tu_date = Cu_date_auto of ts_date_auto | Cu_date_custom of ts_date_custom
and ts_date_auto = Cs_date_auto
and ts_date_custom = Cs_date_custom of string

(* abstract *)
and ts_abstract = Cs_abstract of ts_blks

(* doc_main *)
and tu_doc_main =
  | Cu_doc_main_chs of ts_chs
  | Cu_doc_main_secs of ts_secs
  | Cu_doc_main_pars of ts_pars
  | Cu_doc_main_blks of ts_blks

(* refs *)
and ts_refs = Cs_refs of ts_blks

(* chs *)
and ts_chs = Cs_chs of tr_ch list

and tr_ch = {
  fld_ch_tag_or_id : tu_tag_or_id option;
  fld_ch_hdr : ts_hdr option;
  fld_ch_main : tu_secs_pars_or_blks;
}

and tu_secs_pars_or_blks =
  | Cu_secs_pars_or_blks_secs of ts_secs
  | Cu_secs_pars_or_blks_pars of ts_pars
  | Cu_secs_pars_or_blks_blks of ts_blks

(* secs *)
and ts_secs = Cs_secs of tr_sec list

and tr_sec = {
  fld_sec_tag_or_id : tu_tag_or_id option;
  fld_sec_hdr : ts_hdr option;
  fld_sec_main : tu_pars_or_blks;
}

and tu_pars_or_blks =
  | Cu_pars_or_blks_pars of ts_pars
  | Cu_pars_or_blks_blks of ts_blks

(* pars *)
and ts_pars = Cs_pars of tu_par list
and tu_par = Cu_par_std of tr_par_std | Cu_par_rpt of ts_par_rpt
and ts_par_rpt = Cs_par_rpt of tr_id

and tr_par_std = {
  fld_par_tag_or_id : tu_tag_or_id option;
  fld_par_hdr : ts_hdr option;
  fld_par_main : ts_blks;
}

(* blks *)
and ts_blks = Cs_blks of tu_blk list

and tu_blk =
  | Cu_blk_txt of ts_blk_txt
  | Cu_blk_blt of ts_blk_blt
  | Cu_blk_itm of tr_blk_itm
  | Cu_blk_dsp of ts_blk_dsp
  | Cu_blk_vrb of ts_blk_vrb
  | Cu_blk_nte of tr_blk_nte
  | Cu_blk_qtn of ts_blk_qtn

(* blk_txt *)
and ts_blk_txt = Cs_blk_txt of ts_txt_lines
and ts_txt_lines = Cs_txt_lines of ts_txt_line list
and ts_txt_line = Cs_txt_line of ts_txt_units
and ts_txt_units = Cs_txt_units of tu_txt_unit list

and tu_txt_unit =
  | Cu_txt_unit_wysiwyg of ts_txt_unit_wysiwyg
  | Cu_txt_unit_emph of ts_txt_unit_emph
  | Cu_txt_unit_c_ref of ts_txt_unit_c_ref
  | Cu_txt_unit_nte_ref of ts_txt_unit_nte_ref
  | Cu_txt_unit_nte_inline of ts_txt_unit_nte_inline
  | Cu_txt_unit_esc of ts_txt_unit_esc

and ts_txt_unit_wysiwyg = Cs_txt_unit_wysiwyg of string
and ts_txt_unit_emph = Cs_txt_unit_emph of ts_emph_units
and ts_txt_unit_c_ref = Cs_txt_unit_c_ref of ts_c_ref
and ts_txt_unit_nte_ref = Cs_txt_unit_nte_ref of ts_nte_ref
and ts_txt_unit_nte_inline = Cs_txt_unit_nte_inline of ts_nte_inline
and ts_txt_unit_esc = Cs_txt_unit_esc of string
and ts_emph_units = Cs_emph_units of tu_emph_unit list

and tu_emph_unit =
  | Cu_emph_unit_std of ts_emph_unit_std
  | Cu_emph_unit_esc of ts_emph_unit_esc

and ts_emph_unit_std = Cs_emph_unit_std of string
and ts_emph_unit_esc = Cs_emph_unit_esc of string

(* blk_dsp *)
and ts_blk_dsp = Cs_blk_dsp of ts_dsp_lines
and ts_dsp_lines = Cs_dsp_lines of tr_dsp_line list

and tr_dsp_line = {
  fld_dsp_line_lbl : tu_lbl option;
  fld_dsp_line_id : tr_id option;
  fld_dsp_line_units : ts_txt_units;
}

(* blk_itm *)
and tr_blk_itm = {
  fld_blk_itm_lbl : tu_lbl;
  fld_blk_itm_tag_or_id : tu_tag_or_id option;
  fld_blk_itm_main : ts_blks;
}

(* blk_blt *)
and ts_blk_blt = Cs_blk_blt of ts_blks

(* blk_vrb *)
and ts_blk_vrb = Cs_blk_vrb of ts_vrb_lines
and ts_vrb_lines = Cs_vrb_lines of ts_vrb_line list
and ts_vrb_line = Cs_vrb_line of string

(* blk_nte *)
and tr_blk_nte = { fld_blk_nte_id : tr_id option; fld_blk_nte_main : ts_blks }

(* blk_qtn *)
and ts_blk_qtn = Cs_blk_qtn of ts_qtn_lines
and ts_qtn_lines = Cs_qtn_lines of tu_qtn_line list

and tu_qtn_line =
  | Cu_qtn_line_std of ts_qtn_line_std
  | Cu_qtn_line_br of ts_qtn_line_br

and ts_qtn_line_std = Cs_qtn_line_std of ts_qtn_units
and ts_qtn_line_br = Cs_qtn_line_br of ts_qtn_units
and ts_qtn_units = Cs_qtn_units of tu_qtn_unit list

and tu_qtn_unit =
  | Cu_qtn_unit_wysiwyg of ts_qtn_unit_wysiwyg
  | Cu_qtn_unit_emph of ts_qtn_unit_emph
  | Cu_qtn_unit_esc of ts_qtn_unit_esc

and ts_qtn_unit_wysiwyg = Cs_qtn_unit_wysiwyg of string
and ts_qtn_unit_emph = Cs_qtn_unit_emph of ts_emph_units
and ts_qtn_unit_esc = Cs_qtn_unit_esc of string

(* tag_or_id *)
and tu_tag_or_id = Cu_tag_or_id_tag of ts_tag | Cu_tag_or_id_id of tr_id

and tr_id = {
  fld_id_tag : ts_tag;
  fld_id_name : ts_name;
  fld_id_scope : tu_scope option;
}

and ts_tag = Cs_tag of string
and ts_name = Cs_name of string

and tu_scope =
  | Cu_scope_gbl
  | Cu_scope_ch
  | Cu_scope_sec
  | Cu_scope_app
  | Cu_scope_par

(* hdr *)
and ts_hdr = Cs_hdr of ts_txt_lines

(* lbl *)
and tu_lbl = Cu_lbl_auto of ts_lbl_auto | Cu_lbl_custom of ts_lbl_custom
and ts_lbl_auto = Cs_lbl_auto
and ts_lbl_custom = Cs_lbl_custom of string

(* c_ref *)
and ts_c_ref = Cs_c_ref of tr_id

(* nte_ref *)
and ts_nte_ref = Cs_nte_ref of (tr_id * ts_int)

(* nte_inline *)
and ts_nte_inline = Cs_nte_inline of (ts_blks * ts_int)

(* int *)
and ts_int = Cs_int of int
