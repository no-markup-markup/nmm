open Doc_types
open Common_utils

exception Error of string

(* indentation and labels *)

let nmm_indent_of_path (doc_settings : t_doc_settings) (path : t_path) : int =
  Txt_utils.indent_of_path doc_settings path / doc_settings.tab_length

let nmm_pos_of_label (doc_settings : t_doc_settings) (path : t_path) : int =
  Txt_utils.pos_of_label doc_settings path / doc_settings.tab_length

let nmm_label_of_itm_node (itm_node : t_itm_node) : string =
  match itm_node with
  | ITM_AUTO _ -> "[]"
  | ITM_CUSTOM s -> String.concat "" [ "["; s; "]" ]
  | ITM_TAG_AUTO _ -> "[]"
  | ITM_TAG_CUSTOM (_, s) -> String.concat "" [ "["; s; "]" ]
  | ITM_BIB_AUTO _ -> "[]"
  | ITM_BIB_CUSTOM s -> String.concat "" [ "["; s; "]" ]

let nmm_label_of_dsp_line_node_opt (dsp_line_node : t_dsp_line_node) :
    string option =
  match dsp_line_node with
  | DSP_AUTO _ -> Some "()"
  | DSP_CUSTOM s -> Some (String.concat "" [ "("; s; ")" ])
  | DSP_NONE -> None
  | DSP_TAG_AUTO _ -> Some "()"
  | DSP_TAG_CUSTOM (_, s) -> Some (String.concat "" [ "("; s; ")" ])

let nmm_label_of_node_opt (node : t_node) : string option =
  match node with
  | ABSTRACT_NODE | CH_NODE _ | SEC_NODE _ | APP_NODE _ | PAR_NODE _ | REFS_NODE
  | DSP_NODE ->
      None
  | ITM_NODE itm_node -> Some (nmm_label_of_itm_node itm_node)
  | BLT_NODE -> Some "-"
  | DSP_LINE_NODE dsp_line_node -> nmm_label_of_dsp_line_node_opt dsp_line_node
  | NTE_NODE _ -> Some "*"

let nmm_label_of_path_opt (doc_settings : t_doc_settings) (path : t_path) :
    string option =
  match path with [] -> None | hd :: _ -> nmm_label_of_node_opt hd

let nmm_insert_string (label : string) (pos : int) (s : string) : string =
  let string_list : string list = String.split_on_char '\t' s in
  let rec aux (left : string list) (count : int) (right : string list) :
      string list =
    match (right, pos = count) with
    | "" :: tl, true -> List.concat [ List.rev left; [ label ]; tl ]
    | "" :: tl, false -> aux ("" :: left) (count + 1) tl
    | hd :: tl, _ -> aux (hd :: left) count tl
    | [], _ -> List.rev left
  in
  String.concat "\t" (aux [] 0 string_list)

let nmm_insert_label (doc_settings : t_doc_settings) (path : t_path)
    (s : string) : string =
  let lbl : string =
    match nmm_label_of_path_opt doc_settings path with
    | None -> ""
    | Some (l : string) -> l
  in
  let pos : int = nmm_pos_of_label doc_settings path in
  nmm_insert_string lbl pos s

(* line breaks *)

let nmm_line_break (line_width : int) (s : string) : string list =
  Txt_utils.line_break_gen [ " " ] line_width s

let nmm_lines_of_string (doc_settings : t_doc_settings) (indent : int)
    (s : string) : string list =
  match s with
  | "" -> [ "" ]
  | _ -> (
      let line_width : int =
        doc_settings.doc_width - (indent * doc_settings.tab_length)
      in
      let lines : string list = nmm_line_break line_width s in
      let ind : string = String.make indent '\t' in
      let add_ind (t : string) : string = ind ^ t in
      match doc_settings.trim_lines with
      | true -> List.map add_ind (List.map String.trim lines)
      | false -> List.map add_ind lines)

(* preamble *)

let nmm_line_of_ts_preamble_line (doc_settings : t_doc_settings)
    (preamble_line : ts_preamble_line) : string =
  match preamble_line with Cs_preamble_line s -> "\t" ^ s

let nmm_lines_of_ts_preamble_lines (doc_settings : t_doc_settings)
    (preamble_lines : ts_preamble_lines) : string list =
  match preamble_lines with
  | Cs_preamble_lines preamble_line_list ->
      List.map (nmm_line_of_ts_preamble_line doc_settings) preamble_line_list

let nmm_lines_of_ts_preamble (doc_settings : t_doc_settings)
    (preamble : ts_preamble) : string list =
  match preamble with
  | Cs_preamble preamble_lines ->
      nmm_lines_of_ts_preamble_lines doc_settings preamble_lines

let nmm_lines_of_ts_preamble_opt (doc_settings : t_doc_settings)
    (preamble_opt : ts_preamble option) : string list =
  match preamble_opt with
  | None -> []
  | Some preamble ->
      List.concat
        [
          [ "START\tPREAMBLE" ];
          nmm_lines_of_ts_preamble doc_settings preamble;
          [ "END\tPREAMBLE"; "" ];
        ]

(* title *)

let nmm_lines_of_ts_title (doc_settings : t_doc_settings) (title : ts_title) :
    string list =
  match title with
  | Cs_title s ->
      let main_lines : string list = nmm_lines_of_string doc_settings 1 s in
      List.concat [ [ "TITLE:" ]; main_lines; [ "" ] ]

let nmm_lines_of_ts_title_opt (doc_settings : t_doc_settings)
    (title_opt : ts_title option) : string list =
  match title_opt with
  | None -> []
  | Some title -> nmm_lines_of_ts_title doc_settings title

(* authors *)

let nmm_lines_of_ts_author (doc_settings : t_doc_settings) (author : ts_author)
    : string list =
  match author with
  | Cs_author (s : string) ->
      List.concat
        [ [ "AUTHOR:" ]; nmm_lines_of_string doc_settings 1 s; [ "" ] ]

let nmm_lines_of_ts_authors (doc_settings : t_doc_settings)
    (authors : ts_authors) : string list =
  match authors with
  | Cs_authors (author_list : ts_author list) ->
      List.concat
        [
          List.concat
            (List.map (nmm_lines_of_ts_author doc_settings) author_list);
        ]

let nmm_lines_of_ts_authors_opt (doc_settings : t_doc_settings)
    (authors_opt : ts_authors option) : string list =
  match authors_opt with
  | None -> []
  | Some authors -> nmm_lines_of_ts_authors doc_settings authors

let lines_of_ts_date_custom (doc_settings : t_doc_settings)
    (date : ts_date_custom) : string list =
  match date with
  | Cs_date_custom (s : string) ->
      List.concat [ nmm_lines_of_string doc_settings 1 s; [ "" ] ]

(* date *)

let nmm_lines_of_ts_date_custom (doc_settings : t_doc_settings)
    (date : ts_date_custom) : string list =
  match date with
  | Cs_date_custom (s : string) ->
      List.concat [ [ "DATE:" ]; nmm_lines_of_string doc_settings 1 s; [ "" ] ]

let nmm_lines_of_ts_date_auto (doc_settings : t_doc_settings)
    (date : ts_date_auto) : string list =
  match date with Cs_date_auto -> [ "DATE:"; "\tauto"; "" ]

let nmm_lines_of_tu_date (doc_settings : t_doc_settings) (date : tu_date) :
    string list =
  match date with
  | Cu_date_auto d -> nmm_lines_of_ts_date_auto doc_settings d
  | Cu_date_custom d -> nmm_lines_of_ts_date_custom doc_settings d

let nmm_lines_of_tu_date_opt (doc_settings : t_doc_settings)
    (date_opt : tu_date option) : string list =
  match date_opt with
  | None -> []
  | Some date -> nmm_lines_of_tu_date doc_settings date

(* txt_lines *)

let nmm_string_of_tu_emph_unit (emph_unit : tu_emph_unit) : string =
  match emph_unit with
  | Cu_emph_unit_std (Cs_emph_unit_std s) -> s
  | Cu_emph_unit_esc (Cs_emph_unit_esc s) -> "\\" ^ s

let nmm_emph (s : string) = String.concat "" [ "*"; s; "*" ]

let nmm_string_of_ts_emph_units (emph_units : ts_emph_units) : string =
  match emph_units with
  | Cs_emph_units emph_unit_list ->
      nmm_emph
        (String.concat "" (List.map nmm_string_of_tu_emph_unit emph_unit_list))

let nmm_string_of_ts_c_ref (c_ref : ts_c_ref) : string =
  match c_ref with
  | Cs_c_ref id -> String.concat "" [ "["; string_of_tr_id id; "]" ]

let nmm_string_of_ts_nte_ref (nte_ref : ts_nte_ref) : string =
  match nte_ref with
  | Cs_nte_ref (id, _) -> String.concat "" [ "["; string_of_tr_id id; "]" ]

let rec nmm_string_of_ts_txt_units (txt_units : ts_txt_units) : string =
  match txt_units with
  | Cs_txt_units (b : tu_txt_unit list) ->
      String.concat "" (List.map nmm_string_of_tu_txt_unit b)

and nmm_string_of_ts_nte_inline (nte_inline : ts_nte_inline) : string =
  let rec aux (lst : tu_blk list) (acc : string) : string =
    match lst with
    | [] -> acc
    | hd :: tl -> (
        match hd with
        | Cu_blk_txt blk_txt -> (
            match blk_txt with
            | Cs_blk_txt txt_lines ->
                aux tl
                  (String.concat ""
                     [
                       acc;
                       nmm_string_of_ts_txt_units
                         (Cs_txt_units
                            (Common_utils.txt_units_of_ts_txt_lines txt_lines));
                     ]))
        | Cu_blk_blt _ | Cu_blk_itm _ | Cu_blk_dsp _ | Cu_blk_vrb _
        | Cu_blk_nte _ | Cu_blk_qtn _ ->
            raise (Error "only text supported in inline notes"))
  in
  match nte_inline with
  | Cs_nte_inline (blks, _) -> (
      match blks with
      | Cs_blks blk_list -> String.concat "" [ "\\NTE["; aux blk_list ""; "]" ])

and nmm_string_of_tu_txt_unit (a : tu_txt_unit) : string =
  match a with
  | Cu_txt_unit_wysiwyg (Cs_txt_unit_wysiwyg (b : string)) -> b
  | Cu_txt_unit_emph (Cs_txt_unit_emph (b : ts_emph_units)) ->
      nmm_string_of_ts_emph_units b
  | Cu_txt_unit_c_ref (Cs_txt_unit_c_ref (b : ts_c_ref)) ->
      nmm_string_of_ts_c_ref b
  | Cu_txt_unit_nte_ref (Cs_txt_unit_nte_ref (b : ts_nte_ref)) ->
      nmm_string_of_ts_nte_ref b
  | Cu_txt_unit_nte_inline (Cs_txt_unit_nte_inline (b : ts_nte_inline)) ->
      nmm_string_of_ts_nte_inline b
  | Cu_txt_unit_esc (Cs_txt_unit_esc (b : string)) -> "\\" ^ b

let nmm_lines_of_ts_txt_lines (doc_settings : t_doc_settings) (path : t_path)
    (txt_lines : ts_txt_lines) : string list =
  nmm_lines_of_string doc_settings
    (nmm_indent_of_path doc_settings path)
    (nmm_string_of_ts_txt_units
       (Cs_txt_units (Common_utils.txt_units_of_ts_txt_lines txt_lines)))

(* hdr *)

let nmm_lines_of_ts_hdr (doc_settings : t_doc_settings) (path : t_path)
    (hdr : ts_hdr) : string list =
  match hdr with
  | Cs_hdr txt_lines -> nmm_lines_of_ts_txt_lines doc_settings path txt_lines

let nmm_lines_of_ts_hdr_opt (doc_settings : t_doc_settings) (path : t_path)
    (hdr_opt : ts_hdr option) : string list =
  match hdr_opt with
  | None -> []
  | Some hdr -> nmm_lines_of_ts_hdr doc_settings path hdr

(* blk_txt *)

let nmm_lines_of_ts_blk_txt (doc_settings : t_doc_settings) (path : t_path)
    (blk_txt : ts_blk_txt) : string list =
  match blk_txt with
  | Cs_blk_txt txt_lines ->
      nmm_lines_of_ts_txt_lines doc_settings path txt_lines

(* dsp_line *)

let nmm_lines_of_tr_dsp_line (doc_settings : t_doc_settings) (path : t_path)
    (a : tr_dsp_line) : string list =
  let string_main : string =
    String.concat ""
      [
        String.make (nmm_indent_of_path doc_settings path) '\t';
        nmm_string_of_ts_txt_units a.fld_dsp_line_units;
      ]
  in
  let line_main : string = nmm_insert_label doc_settings path string_main in
  match a.fld_dsp_line_id with
  | None -> [ line_main ]
  | Some id -> [ String.concat "\t" [ line_main; string_of_tr_id id ] ]

(* blk_qtn *)

let nmm_string_of_ts_qtn_unit_emph (qtn_unit_emph : ts_qtn_unit_emph) : string =
  match qtn_unit_emph with
  | Cs_qtn_unit_emph emph_units -> nmm_string_of_ts_emph_units emph_units

let nmm_string_of_ts_qtn_unit_wysiwyg (qtn_unit_wysiwyg : ts_qtn_unit_wysiwyg) :
    string =
  match qtn_unit_wysiwyg with Cs_qtn_unit_wysiwyg s -> s

let nmm_string_of_ts_qtn_unit_esc (qtn_unit_esc : ts_qtn_unit_esc) : string =
  match qtn_unit_esc with Cs_qtn_unit_esc s -> "\\" ^ s

let nmm_string_of_tu_qtn_unit (qtn_unit : tu_qtn_unit) : string =
  match qtn_unit with
  | Cu_qtn_unit_wysiwyg qtn_unit_wysiwyg ->
      nmm_string_of_ts_qtn_unit_wysiwyg qtn_unit_wysiwyg
  | Cu_qtn_unit_emph qtn_unit_emph ->
      nmm_string_of_ts_qtn_unit_emph qtn_unit_emph
  | Cu_qtn_unit_esc qtn_unit_esc -> nmm_string_of_ts_qtn_unit_esc qtn_unit_esc

let nmm_string_of_tu_qtn_unit_list (qtn_unit_list : tu_qtn_unit list) : string =
  String.concat "" (List.map nmm_string_of_tu_qtn_unit qtn_unit_list)

let nmm_string_of_ts_qtn_units (qtn_units : ts_qtn_units) : string =
  match qtn_units with
  | Cs_qtn_units qtn_unit_list -> nmm_string_of_tu_qtn_unit_list qtn_unit_list

let nmm_string_of_qtn_line_std (qtn_line_std : ts_qtn_line_std) : string =
  match qtn_line_std with
  | Cs_qtn_line_std qtn_units -> nmm_string_of_ts_qtn_units qtn_units

let nmm_string_of_qtn_line_br (qtn_line_br : ts_qtn_line_br) : string =
  match qtn_line_br with
  | Cs_qtn_line_br qtn_units -> nmm_string_of_ts_qtn_units qtn_units

let nmm_lines_of_tu_qtn_line_list (doc_settings : t_doc_settings)
    (path : t_path) (qtn_line_list : tu_qtn_line list) : string list =
  let rec aux (lst : tu_qtn_line list) (acc : (bool * string) list) =
    match lst with
    | [] -> List.rev acc
    | lst_hd :: lst_tl -> (
        match (lst_hd, acc) with
        | Cu_qtn_line_std qtn_line_std, (acc_hd_bool, acc_hd_string) :: acc_tl
          ->
            aux lst_tl
              (( acc_hd_bool,
                 acc_hd_string ^ " " ^ nmm_string_of_qtn_line_std qtn_line_std
               )
              :: acc_tl)
        | Cu_qtn_line_std qtn_line_std, [] ->
            aux lst_tl ((false, nmm_string_of_qtn_line_std qtn_line_std) :: [])
        | Cu_qtn_line_br qtn_line_br, _ ->
            aux lst_tl ((true, nmm_string_of_qtn_line_br qtn_line_br) :: acc))
  in
  let bool_string_list : (bool * string) list = aux qtn_line_list [] in
  let lvl : int = lvl_of_path path in
  let indent : string = String.make lvl '\t' in
  let map ((b : bool), (s : string)) : string list =
    match (b, nmm_lines_of_string doc_settings (lvl + 1) s) with
    | true, hd :: tl ->
        (indent ^ "BR\t" ^ String.concat "" (String.split_on_char '\t' hd))
        :: tl
    | false, string_list -> string_list
    | true, [] -> raise (Error "nmm_lines_of_string cannot return empty list")
  in
  List.concat (List.map map bool_string_list)

let nmm_lines_of_ts_qtn_lines (doc_settings : t_doc_settings) (path : t_path)
    (qtn_lines : ts_qtn_lines) : string list =
  match qtn_lines with
  | Cs_qtn_lines qtn_line_list ->
      nmm_lines_of_tu_qtn_line_list doc_settings path qtn_line_list

let nmm_lines_of_ts_blk_qtn (doc_settings : t_doc_settings) (path : t_path)
    (blk_qtn : ts_blk_qtn) : string list =
  let indent : string =
    String.make (nmm_indent_of_path doc_settings path) '\t'
  in
  match blk_qtn with
  | Cs_blk_qtn qtn_lines ->
      List.concat
        [
          [ indent ^ "START\tQUOTATION" ];
          nmm_lines_of_ts_qtn_lines doc_settings path qtn_lines;
          [ indent ^ "END\tQUOTATION" ];
        ]

(* blk_vrb *)

let nmm_line_of_vrb_line (doc_settings : t_doc_settings) (path : t_path)
    (vrb_line : ts_vrb_line) : string =
  match vrb_line with
  | Cs_vrb_line (line : string) -> (
      let indent : string =
        String.make (nmm_indent_of_path doc_settings path) '\t'
      in
      match line with "" -> "" | _ -> String.concat "" [ indent; line ])

let nmm_lines_of_ts_vrb_lines (doc_settings : t_doc_settings) (path : t_path)
    (vrb_lines : ts_vrb_lines) : string list =
  match vrb_lines with
  | Cs_vrb_lines (vrb_line_list : ts_vrb_line list) ->
      List.map (nmm_line_of_vrb_line doc_settings path) vrb_line_list

let nmm_lines_of_ts_blk_vrb (doc_settings : t_doc_settings) (path : t_path)
    (blk_vrb : ts_blk_vrb) : string list =
  let indent : string =
    String.make (nmm_indent_of_path doc_settings path) '\t'
  in
  match blk_vrb with
  | Cs_blk_vrb (vrb_lines : ts_vrb_lines) ->
      List.concat
        [
          [ indent ^ "START\tVERBATIM" ];
          nmm_lines_of_ts_vrb_lines doc_settings path vrb_lines;
          [ indent ^ "END\tVERBATIM" ];
        ]

(* options *)

let doc_settings_of_nmm_options (options : t_nmm_options) : t_doc_settings =
  let default : t_doc_settings = doc_settings_default () in
  let options_tab_length : int =
    match options.indent with None -> default.tab_length | Some value -> value
  in
  let options_doc_width : int =
    match options.width with None -> default.doc_width | Some value -> value
  in
  {
    default with
    left_margin = 0;
    doc_width = options_doc_width;
    tab_length = options_tab_length;
    title_indent = options_tab_length;
    author_indent = options_tab_length;
    date_indent = options_tab_length;
    abstract_indent = options_tab_length;
    trim_lines = options.trim;
  }
