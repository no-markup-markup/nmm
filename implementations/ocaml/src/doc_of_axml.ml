(*
type xml = Xml_light_types.xml =
  | Element of (string * (string * string) list * xml list)
  | PCData of string
*)

open Doc_types

exception Error of string

(* for debugging purposes *)

let string_of_xml_list (xml_list : Xml.xml list) : string =
  String.concat "\n" (List.map Xml_right.to_string xml_list)

(* doc *)

let rec f_tr_doc_of_axml (xml : Xml.xml) : tr_doc =
  match xml with
  | Xml.Element ("cr_doc", [], xml_list) ->
      let preamble_opt, preamble_tl = f_ts_preamble_opt_of_xml_list xml_list in
      let title_opt, title_tl = f_ts_title_opt_of_xml_list preamble_tl in
      let authors_opt, authors_tl = f_ts_authors_opt_of_xml_list title_tl in
      let date_opt, date_tl = f_tu_date_opt_of_xml_list authors_tl in
      let abstract_opt, abstract_tl, nte_nr =
        f_ts_abstract_opt_of_xml_list date_tl
      in
      let doc_main, doc_main_tl, new_nte_nr =
        f_tu_doc_main_of_xml_list nte_nr abstract_tl
      in
      let refs_opt = f_ts_doc_refs_opt_of_xml_list new_nte_nr doc_main_tl in
      {
        fld_doc_preamble = preamble_opt;
        fld_doc_title = title_opt;
        fld_doc_date = date_opt;
        fld_doc_authors = authors_opt;
        fld_doc_abstract = abstract_opt;
        fld_doc_main = doc_main;
        fld_doc_refs = refs_opt;
      }
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "Expected cr_doc; got: "; string_of_xml_list [ xml ] ]))

(* preamble *)

and f_ts_preamble_opt_of_xml_list (xml_list : Xml.xml list) :
    ts_preamble option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_preamble", [], xmls) ->
          (Some (Cs_preamble (f_ts_preamble_lines_of_xml_list xmls)), tl)
      | Xml.Element ("cs_title", [], _)
      | Xml.Element ("cs_authors", [], _)
      | Xml.Element ("cu_date_auto", [], _)
      | Xml.Element ("cu_date_custom", [], _)
      | Xml.Element ("cs_abstract", [], _)
      | Xml.Element ("cu_doc_main_chs", [], _)
      | Xml.Element ("cu_doc_main_secs", [], _)
      | Xml.Element ("cu_doc_main_pars", [], _)
      | Xml.Element ("cu_doc_main_blks", [], _)
      | Xml.Element ("cs_refs", [], _) ->
          (None, xml_list)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

and f_ts_preamble_lines_of_xml_list (xml_list : Xml.xml list) :
    ts_preamble_lines =
  match xml_list with
  | [] -> raise (Error "empty preamble")
  | [ xml ] -> (
      match xml with
      | Xml.Element ("cs_preamble_lines", [], xmls) ->
          Cs_preamble_lines (List.map f_ts_preamble_line_of_xml xmls)
      | _ ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))
  | _ :: _ ->
      raise
        (Error
           (String.concat ""
              [ "unexcpected element: "; string_of_xml_list xml_list ]))

and f_ts_preamble_line_of_xml (xml : Xml.xml) : ts_preamble_line =
  match xml with
  | Xml.Element ("cs_preamble_line", [], xmls) ->
      Cs_preamble_line (f_string_of_pcdata_list xmls)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "unexcpected element: "; string_of_xml_list [ xml ] ]))

(* title *)

and f_ts_title_opt_of_xml_list (xml_list : Xml.xml list) :
    ts_title option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_title", [], pcdata_list) ->
          (Some (Cs_title (f_string_of_pcdata_list pcdata_list)), tl)
      | Xml.Element ("cs_authors", [], _)
      | Xml.Element ("cu_date_auto", [], _)
      | Xml.Element ("cu_date_custom", [], _)
      | Xml.Element ("cs_abstract", [], _)
      | Xml.Element ("cu_doc_main_chs", [], _)
      | Xml.Element ("cu_doc_main_secs", [], _)
      | Xml.Element ("cu_doc_main_pars", [], _)
      | Xml.Element ("cu_doc_main_blks", [], _)
      | Xml.Element ("cs_refs", [], _) ->
          (None, xml_list)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

(* authors *)

and f_ts_authors_opt_of_xml_list (xml_list : Xml.xml list) :
    ts_authors option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_authors", [], xmls) ->
          (Some (Cs_authors (List.map f_ts_author_of_xml xmls)), tl)
      | Xml.Element ("cu_date_auto", [], _)
      | Xml.Element ("cu_date_custom", [], _)
      | Xml.Element ("cs_abstract", [], _)
      | Xml.Element ("cu_doc_main_chs", [], _)
      | Xml.Element ("cu_doc_main_secs", [], _)
      | Xml.Element ("cu_doc_main_pars", [], _)
      | Xml.Element ("cu_doc_main_blks", [], _)
      | Xml.Element ("cs_refs", [], _) ->
          (None, xml_list)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

and f_ts_author_of_xml (xml : Xml.xml) : ts_author =
  match xml with
  | Xml.Element ("cs_author", [], pcdata_list) ->
      Cs_author (f_string_of_pcdata_list pcdata_list)
  | x ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_author; got: "; string_of_xml_list [ x ] ]))

(* date *)

and f_tu_date_opt_of_xml_list (xml_list : Xml.xml list) :
    tu_date option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_date_auto", [], [ xml ]) ->
          (Some (Cu_date_auto (f_ts_date_auto_of_xml xml)), tl)
      | Xml.Element ("cu_date_custom", [], [ xml ]) ->
          (Some (Cu_date_custom (f_ts_date_custom_of_xml xml)), tl)
      | Xml.Element ("cs_abstract", [], _)
      | Xml.Element ("cu_doc_main_chs", [], _)
      | Xml.Element ("cu_doc_main_secs", [], _)
      | Xml.Element ("cu_doc_main_pars", [], _)
      | Xml.Element ("cu_doc_main_blks", [], _)
      | Xml.Element ("cs_refs", [], _) ->
          (None, xml_list)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

and f_ts_date_auto_of_xml (xml : Xml.xml) : ts_date_auto =
  match xml with
  | Xml.Element ("cs_date_auto", [], []) -> Cs_date_auto
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_date_auto; got: "; string_of_xml_list [ xml ] ]))

and f_ts_date_custom_of_xml (xml : Xml.xml) : ts_date_custom =
  match xml with
  | Xml.Element ("cs_date_custom", [], pcdata_list) ->
      Cs_date_custom (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_date_custom; got: "; string_of_xml_list [ xml ] ]))

(* abstract *)

and f_ts_abstract_opt_of_xml_list (xml_list : Xml.xml list) :
    ts_abstract option * Xml.xml list * int =
  match xml_list with
  | [] -> (None, xml_list, 0)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_abstract", [], [ xml ]) -> (
          match f_ts_blks_of_xml 0 xml with
          | blks, nte_nr -> (Some (Cs_abstract blks), tl, nte_nr))
      | Xml.Element ("cu_doc_main_chs", [], _)
      | Xml.Element ("cu_doc_main_secs", [], _)
      | Xml.Element ("cu_doc_main_pars", [], _)
      | Xml.Element ("cu_doc_main_blks", [], _)
      | Xml.Element ("cs_refs", [], _) ->
          (None, xml_list, 0)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

(* doc_main *)

and f_tu_doc_main_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    tu_doc_main * Xml.xml list * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_doc_main_chs", [], [ xml ]) -> (
          match f_ts_chs_of_xml nte_count xml with
          | chs, nte_nr -> (Cu_doc_main_chs chs, tl, nte_nr))
      | Xml.Element ("cu_doc_main_secs", [], [ xml ]) -> (
          match f_ts_secs_of_xml nte_count xml with
          | secs, nte_nr -> (Cu_doc_main_secs secs, tl, nte_nr))
      | Xml.Element ("cu_doc_main_pars", [], [ xml ]) -> (
          match f_ts_pars_of_xml nte_count xml with
          | pars, nte_nr -> (Cu_doc_main_pars pars, tl, nte_nr))
      | Xml.Element ("cu_doc_main_blks", [], [ xml ]) -> (
          match f_ts_blks_of_xml nte_count xml with
          | blks, nte_nr -> (Cu_doc_main_blks blks, tl, nte_nr))
      | Xml.Element ("cs_refs", [], _) -> raise (Error "doc_main must exist")
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))
  | [] -> raise (Error "doc_main must exist")

(* refs *)

and f_ts_doc_refs_opt_of_xml_list (nte_nr : int) xml_list : ts_refs option =
  match xml_list with
  | [] -> None
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_refs", [], [ xml ]) -> (
          match f_ts_blks_of_xml nte_nr xml with
          | blks, _ -> Some (Cs_refs blks))
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))

(* chs *)

and f_ts_chs_of_xml (nte_count : int) (xml : Xml.xml) : ts_chs * int =
  match xml with
  | Xml.Element ("cs_chs", [], xml_list) -> (
      let rec aux xmls nte_nr (acc : tr_ch list) : tr_ch list * int =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match f_tr_ch_of_xml nte_nr hd with
            | ch, nte_nr -> aux tl nte_nr (ch :: acc))
      in
      match aux xml_list nte_count [] with
      | chs, nte_nr -> (Cs_chs (List.rev chs), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_chs; got: "; string_of_xml_list [ xml ] ]))

and f_tr_ch_of_xml (nte_count : int) (xml : Xml.xml) : tr_ch * int =
  match xml with
  | Xml.Element ("cr_ch", [], xml_list) ->
      let tag_or_id_opt, tag_or_id_tl =
        f_ch_sec_par_tag_or_id_opt_of_xml_list xml_list
      in
      let hdr_opt, hdr_tl, nte_nr =
        f_ch_sec_par_hdr_opt_of_xml_list nte_count tag_or_id_tl
      in
      let main, new_nte_nr = f_tu_secs_pars_or_blks_of_xml_list nte_nr hdr_tl in
      ( {
          fld_ch_tag_or_id = tag_or_id_opt;
          fld_ch_hdr = hdr_opt;
          fld_ch_main = main;
        },
        new_nte_nr )
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_ch; got: "; string_of_xml_list [ xml ] ]))

and f_tu_secs_pars_or_blks_of_xml_list (nte_count : int)
    (xml_list : Xml.xml list) : tu_secs_pars_or_blks * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_secs_pars_or_blks_secs", [], [ xml ]) -> (
          match f_ts_secs_of_xml nte_count xml with
          | secs, nte_nr -> (Cu_secs_pars_or_blks_secs secs, nte_nr))
      | Xml.Element ("cu_secs_pars_or_blks_pars", [], [ xml ]) -> (
          match f_ts_pars_of_xml nte_count xml with
          | pars, nte_nr -> (Cu_secs_pars_or_blks_pars pars, nte_nr))
      | Xml.Element ("cu_secs_pars_or_blks_blks", [], [ xml ]) -> (
          match f_ts_blks_of_xml nte_count xml with
          | blks, nte_nr -> (Cu_secs_pars_or_blks_blks blks, nte_nr))
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))
  | _ -> raise (Error "ch_main must exist")

(* secs *)

and f_ts_secs_of_xml (nte_count : int) (xml : Xml.xml) : ts_secs * int =
  match xml with
  | Xml.Element ("cs_secs", [], xml_list) -> (
      let rec aux xmls nte_nr (acc : tr_sec list) : tr_sec list * int =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match f_tr_sec_of_xml nte_nr hd with
            | sec, nte_nr -> aux tl nte_nr (sec :: acc))
      in
      match aux xml_list nte_count [] with
      | secs, nte_nr -> (Cs_secs (List.rev secs), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_secs; got: "; string_of_xml_list [ xml ] ]))

and f_tr_sec_of_xml (nte_count : int) (xml : Xml.xml) : tr_sec * int =
  match xml with
  | Xml.Element ("cr_sec", [], xml_list) ->
      let tag_or_id_opt, tag_or_id_tl =
        f_ch_sec_par_tag_or_id_opt_of_xml_list xml_list
      in
      let hdr_opt, hdr_tl, nte_nr =
        f_ch_sec_par_hdr_opt_of_xml_list nte_count tag_or_id_tl
      in
      let main, new_nte_nr = f_tu_pars_or_blks_of_xml_list nte_nr hdr_tl in
      ( {
          fld_sec_tag_or_id = tag_or_id_opt;
          fld_sec_hdr = hdr_opt;
          fld_sec_main = main;
        },
        new_nte_nr )
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_sec; got: "; string_of_xml_list [ xml ] ]))

and f_tu_pars_or_blks_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    tu_pars_or_blks * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_pars_or_blks_pars", [], [ xml ]) -> (
          match f_ts_pars_of_xml nte_count xml with
          | pars, nte_nr -> (Cu_pars_or_blks_pars pars, nte_nr))
      | Xml.Element ("cu_pars_or_blks_blks", [], [ xml ]) -> (
          match f_ts_blks_of_xml nte_count xml with
          | blks, nte_nr -> (Cu_pars_or_blks_blks blks, nte_nr))
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))
  | _ -> raise (Error "sec_main must exist")

(* pars *)

and f_ts_pars_of_xml (nte_count : int) (xml : Xml.xml) : ts_pars * int =
  match xml with
  | Xml.Element ("cs_pars", [], xml_list) -> (
      let rec aux xmls nte_nr (acc : tu_par list) : tu_par list * int =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match f_tu_par_of_xml nte_nr hd with
            | par, nte_nr -> aux tl nte_nr (par :: acc))
      in
      match aux xml_list nte_count [] with
      | pars, nte_nr -> (Cs_pars (List.rev pars), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_pars; got: "; string_of_xml_list [ xml ] ]))

and f_tu_par_of_xml (nte_count : int) (xml : Xml.xml) : tu_par * int =
  match xml with
  | Xml.Element ("cu_par_std", [], [ x ]) -> (
      match f_tr_par_std_of_xml nte_count x with
      | par, nte_nr -> (Cu_par_std par, nte_nr))
  | Xml.Element ("cu_par_rpt", [], [ x ]) ->
      (Cu_par_rpt (f_ts_par_rpt_of_xml x), nte_count)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_par_std or cu_par_rpt; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_par_rpt_of_xml (xml : Xml.xml) : ts_par_rpt =
  match xml with
  | Xml.Element ("cs_par_rpt", [], [ x ]) -> Cs_par_rpt (f_tr_id_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_par_rpt; got: "; string_of_xml_list [ xml ] ]))

and f_tr_par_std_of_xml (nte_count : int) (xml : Xml.xml) : tr_par_std * int =
  match xml with
  | Xml.Element ("cr_par_std", [], xml_list) ->
      let tag_or_id_opt, tag_or_id_tl =
        f_ch_sec_par_tag_or_id_opt_of_xml_list xml_list
      in
      let hdr_opt, hdr_tl, nte_nr =
        f_ch_sec_par_hdr_opt_of_xml_list nte_count tag_or_id_tl
      in
      let main, new_nte_nr = f_par_main_of_xml_list nte_nr hdr_tl in
      ( {
          fld_par_tag_or_id = tag_or_id_opt;
          fld_par_hdr = hdr_opt;
          fld_par_main = main;
        },
        new_nte_nr )
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_par_std; got: "; string_of_xml_list [ xml ] ]))

and f_par_main_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_blks * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_blks", [], _) -> f_ts_blks_of_xml nte_count hd
      | xml ->
          raise
            (Error
               (String.concat ""
                  [ "unexcpected element: "; string_of_xml_list [ xml ] ])))
  | _ -> raise (Error "par_main must exist")

(* blks *)

and f_ts_blks_of_xml (nte_count : int) (xml : Xml.xml) : ts_blks * int =
  match xml with
  | Xml.Element ("cs_blks", [], xml_list) -> (
      let rec aux xmls nte_nr (acc : tu_blk list) : tu_blk list * int =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match f_tu_blk_of_xml nte_nr hd with
            | blk, nte_nr -> aux tl nte_nr (blk :: acc))
      in
      match aux xml_list nte_count [] with
      | blks, nte_nr -> (Cs_blks (List.rev blks), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blks; got: "; string_of_xml_list [ xml ] ]))

and f_ts_blks_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_blks * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_blks", [], _) -> f_ts_blks_of_xml nte_count hd
      | _ -> f_ts_blks_of_xml_list nte_count tl)
  | _ -> raise (Error "blks must exist")

and f_tu_blk_of_xml (nte_count : int) (xml : Xml.xml) : tu_blk * int =
  match xml with
  | Xml.Element ("cu_blk_txt", [], [ x ]) -> (
      match f_ts_blk_txt_of_xml nte_count x with
      | blk_txt, nte_nr -> (Cu_blk_txt blk_txt, nte_nr))
  | Xml.Element ("cu_blk_blt", [], [ x ]) -> (
      match f_ts_blk_blt_of_xml nte_count x with
      | blk_blt, nte_nr -> (Cu_blk_blt blk_blt, nte_nr))
  | Xml.Element ("cu_blk_itm", [], [ x ]) -> (
      match f_tr_blk_itm_of_xml nte_count x with
      | blk_itm, nte_nr -> (Cu_blk_itm blk_itm, nte_nr))
  | Xml.Element ("cu_blk_dsp", [], [ x ]) -> (
      match f_ts_blk_dsp_of_xml nte_count x with
      | blk_dsp, nte_nr -> (Cu_blk_dsp blk_dsp, nte_nr))
  | Xml.Element ("cu_blk_vrb", [], [ x ]) ->
      (Cu_blk_vrb (f_ts_blk_vrb_of_xml x), nte_count)
  | Xml.Element ("cu_blk_nte", [], [ x ]) ->
      (Cu_blk_nte (f_tr_blk_nte_of_xml x), nte_count)
  | Xml.Element ("cu_blk_qtn", [], [ x ]) ->
      (Cu_blk_qtn (f_ts_blk_qtn_of_xml x), nte_count)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_blk_txt, cu_blk_blt, cu_blk_itm, cu_blk_dsp, cu_blk_nte, or cu_blk_qtn; got: ";
                string_of_xml_list [ xml ];
              ]))

(* blk_txt *)

and f_ts_blk_txt_of_xml nte_count (xml : Xml.xml) : ts_blk_txt * int =
  match xml with
  | Xml.Element ("cs_blk_txt", [], [ x ]) -> (
      match f_ts_txt_lines_of_xml nte_count x with
      | txt_lines, nte_nr -> (Cs_blk_txt txt_lines, nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blk_txt; got: "; string_of_xml_list [ xml ] ]))

and f_ts_txt_lines_of_xml nte_count (xml : Xml.xml) : ts_txt_lines * int =
  match xml with
  | Xml.Element ("cs_txt_lines", [], xml_list) -> (
      match f_ts_txt_line_list_of_xml_list nte_count xml_list with
      | txt_line_list, nte_nr -> (Cs_txt_lines txt_line_list, nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_lines; got: "; string_of_xml_list [ xml ] ]))

and f_ts_txt_line_list_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_txt_line list * int =
  let rec aux nte_nr lst (acc : ts_txt_line list) =
    match lst with
    | [] -> (List.rev acc, nte_nr)
    | hd :: tl -> (
        match f_ts_txt_line_of_xml nte_nr hd with
        | xml, new_nte_nr -> aux new_nte_nr tl (xml :: acc))
  in
  aux nte_count xml_list []

and f_ts_txt_line_of_xml (nte_count : int) (xml : Xml.xml) : ts_txt_line * int =
  match xml with
  | Xml.Element ("cs_txt_line", [], [ x ]) -> (
      match f_ts_txt_units_of_xml nte_count x with
      | txt_units, nte_nr -> (Cs_txt_line txt_units, nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_line; got: "; string_of_xml_list [ xml ] ]))

and f_ts_txt_units_of_xml (nte_count : int) (xml : Xml.xml) : ts_txt_units * int
    =
  match xml with
  | Xml.Element ("cs_txt_units", [], xml_list) -> (
      let rec aux (xmls : Xml.xml list) (acc : tu_txt_unit list) (nte_nr : int)
          : tu_txt_unit list * int =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match hd with
            | Xml.Element ("cu_txt_unit_wysiwyg", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_wysiwyg (f_ts_txt_unit_wysiwyg_of_xml xml) :: acc)
                  nte_nr
            | Xml.Element ("cu_txt_unit_emph", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_emph (f_ts_txt_unit_emph_of_xml xml) :: acc)
                  nte_nr
            | Xml.Element ("cu_txt_unit_c_ref", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_c_ref (f_ts_txt_unit_c_ref_of_xml xml) :: acc)
                  nte_nr
            | Xml.Element ("cu_txt_unit_nte_ref", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_nte_ref (f_ts_txt_unit_nte_ref_of_xml nte_nr xml)
                  :: acc)
                  (nte_nr + 1)
            | Xml.Element ("cu_txt_unit_nte_inline", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_nte_inline
                     (f_ts_txt_unit_nte_inline_of_xml nte_nr xml)
                  :: acc)
                  (nte_nr + 1)
            | Xml.Element ("cu_txt_unit_esc", [], [ xml ]) ->
                aux tl
                  (Cu_txt_unit_esc (f_ts_txt_unit_esc_of_xml xml) :: acc)
                  nte_nr
            | _ ->
                raise
                  (Error
                     (String.concat ""
                        [
                          "expected cu_txt_unit_wysiwyg, cu_txt_unit_emph, cu_txt_unit_c_ref, or cu_txt_unit_nte; got: ";
                          string_of_xml_list [ xml ];
                        ])))
      in
      match aux xml_list [] nte_count with
      | txt_units, nte_nr -> (Cs_txt_units (List.rev txt_units), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_units; got: "; string_of_xml_list [ xml ] ]))

and f_tu_txt_unit_of_xml (nte_count : int) (xml : Xml.xml) : tu_txt_unit =
  match xml with
  | Xml.Element ("cu_txt_unit_wysiwyg", [], [ xml ]) ->
      Cu_txt_unit_wysiwyg (f_ts_txt_unit_wysiwyg_of_xml xml)
  | Xml.Element ("cu_txt_unit_emph", [], [ xml ]) ->
      Cu_txt_unit_emph (f_ts_txt_unit_emph_of_xml xml)
  | Xml.Element ("cu_txt_unit_c_ref", [], [ xml ]) ->
      Cu_txt_unit_c_ref (f_ts_txt_unit_c_ref_of_xml xml)
  | Xml.Element ("cu_txt_unit_nte_ref", [], [ xml ]) ->
      Cu_txt_unit_nte_ref (f_ts_txt_unit_nte_ref_of_xml nte_count xml)
  | Xml.Element ("cu_txt_unit_nte_inline", [], [ xml ]) ->
      Cu_txt_unit_nte_inline (f_ts_txt_unit_nte_inline_of_xml nte_count xml)
  | Xml.Element ("cu_txt_unit_esc", [], [ xml ]) ->
      Cu_txt_unit_esc (f_ts_txt_unit_esc_of_xml xml)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_txt_unit_wysiwyg, cu_txt_unit_emph, cu_txt_unit_c_ref, cu_txt_unit_nte_ref, or cu_txt_unit_nte_inline; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_txt_unit_wysiwyg_of_xml (xml : Xml.xml) : ts_txt_unit_wysiwyg =
  match xml with
  | Xml.Element ("cs_txt_unit_wysiwyg", [], pcdata_list) ->
      Cs_txt_unit_wysiwyg (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cs_txt_unit_wysiwyg; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_txt_unit_emph_of_xml (xml : Xml.xml) : ts_txt_unit_emph =
  match xml with
  | Xml.Element ("cs_txt_unit_emph", [], [ x ]) ->
      Cs_txt_unit_emph (f_ts_emph_units_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_unit_emph; got: "; string_of_xml_list [ xml ] ]))

and f_ts_emph_units_of_xml (xml : Xml.xml) : ts_emph_units =
  match xml with
  | Xml.Element ("cs_emph_units", [], xml_list) ->
      Cs_emph_units (List.map f_tu_emph_unit_of_xml xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_emph_units; got: "; string_of_xml_list [ xml ] ]))

and f_tu_emph_unit_of_xml (xml : Xml.xml) : tu_emph_unit =
  match xml with
  | Xml.Element ("cu_emph_unit_std", [], [ x ]) ->
      Cu_emph_unit_std (f_ts_emph_unit_std_of_xml x)
  | Xml.Element ("cu_emph_unit_esc", [], [ x ]) ->
      Cu_emph_unit_esc (f_ts_emph_unit_esc_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_emph_unit_std or cu_emph_unit_esc; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_emph_unit_std_of_xml (xml : Xml.xml) : ts_emph_unit_std =
  match xml with
  | Xml.Element ("cs_emph_unit_std", [], pcdata_list) ->
      Cs_emph_unit_std (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_emph_unit_std; got: "; string_of_xml_list [ xml ] ]))

and f_ts_emph_unit_esc_of_xml (xml : Xml.xml) : ts_emph_unit_esc =
  match xml with
  | Xml.Element ("cs_emph_unit_esc", [], pcdata_list) ->
      Cs_emph_unit_esc (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_emph_unit_esc; got: "; string_of_xml_list [ xml ] ]))

and f_ts_txt_unit_c_ref_of_xml (xml : Xml.xml) : ts_txt_unit_c_ref =
  match xml with
  | Xml.Element ("cs_txt_unit_c_ref", [], [ xml ]) ->
      Cs_txt_unit_c_ref (f_ts_c_ref_of_xml xml)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cs_txt_unit_c_ref; got: "; string_of_xml_list [ xml ];
              ]))

and f_ts_txt_unit_nte_ref_of_xml (nte_count : int) (xml : Xml.xml) :
    ts_txt_unit_nte_ref =
  match xml with
  | Xml.Element ("cs_txt_unit_nte_ref", [], [ xml ]) ->
      Cs_txt_unit_nte_ref (f_ts_nte_ref_of_xml nte_count xml)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cs_txt_unit_nte_ref; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_txt_unit_nte_inline_of_xml (nte_count : int) (xml : Xml.xml) :
    ts_txt_unit_nte_inline =
  match xml with
  | Xml.Element ("cs_txt_unit_nte_inline", [], xml_list) ->
      Cs_txt_unit_nte_inline (f_ts_nte_inline_of_xml_list nte_count xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cs_txt_unit_nte_ref; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_txt_unit_esc_of_xml (xml : Xml.xml) : ts_txt_unit_esc =
  match xml with
  | Xml.Element ("cs_txt_unit_esc", [], pcdata_list) ->
      Cs_txt_unit_esc (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_unit_esc; got: "; string_of_xml_list [ xml ] ]))

and f_ts_txt_units_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_txt_units * int =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_txt_units", _, _) -> f_ts_txt_units_of_xml nte_count hd
      | _ ->
          raise
            (Error
               (String.concat ""
                  [
                    "expected cs_txt_units; got: "; string_of_xml_list xml_list;
                  ])))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_txt_units; got: "; string_of_xml_list xml_list ]))

(* blk_qtn *)

and f_ts_blk_qtn_of_xml (xml : Xml.xml) : ts_blk_qtn =
  match xml with
  | Xml.Element ("cs_blk_qtn", [], [ x ]) ->
      Cs_blk_qtn (f_ts_qtn_lines_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blk_txt; got: "; string_of_xml_list [ xml ] ]))

and f_ts_qtn_lines_of_xml (xml : Xml.xml) : ts_qtn_lines =
  match xml with
  | Xml.Element ("cs_qtn_lines", [], xml_list) ->
      Cs_qtn_lines (f_tu_qtn_line_list_of_xml_list xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_lines; got: "; string_of_xml_list [ xml ] ]))

and f_tu_qtn_line_list_of_xml_list (xml_list : Xml.xml list) : tu_qtn_line list
    =
  List.map f_tu_qtn_line_of_xml xml_list

and f_tu_qtn_line_of_xml (xml : Xml.xml) : tu_qtn_line =
  match xml with
  | Xml.Element ("cu_qtn_line_std", [], [ x ]) ->
      Cu_qtn_line_std (f_ts_qtn_line_std_of_xml x)
  | Xml.Element ("cu_qtn_line_br", [], [ x ]) ->
      Cu_qtn_line_br (f_ts_qtn_line_br_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_qtn_line_std or cu_qtn_line_br; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_qtn_line_std_of_xml (xml : Xml.xml) : ts_qtn_line_std =
  match xml with
  | Xml.Element ("cs_qtn_line_std", [], [ x ]) ->
      Cs_qtn_line_std (f_ts_qtn_units_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_line_std; got: "; string_of_xml_list [ xml ] ]))

and f_ts_qtn_line_br_of_xml (xml : Xml.xml) : ts_qtn_line_br =
  match xml with
  | Xml.Element ("cs_qtn_line_br", [], [ x ]) ->
      Cs_qtn_line_br (f_ts_qtn_units_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_line_br; got: "; string_of_xml_list [ xml ] ]))

and f_ts_qtn_units_of_xml (xml : Xml.xml) : ts_qtn_units =
  match xml with
  | Xml.Element ("cs_qtn_units", [], xml_list) ->
      Cs_qtn_units (f_tu_qtn_unit_list_of_xml_list xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_units; got: "; string_of_xml_list [ xml ] ]))

and f_tu_qtn_unit_list_of_xml_list (xml_list : Xml.xml list) : tu_qtn_unit list
    =
  List.map f_tu_qtn_unit_of_xml xml_list

and f_tu_qtn_unit_of_xml (xml : Xml.xml) : tu_qtn_unit =
  match xml with
  | Xml.Element ("cu_qtn_unit_wysiwyg", [], [ x ]) ->
      Cu_qtn_unit_wysiwyg (f_ts_qtn_unit_wysiwyg_of_xml x)
  | Xml.Element ("cu_qtn_unit_emph", [], [ x ]) ->
      Cu_qtn_unit_emph (f_ts_qtn_unit_emph_of_xml x)
  | Xml.Element ("cu_qtn_unit_esc", [], [ x ]) ->
      Cu_qtn_unit_esc (f_ts_qtn_unit_esc_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_qtn_unit_wysiwyg or cu_qtn_unit_emph; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_qtn_unit_wysiwyg_of_xml (xml : Xml.xml) : ts_qtn_unit_wysiwyg =
  match xml with
  | Xml.Element ("cs_qtn_unit_wysiwyg", [], pcdata_list) ->
      Cs_qtn_unit_wysiwyg (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cs_qtn_unit_wysiwyg; got: ";
                string_of_xml_list [ xml ];
              ]))

and f_ts_qtn_unit_emph_of_xml (xml : Xml.xml) : ts_qtn_unit_emph =
  match xml with
  | Xml.Element ("cs_qtn_unit_emph", [], [ x ]) ->
      Cs_qtn_unit_emph (f_ts_emph_units_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_unit_emph; got: "; string_of_xml_list [ xml ] ]))

and f_ts_qtn_unit_esc_of_xml (xml : Xml.xml) : ts_qtn_unit_esc =
  match xml with
  | Xml.Element ("cs_qtn_unit_esc", [], pcdata_list) ->
      Cs_qtn_unit_esc (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_qtn_unit_esc; got: "; string_of_xml_list [ xml ] ]))

(* blk_blt *)

and f_ts_blk_blt_of_xml (nte_count : int) (xml : Xml.xml) : ts_blk_blt * int =
  match xml with
  | Xml.Element ("cs_blk_blt", [], [ x ]) -> (
      match f_ts_blks_of_xml nte_count x with
      | blks, nte_nr -> (Cs_blk_blt blks, nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blk_blt; got: "; string_of_xml_list [ xml ] ]))

(* blk_itm *)

and f_tr_blk_itm_of_xml (nte_count : int) (xml : Xml.xml) : tr_blk_itm * int =
  match xml with
  | Xml.Element ("cr_blk_itm", [], xml_list) ->
      let lbl, lbl_tl = f_itm_lbl_of_xml_list xml_list in
      let tag_or_id_opt, tag_or_id_tl =
        f_itm_tag_or_id_opt_of_xml_list lbl_tl
      in
      let main, nte_nr = f_ts_blks_of_xml_list nte_count tag_or_id_tl in
      ( {
          fld_blk_itm_lbl = lbl;
          fld_blk_itm_tag_or_id = tag_or_id_opt;
          fld_blk_itm_main = main;
        },
        nte_nr )
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_blk_itm; got: "; string_of_xml_list [ xml ] ]))

(* blk_nte *)

and f_tr_blk_nte_of_xml (xml : Xml.xml) : tr_blk_nte =
  match xml with
  | Xml.Element ("cr_blk_nte", [], xml_list) ->
      let id_opt, id_opt_tl = f_nte_id_opt_of_xml_list xml_list in
      let blks, _ = f_ts_blks_of_xml_list 0 id_opt_tl in
      { fld_blk_nte_id = id_opt; fld_blk_nte_main = blks }
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_blk_nte; got: "; string_of_xml_list [ xml ] ]))

(* blk_dsp *)

and f_ts_blk_dsp_of_xml (nte_count : int) (xml : Xml.xml) : ts_blk_dsp * int =
  match xml with
  | Xml.Element ("cs_blk_dsp", [], [ x ]) -> (
      match f_ts_dsp_lines_of_xml nte_count x with
      | dsp_lines, nte_nr -> (Cs_blk_dsp dsp_lines, nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blk_dsp; got: "; string_of_xml_list [ xml ] ]))

and f_ts_dsp_lines_of_xml (nte_count : int) (xml : Xml.xml) : ts_dsp_lines * int
    =
  match xml with
  | Xml.Element ("cs_dsp_lines", [], xml_list) -> (
      let rec aux xmls nte_nr (acc : tr_dsp_line list) : tr_dsp_line list * int
          =
        match xmls with
        | [] -> (acc, nte_nr)
        | hd :: tl -> (
            match f_tr_dsp_line_of_xml nte_nr hd with
            | dsp_line, nte_nr -> aux tl nte_nr (dsp_line :: acc))
      in
      match aux xml_list nte_count [] with
      | dsp_lines, nte_nr -> (Cs_dsp_lines (List.rev dsp_lines), nte_nr))
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_dsp_lines; got: "; string_of_xml_list [ xml ] ]))

and f_tr_dsp_line_of_xml (nte_count : int) (xml : Xml.xml) : tr_dsp_line * int =
  match xml with
  | Xml.Element
      ( "cu_dsp_line_no_lbl",
        [],
        [ Xml.Element ("cs_dsp_line_no_lbl", [], [ x ]) ] ) -> (
      match f_ts_txt_units_of_xml nte_count x with
      | txt_units, nte_nr ->
          ( {
              fld_dsp_line_lbl = None;
              fld_dsp_line_id = None;
              fld_dsp_line_units = txt_units;
            },
            nte_nr ))
  | Xml.Element
      ( "cu_dsp_line_lbld",
        [],
        [ Xml.Element ("cr_dsp_line_lbld", [], xml_list) ] ) ->
      let lbl_opt, lbl_tl = f_dsp_lbl_opt_of_xml_list xml_list in
      let id_opt, id_tl = f_dsp_id_opt_of_xml_list lbl_tl in
      let main, nte_nr = f_ts_txt_units_of_xml_list nte_count id_tl in
      ( {
          fld_dsp_line_lbl = lbl_opt;
          fld_dsp_line_id = id_opt;
          fld_dsp_line_units = main;
        },
        nte_nr )
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_dsp_line_no_lbl or cu_dsp_line_lbld; got: ";
                string_of_xml_list [ xml ];
              ]))

(* blk_vrb *)

and f_ts_blk_vrb_of_xml (xml : Xml.xml) : ts_blk_vrb =
  match xml with
  | Xml.Element ("cs_blk_vrb", [], [ x ]) ->
      Cs_blk_vrb (f_ts_vrb_lines_of_xml x)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_blk_vrb; got: "; string_of_xml_list [ xml ] ]))

and f_ts_vrb_lines_of_xml (xml : Xml.xml) : ts_vrb_lines =
  match xml with
  | Xml.Element ("cs_vrb_lines", [], xml_list) ->
      Cs_vrb_lines (List.map f_ts_vrb_line_of_xml xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_vrb_lines; got: "; string_of_xml_list [ xml ] ]))

and f_ts_vrb_line_of_xml (xml : Xml.xml) : ts_vrb_line =
  match xml with
  | Xml.Element ("cs_vrb_line", [], xml_list) ->
      Cs_vrb_line (f_string_of_pcdata_list xml_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_vrb_line; got: "; string_of_xml_list [ xml ] ]))

(* hdr *)

and f_ts_hdr_opt_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_hdr option * int =
  match xml_list with
  | [] -> (None, nte_count)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_hdr", [], [ xml ]) -> (
          match f_ts_txt_lines_of_xml nte_count xml with
          | txt_lines, nte_nr -> (Some (Cs_hdr txt_lines), nte_nr))
      | _ -> f_ts_hdr_opt_of_xml_list nte_count tl)

and f_ch_sec_par_hdr_opt_of_xml_list (nte_count : int) (xml_list : Xml.xml list)
    : ts_hdr option * Xml.xml list * int =
  match xml_list with
  | [] -> (None, xml_list, nte_count)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cs_hdr", [], [ xml ]) -> (
          match f_ts_txt_lines_of_xml nte_count xml with
          | txt_lines, nte_nr -> (Some (Cs_hdr txt_lines), tl, nte_nr))
      | _ -> (None, xml_list, nte_count))

(* tag_or_id *)

and f_ch_sec_par_tag_or_id_opt_of_xml_list (xml_list : Xml.xml list) :
    tu_tag_or_id option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_tag_or_id_tag", [], [ xml ]) ->
          (Some (Cu_tag_or_id_tag (f_ts_tag_of_xml xml)), tl)
      | Xml.Element ("cu_tag_or_id_id", [], [ xml ]) ->
          (Some (Cu_tag_or_id_id (f_tr_id_of_xml xml)), tl)
      | _ -> (None, xml_list))

and f_tu_tag_or_id_opt_of_xml_list (xml_list : Xml.xml list) :
    tu_tag_or_id option =
  match xml_list with
  | [] -> None
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_tag_or_id_tag", [], [ xml ]) ->
          Some (Cu_tag_or_id_tag (f_ts_tag_of_xml xml))
      | Xml.Element ("cu_tag_or_id_id", [], [ xml ]) ->
          Some (Cu_tag_or_id_id (f_tr_id_of_xml xml))
      | _ -> f_tu_tag_or_id_opt_of_xml_list tl)

and f_itm_tag_or_id_opt_of_xml_list (xml_list : Xml.xml list) :
    tu_tag_or_id option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_tag_or_id_id", _, _) ->
          (f_tu_tag_or_id_opt_of_xml_list [ hd ], tl)
      | Xml.Element ("cu_tag_or_id_tag", _, _) ->
          (f_tu_tag_or_id_opt_of_xml_list [ hd ], tl)
      | Xml.Element ("cs_blks", _, _) -> (None, xml_list)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [
                    "expected cu_tag_or_id_id or cu_tag_or_id_tag; got: ";
                    string_of_xml_list [ xml ];
                  ])))

(* id *)

and f_nte_id_opt_of_xml_list (xml_list : Xml.xml list) :
    tr_id option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cr_id", _, _) -> (Some (f_tr_id_of_xml hd), tl)
      | _ -> (None, xml_list))

and f_dsp_id_opt_of_xml_list (xml_list : Xml.xml list) :
    tr_id option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cr_id", _, _) -> (Some (f_tr_id_of_xml hd), tl)
      | _ -> (None, xml_list))

and f_tr_id_of_xml (xml : Xml.xml) : tr_id =
  match xml with
  | Xml.Element ("cr_id", [], [ x; y ]) ->
      {
        fld_id_tag = f_ts_tag_of_xml x;
        fld_id_name = f_ts_name_of_xml y;
        fld_id_scope = None;
      }
  | Xml.Element ("cr_id", [], [ x; y; z ]) ->
      {
        fld_id_tag = f_ts_tag_of_xml x;
        fld_id_name = f_ts_name_of_xml y;
        fld_id_scope = Some (f_tu_scope_of_xml z);
      }
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cr_id; got: "; string_of_xml_list [ xml ] ]))

(* tag *)

and f_ts_tag_of_xml (xml : Xml.xml) : ts_tag =
  match xml with
  | Xml.Element ("cs_tag", [], pcdata_list) ->
      Cs_tag (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_tag; got: "; string_of_xml_list [ xml ] ]))

(* name *)

and f_ts_name_of_xml (xml : Xml.xml) : ts_name =
  match xml with
  | Xml.Element ("cs_name", [], pcdata_list) ->
      Cs_name (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_name; got: "; string_of_xml_list [ xml ] ]))

(* scope *)

and f_tu_scope_of_xml (xml : Xml.xml) : tu_scope =
  match xml with
  | Xml.Element ("cu_scope_gbl", [], []) -> Cu_scope_gbl
  | Xml.Element ("cu_scope_ch", [], []) -> Cu_scope_ch
  | Xml.Element ("cu_scope_sec", [], []) -> Cu_scope_sec
  | Xml.Element ("cu_scope_app", [], []) -> Cu_scope_app
  | Xml.Element ("cu_scope_par", [], []) -> Cu_scope_par
  | _ ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_scope_gbl, cu_scope_ch, cu_scope_sec, cu_scope_app, or cu_scope_par; got: ";
                string_of_xml_list [ xml ];
              ]))

(* c_ref *)

and f_ts_c_ref_of_xml (xml : Xml.xml) : ts_c_ref =
  match xml with
  | Xml.Element ("cs_c_ref", [], [ xml ]) -> Cs_c_ref (f_tr_id_of_xml xml)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_c_ref; got: "; string_of_xml_list [ xml ] ]))

(* nte_ref *)

and f_ts_nte_ref_of_xml (nte_count : int) (xml : Xml.xml) : ts_nte_ref =
  match xml with
  | Xml.Element ("cs_nte_ref", [], [ xml ]) ->
      Cs_nte_ref (f_tr_id_of_xml xml, Cs_int nte_count)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_nte_ref; got: "; string_of_xml_list [ xml ] ]))

(* nte_inline *)

and f_ts_nte_inline_of_xml_list (nte_count : int) (xml_list : Xml.xml list) :
    ts_nte_inline =
  match f_ts_blks_of_xml_list nte_count xml_list with
  | blks, nte_nr -> Cs_nte_inline (blks, Cs_int nte_nr)

(* lbl *)

and f_itm_lbl_of_xml_list (xml_list : Xml.xml list) : tu_lbl * Xml.xml list =
  match xml_list with
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_lbl_auto", [], [ xml ]) ->
          (Cu_lbl_auto (f_ts_lbl_auto_of_xml xml), tl)
      | Xml.Element ("cu_lbl_custom", [], [ xml ]) ->
          (Cu_lbl_custom (f_ts_lbl_custom_of_xml xml), tl)
      | xml ->
          raise
            (Error
               (String.concat ""
                  [
                    "expected cu_lbl_auto or cu_lbl_custom; got: ";
                    string_of_xml_list [ xml ];
                  ])))
  | [] ->
      raise
        (Error
           (String.concat ""
              [
                "expected cu_lbl_auto or cu_lbl_custom; got: ";
                string_of_xml_list xml_list;
              ]))

and f_ts_lbl_auto_of_xml (xml : Xml.xml) : ts_lbl_auto =
  match xml with
  | Xml.Element ("cs_lbl_auto", [], []) -> Cs_lbl_auto
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_lbl_auto; got: "; string_of_xml_list [ xml ] ]))

and f_ts_lbl_custom_of_xml (xml : Xml.xml) : ts_lbl_custom =
  match xml with
  | Xml.Element ("cs_lbl_custom", [], pcdata_list) ->
      Cs_lbl_custom (f_string_of_pcdata_list pcdata_list)
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected cs_lbl_custom; got: "; string_of_xml_list [ xml ] ]))

and f_dsp_lbl_opt_of_xml_list (xml_list : Xml.xml list) :
    tu_lbl option * Xml.xml list =
  match xml_list with
  | [] -> (None, xml_list)
  | hd :: tl -> (
      match hd with
      | Xml.Element ("cu_lbl_auto", [], [ xml ]) ->
          (Some (Cu_lbl_auto (f_ts_lbl_auto_of_xml xml)), tl)
      | Xml.Element ("cu_lbl_custom", [], [ xml ]) ->
          (Some (Cu_lbl_custom (f_ts_lbl_custom_of_xml xml)), tl)
      | _ -> (None, xml_list))

(* string *)

and f_string_of_pcdata_list (pcdata_list : Xml.xml list) : string =
  String.concat "" (List.map f_string_of_pcdata pcdata_list)

and f_string_of_pcdata (pcdata : Xml.xml) : string =
  match pcdata with
  | Xml.PCData s -> Xml_right.string_of_pcdata s
  | _ ->
      raise
        (Error
           (String.concat ""
              [ "expected pcdata; got: "; string_of_xml_list [ pcdata ] ]))
