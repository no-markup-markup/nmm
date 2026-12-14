%{
open Doc_types

exception ERROR of string

type t_parser_env = {
  mutable blk_itm_tag_patch : tr_blk_itm -> tr_blk_itm;
  mutable c_ref_tag_patch : tu_txt_unit -> tu_txt_unit;
}

let blk_itm_tag_patch_trivial (blk_itm : tr_blk_itm) : tr_blk_itm = blk_itm
let c_ref_tag_patch_trivial (txt_unit : tu_txt_unit) : tu_txt_unit = txt_unit

let parser_env : t_parser_env = {
  blk_itm_tag_patch = blk_itm_tag_patch_trivial;
  c_ref_tag_patch = c_ref_tag_patch_trivial;
}

let scope_of_string (s : string) : tu_scope =
  match s with
  | "GBL" -> Cu_scope_gbl
  | "CH" -> Cu_scope_ch
  | "SEC" -> Cu_scope_sec
  | "PAR" -> Cu_scope_par
  | _ ->
      raise
        (ERROR (String.concat "" [ "expected GBL, CH, SEC, or PAR, got: "; s ]))

let first ((a, b) : 'a * 'b) : 'a = a
let second ((a, b) : 'a * 'b) : 'b = b

let tag_or_id_of_string (s : string) : Doc_types.tu_tag_or_id =
  match String.split_on_char ':' s with
  | [ tag; name ] ->
      Cu_tag_or_id_id
        {
          fld_id_tag = Cs_tag tag;
          fld_id_name = Cs_name name;
          fld_id_scope = None;
        }
  | [ tag; name; scope ] ->
      Cu_tag_or_id_id
        {
          fld_id_tag = Cs_tag tag;
          fld_id_name = Cs_name name;
          fld_id_scope = Some (scope_of_string scope);
        }
  | [ tag ] -> Cu_tag_or_id_tag (Cs_tag tag)
  | _ ->
      raise
        (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let id_of_string (s : string) : Doc_types.tr_id =
  match String.split_on_char ':' s with
  | [ tag; name ] ->
      {
        fld_id_tag = Cs_tag tag;
        fld_id_name = Cs_name name;
        fld_id_scope = None;
      }
  | [ tag; name; scope ] ->
      {
        fld_id_tag = Cs_tag tag;
        fld_id_name = Cs_name name;
        fld_id_scope = Some (scope_of_string scope);
      }
  | _ ->
      raise
        (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let c_ref_of_string (s : string) : Doc_types.ts_c_ref =
  let t : string = String.sub s 1 (String.length s - 2) in
  match String.split_on_char ':' t with
  | [ tag; name ] ->
      Cs_c_ref
        {
          fld_id_tag = Cs_tag tag;
          fld_id_name = Cs_name name;
          fld_id_scope = None;
        }
  | [ tag; name; scope ] ->
      Cs_c_ref
        {
          fld_id_tag = Cs_tag tag;
          fld_id_name = Cs_name name;
          fld_id_scope = Some (scope_of_string scope);
        }
  | _ ->
      raise
        (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let nte_ref_of_string_int ((s, i) : string * int) : Doc_types.ts_nte_ref =
  let t : string = String.sub s 1 (String.length s - 2) in
  match String.split_on_char ':' t with
  | [ tag; name ] ->
      Cs_nte_ref
        ( {
            fld_id_tag = Cs_tag tag;
            fld_id_name = Cs_name name;
            fld_id_scope = None;
          },
          Cs_int i )
  | [ tag; name; scope ] ->
      Cs_nte_ref
        ( {
            fld_id_tag = Cs_tag tag;
            fld_id_name = Cs_name name;
            fld_id_scope = Some (scope_of_string scope);
          },
          Cs_int i )
  | _ ->
      raise
        (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let add_author (authors_opt : ts_authors option) (author : ts_author) :
    ts_authors option =
  match authors_opt with
  | None -> Some (Cs_authors [ author ])
  | Some (Cs_authors (authors : ts_author list)) ->
      Some (Cs_authors (author :: authors))

let get_custom_string (s : string) : string =
  try
    match String.split_on_char '\t' s with
    | [ a; _ ] -> (
        match String.split_on_char '[' a with
        | [ _; b ] -> (
            match String.split_on_char ']' b with
            | lst2 -> String.concat "" lst2)
        | _ ->
            raise
              (ERROR
                 (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))
        )
    | _ ->
        raise
          (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))
  with _ ->
    raise
      (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let get_id_string (s : string) : string =
  try
    match String.split_on_char '\t' s with
    | [ a; b ] -> b
    | _ ->
        raise
          (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))
  with _ ->
    raise
      (ERROR (String.concat "" [ "unexpected string:"; " "; "\""; s; "\"" ]))

let date_of_string (s : string) : tu_date =
  match s with
  | "auto" -> Cu_date_auto Cs_date_auto
  | _ -> Cu_date_custom (Cs_date_custom s)


%}

%token                          STAR LBR RBR COLON PILCROW SECTION EOF
%token                          NL TAB NL_TAB NL_TAB_TAB NL_TAB_TAB_TAB
%token                          DASH_TAB ITM_AUTO_TAB DSP_AUTO_TAB PILCROW_NL SECTION_NL SECTION_REFS_NLS PILCROW_REFS_NLS
%token                          START_VRB VRB_LINE_EMPTY END_VRB TAB_END_VRB TAB_TAB_END_VRB TAB_TAB_TAB_END_VRB
%token                          START_QTN END_QTN BR_TAB TAB_END_QTN TAB_TAB_END_QTN TAB_TAB_TAB_END_QTN
%token                          START_PREAMBLE END_PREAMBLE
%token                          TITLE_COLON_NL_TAB AUTHOR_COLON_NL_TAB DATE_COLON_NL_TAB ABSTRACT_COLON_NL_TAB
%token <string>                 VRB_LINE PREAMBLE_LINE
%token <string>                 ESC_CHAR
%token <string>                 TXT C_REF
%token <string>                 DSP_ID
%token <string>                 CH_TAG_OR_ID_NL SECTION_SPACES_TAG_OR_ID_NL PILCROW_SPACES_TAG_OR_ID_NL PILCROW_SPACES_RPT_SPACES_ID_NL
%token <string>                 ITM_CUSTOM_TAB DSP_CUSTOM_TAB ITM_AUTO_TAB_ID ITM_CUSTOM_TAB_ID STAR_TAB_ID
%token <string * int>           NTE_REF
%token <int>                    NTE_LBR

%type <Doc_types.tr_doc>        main

%start main

%%
main:
  | doc EOF                                       { $1 : tr_doc }
  | NL main                                       { $2 : tr_doc }
;

doc:
  | doc_main                                      {
                                                    {
                                                      fld_doc_preamble = None;
                                                      fld_doc_title = None;
                                                      fld_doc_authors = None;
                                                      fld_doc_date = None;
                                                      fld_doc_abstract = None;
                                                      fld_doc_main = $1;
                                                      fld_doc_refs = None;
                                                    } : tr_doc 
                                                  }
  | doc_preamble nls doc                          {
                                                    { 
                                                      $3 with
                                                      fld_doc_preamble = Some $1
                                                    } : tr_doc 
                                                  }
  | doc_title nls doc                             { 
                                                    {
                                                      $3 with
                                                      fld_doc_title = Some $1
                                                    } : tr_doc 
                                                   }
  | doc_author nls doc                            {
                                                    {
                                                      $3 with
                                                      fld_doc_authors = add_author $3.fld_doc_authors $1;
                                                    } : tr_doc 
                                                   }
  | doc_date nls doc                              {
                                                    {
                                                      $3 with
                                                      fld_doc_date = Some $1;
                                                    } : tr_doc 
                                                  }
  | doc_abstract nls doc                          {
                                                    {
                                                      $3 with 
                                                      fld_doc_abstract = Some $1;
                                                    } : tr_doc 
                                                  }
  | doc_main doc_refs                             {
                                                    {
                                                      fld_doc_preamble = None;
                                                      fld_doc_title = None;
                                                      fld_doc_authors = None;
                                                      fld_doc_date = None;
                                                      fld_doc_abstract = None;
                                                      fld_doc_main = $1;
                                                      fld_doc_refs = Some $2;
                                                    } : tr_doc 
                                                  }
;


doc_preamble:
  | START_PREAMBLE preamble_lines END_PREAMBLE    { (Cs_preamble (Cs_preamble_lines $2)) : ts_preamble }
  | START_PREAMBLE END_PREAMBLE                   { (Cs_preamble (Cs_preamble_lines [])) : ts_preamble }
;

preamble_lines:
  | preamble_line                                 { $1 :: [] : ts_preamble_line list }
  | preamble_line preamble_lines                  { $1 :: $2 : ts_preamble_line list }
;

preamble_line:
  | PREAMBLE_LINE                                 { Cs_preamble_line $1 : ts_preamble_line }
;

doc_title:
  | TITLE_COLON_NL_TAB lines                      { (Cs_title $2) : ts_title }
;

doc_author:
  | AUTHOR_COLON_NL_TAB lines                     { (Cs_author $2) : ts_author }
;

doc_date:
  | DATE_COLON_NL_TAB lines                       { (date_of_string $2) : tu_date }
;

doc_abstract:
  | ABSTRACT_COLON_NL_TAB blks1                   { (Cs_abstract (Cs_blks $2)) : ts_abstract }
;

doc_refs:
  | SECTION_REFS_NLS blks0                        { (Cs_refs (Cs_blks $2)) : ts_refs }
  | PILCROW_REFS_NLS blks0                        { (Cs_refs (Cs_blks $2)) : ts_refs }
;

lines:
  | line                                          { $1 : string }
  | line NL_TAB lines                             { ($1 ^ " " ^ $3) : string }
;

line:
  | txt                                           { $1 : string }
  | txt line                                      { ($1 ^ $2) : string }
;

doc_main:
  |chs                                            { (Cu_doc_main_chs (Cs_chs $1)):tu_doc_main }
  |secs                                           { (Cu_doc_main_secs (Cs_secs $1)):tu_doc_main }
  |pars                                           { (Cu_doc_main_pars (Cs_pars $1)):tu_doc_main }
  |blks0                                          { (Cu_doc_main_blks (Cs_blks $1)):tu_doc_main }
  |special_blks0                                  { (Cu_doc_main_blks (Cs_blks $1)):tu_doc_main }
  |crazy_blks0                                    { (Cu_doc_main_blks (Cs_blks $1)):tu_doc_main }
;

chs:
  |ch                                             { ($1::[]):tr_ch list }
  |ch chs                                         { ($1::$2):tr_ch list }
;

secs:
  |sec                                            { ($1::[]):tr_sec list }
  |sec secs                                       { ($1::$2):tr_sec list }
;

ch:
  |ch_nl ch_main                                  { {fld_ch_tag_or_id=Some $1;fld_ch_hdr=None;fld_ch_main=$2}:tr_ch }
  |ch_nl hdr ch_main                              { {fld_ch_tag_or_id=Some $1;fld_ch_hdr=Some $2;fld_ch_main=$3}:tr_ch }
;

ch_main:
  |nls secs                                       { (Cu_secs_pars_or_blks_secs (Cs_secs $2)):tu_secs_pars_or_blks }
  |nls pars                                       { (Cu_secs_pars_or_blks_pars (Cs_pars $2)):tu_secs_pars_or_blks }
  |nls blks0                                      { (Cu_secs_pars_or_blks_blks (Cs_blks $2)):tu_secs_pars_or_blks }
  |special_blks0                                  { (Cu_secs_pars_or_blks_blks (Cs_blks $1)):tu_secs_pars_or_blks }
  |nls special_blks0                              { (Cu_secs_pars_or_blks_blks (Cs_blks $2)):tu_secs_pars_or_blks }
;

sec:
  |section_nl sec_main                            { {fld_sec_tag_or_id=None;fld_sec_hdr=None;fld_sec_main=$2}:tr_sec }
  |section_spaces_tag_or_id_nl sec_main           { {fld_sec_tag_or_id=Some $1;fld_sec_hdr=None;fld_sec_main=$2}:tr_sec }
  |section_nl hdr sec_main                        { {fld_sec_tag_or_id=None;fld_sec_hdr=Some $2;fld_sec_main=$3}:tr_sec }
  |section_spaces_tag_or_id_nl hdr sec_main       { {fld_sec_tag_or_id=Some $1;fld_sec_hdr=Some $2;fld_sec_main=$3}:tr_sec }
;

sec_main:
  |nls pars                                       { (Cu_pars_or_blks_pars (Cs_pars $2)):tu_pars_or_blks }
  |nls blks0                                      { (Cu_pars_or_blks_blks (Cs_blks $2)):tu_pars_or_blks }
  |special_blks0                                  { (Cu_pars_or_blks_blks (Cs_blks $1)):tu_pars_or_blks }
  |nls special_blks0                              { (Cu_pars_or_blks_blks (Cs_blks $2)):tu_pars_or_blks }
;

pars:
  |par                                            { ($1::[]):tu_par list }
  |par pars                                       { ($1::$2):tu_par list }
;

par:
  |pilcrow_nl par_main                            { Cu_par_std {fld_par_tag_or_id=None;fld_par_hdr=None;fld_par_main=$2}:tu_par }
  |pilcrow_spaces_tag_or_id_nl par_main           { Cu_par_std {fld_par_tag_or_id=Some $1;fld_par_hdr=None;fld_par_main=$2}:tu_par }
  |pilcrow_nl hdr par_main                        { Cu_par_std {fld_par_tag_or_id=None;fld_par_hdr=Some $2;fld_par_main=$3}:tu_par }
  |pilcrow_spaces_tag_or_id_nl hdr par_main       { Cu_par_std {fld_par_tag_or_id=Some $1;fld_par_hdr=Some $2;fld_par_main=$3}:tu_par }
  |pilcrow_spaces_rpt_spaces_id_nl nls            { Cu_par_rpt $1 : tu_par }
;

par_main:
  |nls blks0                                      { Cs_blks $2:ts_blks }
  |special_blks0                                  { Cs_blks $1:ts_blks }
  |nls special_blks0                              { Cs_blks $2:ts_blks }
;

hdr:
  |txt_lines0                                     { (Cs_hdr (Cs_txt_lines $1)):ts_hdr }
;

nls:
  |NL                                             { }
  |NL nls                                         { }
;


/* ************* Level 0 ************ */

blks0:
  |blk0                                           { ($1::[]):tu_blk list }
  |blk0 lb0 blks0                                 { ($1::$3):tu_blk list }
  |weird_blks0                                    { $1:tu_blk list }
;

weird_blks0:
  |blk_txt0 special_blks0                         { (Cu_blk_txt $1)::$2 : tu_blk list }
  |blk_dsp0 special_blks0                         { (Cu_blk_dsp $1)::$2 : tu_blk list }
;

special_blks0:
  |lb1 special_blk_dsp0                           { (Cu_blk_dsp $2)::[] : tu_blk list }
  |lb1 special_blk_dsp0 lb0 blks0                 { (Cu_blk_dsp $2)::$4 : tu_blk list }
  |lb1 special_blk_dsp0 special_blks0             { (Cu_blk_dsp $2)::$3 : tu_blk list }
;

crazy_blks0:
  |TAB special_blk_dsp0                           { (Cu_blk_dsp $2)::[] : tu_blk list }
  |TAB special_blk_dsp0 lb0 blks0                 { (Cu_blk_dsp $2)::$4 : tu_blk list }
  |TAB special_blk_dsp0 special_blks0             { (Cu_blk_dsp $2)::$3 : tu_blk list }
;

blk0:
  |blk_txt0                                       { Cu_blk_txt $1:tu_blk }
  |blk_blt0                                       { Cu_blk_blt $1:tu_blk }
  |blk_itm0                                       { Cu_blk_itm (parser_env.blk_itm_tag_patch $1):tu_blk }
  |blk_dsp0                                       { Cu_blk_dsp $1:tu_blk }
  |blk_vrb0                                       { Cu_blk_vrb $1:tu_blk }
  |blk_qtn0                                       { Cu_blk_qtn $1:tu_blk }
  |blk_nte0                                       { Cu_blk_nte $1:tu_blk }
  |blk0 NL                                        { $1 : tu_blk }
;

blk_txt0:
  |txt_lines0                                     { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines0:
  |txt_line0 NL                                   { $1 :: [] : ts_txt_line list }
  |txt_line0 lb0 txt_lines0                       { $1 :: $3 : ts_txt_line list }
;

txt_line0:
  |txt_units0                                     { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units0:
  |txt_unit0                                      { ($1::[]):tu_txt_unit list }
  |txt_unit0 txt_units0                           { ($1::$2):tu_txt_unit list }
;

txt_unit0:
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph0                                 { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_nte_inline0                           { Cu_txt_unit_nte_inline $1 : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;

txt_unit_emph0:
  |STAR emph_units0 STAR                          { Cs_txt_unit_emph (Cs_emph_units $2) : ts_txt_unit_emph }
;

emph_units0:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units0                          { $1::$2 : tu_emph_unit list }
  |emph_unit lb0 emph_units0                      { ($1::(Cu_emph_unit_std (Cs_emph_unit_std " "))::$3) : tu_emph_unit list }
 ;


blk_blt0:
  |dash_tab blks1                                 { (Cs_blk_blt (Cs_blks $2)):ts_blk_blt }
;

blk_itm0:
  |itm_lbl_tab blks1                              { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $2}:tr_blk_itm }
  |itm_lbl_tab lb1 blks1                          { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
  |itm_lbl_tab_id tab1 blks1                       { {fld_blk_itm_lbl=first $1;fld_blk_itm_tag_or_id=Some (second $1);fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
;

blk_dsp0:
  |dsp_lines0                                     { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

special_blk_dsp0:
  |special_dsp_lines0                             { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
  |special_blk_dsp0 NL                            { $1 : ts_blk_dsp }
;

dsp_lines0:
  |dsp_line NL                                    { ($1::[]):tr_dsp_line list }
  |dsp_line lb0 dsp_lines0                        { ($1::$3):tr_dsp_line list }
  |dsp_line lb1 special_dsp_lines0                { ($1::$3):tr_dsp_line list }
;

special_dsp_lines0:
  |no_lbl_dsp_line NL                             { ($1::[]):tr_dsp_line list }
  |no_lbl_dsp_line lb1 special_dsp_lines0         { ($1::$3):tr_dsp_line list }
  |no_lbl_dsp_line lb0 dsp_lines0                 { ($1::$3):tr_dsp_line list }
;

blk_vrb0:
  |START_VRB vrb_lines0 END_VRB                   { (Cs_blk_vrb (Cs_vrb_lines $2)):ts_blk_vrb }
;

vrb_lines0:
  |vrb_line0                                      { ($1::[]) : ts_vrb_line list }
  |vrb_line0 vrb_lines0                           { ($1::$2) : ts_vrb_line list }
;

vrb_line0:
  |VRB_LINE                                       { Cs_vrb_line $1 : ts_vrb_line }
  |VRB_LINE_EMPTY                                 { Cs_vrb_line "" : ts_vrb_line }
;

blk_qtn0:
  |START_QTN qtn_lines0 END_QTN                   { (Cs_blk_qtn (Cs_qtn_lines $2)):ts_blk_qtn }
;

qtn_lines0:
  |qtn_line0 nls                                  { $1::[] : tu_qtn_line list }
  |qtn_line0 nls qtn_lines0                       { $1::$3 : tu_qtn_line list }
;

qtn_line0:
  |qtn_line_std0                                  { Cu_qtn_line_std $1 : tu_qtn_line }
  |qtn_line_br0                                   { Cu_qtn_line_br $1 : tu_qtn_line }
;

qtn_line_std0:
  |TAB qtn_units0                                 { Cs_qtn_line_std (Cs_qtn_units $2) : ts_qtn_line_std }
;

qtn_line_br0:
  |BR_TAB qtn_units0                              { Cs_qtn_line_br (Cs_qtn_units $2) : ts_qtn_line_br }
  |BR_TAB                                         { Cs_qtn_line_br (Cs_qtn_units []) : ts_qtn_line_br }
;

qtn_units0:
  |qtn_unit0                                      { ($1::[]):tu_qtn_unit list }
  |qtn_unit0 qtn_units0                           { ($1::$2):tu_qtn_unit list }
;

qtn_unit0:
  |qtn_unit_wysiwyg                               { Cu_qtn_unit_wysiwyg $1 : tu_qtn_unit }
  |qtn_unit_emph0                                 { Cu_qtn_unit_emph $1 : tu_qtn_unit }
  |qtn_unit_esc                                   { Cu_qtn_unit_esc $1 : tu_qtn_unit }
;

qtn_unit_emph0:
  |STAR emph_units_qtn0 STAR                      { Cs_qtn_unit_emph (Cs_emph_units $2) : ts_qtn_unit_emph }
;

emph_units_qtn0:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units_qtn0                      { ($1::$2) : tu_emph_unit list }
  |NL tab1 emph_units_qtn0                        { (Cu_emph_unit_std (Cs_emph_unit_std " "))::$3 : tu_emph_unit list }
 ;

blk_nte0:
  |star_tab_id lb1 blks1                          { { fld_blk_nte_id=$1; fld_blk_nte_main=Cs_blks $3} : tr_blk_nte }
;

lb0:
  |NL                                             { }
;

/* inline notes */

txt_unit_nte_inline0:
  |nte_inline0                                    { Cs_txt_unit_nte_inline $1 : ts_txt_unit_nte_inline }
;

nte_inline0:
  |nte_inline_long0                               { $1 : ts_nte_inline}
  |nte_inline_short0                              { $1 : ts_nte_inline}
;

nte_inline_long0:
  |NTE_LBR lb1 blks1 RBR                          { Cs_nte_inline (Cs_blks $3, Cs_int $1) : ts_nte_inline}
;

nte_inline_short0:
  |NTE_LBR blk_txt_nte0 RBR                        { Cs_nte_inline (Cs_blks [Cu_blk_txt $2], Cs_int $1) : ts_nte_inline}
;

blk_txt_nte0:
  |txt_lines_nte0                                  { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines_nte0:
  |txt_line_nte0                                   { ($1::[]):ts_txt_line list }
;

txt_line_nte0:
  |txt_units_nte0                                  { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units_nte0:
  |txt_unit_nte0                                   { $1 :: [] : tu_txt_unit list }
  |txt_unit_nte0 lb0 txt_units_nte0                { $1 :: (Cu_txt_unit_wysiwyg (Cs_txt_unit_wysiwyg " ")):: $3 : tu_txt_unit list }
  |txt_unit_nte0 txt_units_nte0                    { $1 :: $2 : tu_txt_unit list }
;

txt_unit_nte0:
  |txt_unit_wysiwyg_nte                            { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph0                                  { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;




/* ************* General recipe for n>0: ***********************************************

blks(n):
  |blk(n)                                           { ($1::[]):tu_blk list }
  |blk(n) lb(n) blks(n)                             { ($1::$3):tu_blk list }
  |weird_blks(n)                                    { $1:tu_blk list }
;

weird_blks(n):
  |blk_txt(n) special_blks(n)                         { (Cu_blk_txt $1)::$2 : tu_blk list }
  |blk_dsp(n) special_blks(n)                         { (Cu_blk_dsp $1)::$2 : tu_blk list }
;

special_blks(n):
  |lb(n+1) special_blk_dsp(n)                           { (Cu_blk_dsp $2)::[] : tu_blk list }
  |lb(n+1) special_blk_dsp(n) lb(n) blks(n)             { (Cu_blk_dsp $2)::$4 : tu_blk list }
  |lb(n+1) special_blk_dsp(n) special_blks(n)           { (Cu_blk_dsp $2)::$3 : tu_blk list }
;

blk(n):
  |blk_txt(n)                                       { Cu_blk_txt $1 : tu_blk }
  |blk_blt(n)                                       { Cu_blk_blt $1 : tu_blk }
  |blk_itm(n)                                       { Cu_blk_itm (parser_env.blk_itm_tag_patch $1) : tu_blk }
  |blk_dsp(n)                                       { Cu_blk_dsp $1 : tu_blk }
  |blk_vrb(n)                                       { Cu_blk_vrb $1 : tu_blk }
  |blk_qtn(n)                                       { Cu_blk_qtn $1 : tu_blk }
  |blk_nte(n)                                       { Cu_blk_nte $1 : tu_blk }
;

blk_txt(n):
  |txt_lines(n)                                           { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines(n):
  |txt_line(n) NL                                         { $1 :: [] : ts_txt_line list }
  |txt_line(n) lb(n) txt_lines(n)                         { $1 :: $3 : ts_txt_line list }
;

txt_line(n):
  |txt_units(n)                                           { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units(n):
  |txt_unit(n)                                            { ($1::[]):tu_txt_unit list }
  |txt_unit(n) txt_units(n)                               { ($1::$2):tu_txt_unit list }
;

txt_unit(n):
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph(n)                               { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_nte_inline(n)                         { Cu_txt_unit_nte_inline $1 : tu_txt_unit }
;

txt_unit_emph(n):
  |STAR emph_txt1 STAR                            { Cs_txt_unit_emph $2 : ts_txt_unit_emph }
;

nte_inline(n):
  |nte_inline_short                                       { $1 : ts_nte_inline}
  |nte_inline_long(n)                                     { $1 : ts_nte_inline}
;

nte_inline_long(n):
  |NTE_LBR lb(n+1) blks(n+1) RBR                          { Cs_nte_inline (Cs_blks $3, Cs_int $1) : ts_nte_inline}
;

emph_txt(n):
  |emph_txt                                               { $1:string }
  |emph_txt lb(n) emph_txt(n)                             { ($1 ^ " " ^ $3):string }
;

blk_blt(n):
  |dash_tab blks(n+1)                                     { (Cs_blk_blt (Cs_blks $2)):ts_blk_blt }
;

blk_itm(n):
  |itm_lbl_tab blks(n+1)                                  { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $2}:tr_blk_itm }
  |itm_lbl_tab lb(n+1) blks(n+1)                          { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
  |itm_lbl_tab itm_id tab(n+1) blks(n+1)                   { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=Some $2;fld_blk_itm_main=Cs_blks $4}:tr_blk_itm }
;

blk_dsp(n):
  |dsp_lines(n)                                           { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

special_blk_dsp(n):
  |special_dsp_lines(n)                                   { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

dsp_lines(n):
  |dsp_line NL                                            { ($1::[]):tr_dsp_line list }
  |dsp_line lb(n) dsp_lines(n)                            { ($1::$3):tr_dsp_line list }
  |dsp_line lb(n+1) special_dsp_lines(n)                  { ($1::$3):tr_dsp_line list }
;

special_dsp_lines(n):
  |no_lbl_dsp_line NL                                     { ($1::[]):tr_dsp_line list }
  |no_lbl_dsp_line lb(n+1) special_dsp_lines(n)           { ($1::$3):tr_dsp_line list }
  |no_lbl_dsp_line lb(n) dsp_lines(n)                     { ($1::$3):tr_dsp_line list }
;

blk_vrb(n):
  |START_VRB vrb_lines(n) end_vrb(n)                      { (Cs_blk_vrb (Cs_vrb_lines $2)):ts_blk_vrb }
;

vrb_lines(n):
  |vrb_line(n)                                            { ($1::[]) : ts_vrb_line list }
  |vrb_line(n) vrb_lines(n)                               { ($1::$2) : ts_vrb_line list }
;

vrb_line(n):
  |tab(n) VRB_LINE NL                                     { Cs_vrb_line $2 : ts_vrb_line }
  |VRB_LINE_EMPTY                                         { Cs_vrb_line "" : ts_vrb_line }
;

end_vrb(n):
  |TAB_end_vrb(n-1)                                       { }
;

blk_qtn(n):
  |START_QTN qtn_lines(n) end_qtn(n)             { (Cs_blk_qtn (Cs_qtn_lines $2)):ts_blk_qtn }
;

qtn_lines(n):
  |qtn_line(n) nls                                { $1::[] : tu_qtn_line list }
  |qtn_line(n) nls qtn_lines(n)                   { $1::$3 : tu_qtn_line list }
;

qtn_line(n):
  |qtn_line_std(n)                                { Cu_qtn_line_std $1 : tu_qtn_line }
  |qtn_line_br(n)                                 { Cu_qtn_line_br $1 : tu_qtn_line }
;

qtn_line_std(n):
  |tab(n) TAB qtn_units(n)                        { Cs_qtn_line_std (Cs_qtn_units $3) : ts_qtn_line_std }
;

qtn_line_br(n):
  |tab(n) BR_TAB qtn_units(n)                     { Cs_qtn_line_br (Cs_qtn_units $3) : ts_qtn_line_br }
  |tab(n) BR_TAB                                  { Cs_qtn_line_br (Cs_qtn_units []) : ts_qtn_line_br }
;

qtn_units(n):
  |qtn_unit(n)                                    { ($1::[]):tu_qtn_unit list }
  |qtn_unit(n) qtn_units(n)                       { ($1::$2):tu_qtn_unit list }
;

qtn_unit(n):
  |qtn_unit_wysiwyg                               { Cu_qtn_unit_wysiwyg $1 : tu_qtn_unit }
  |qtn_unit_emph(n)                               { Cu_qtn_unit_emph $1 : tu_qtn_unit }
;

qtn_unit_emph(n):
  |STAR qtn_emph_txt(n) STAR                      { Cs_qtn_unit_emph $2:ts_qtn_unit_emph }
;

qtn_emph_txt(n):
  |emph_txt                                       { $1 : string }
  |emph_txt NL tab(n) TAB qtn_emph_txt(n)         { $1 ^ " " ^ $5 : string }
;

tab(n):
  |tab(n-1) TAB                                   { }
;

end_qtn(n):
  |TAB_end_qtn(n-1)                               { }
;

blk_nte(n):
  |star_tab_id lb(n+1) blks(n+1)                  { { fld_blk_nte_id=$1; fld_blk_nte_main=Cs_blks $3} : tr_blk_nte }
;

lb(n):
  |lb(n-1)_TAB                                    { }
;

********************************************************************************* */

/* ************* Level 1 ************ */

blks1:
  |blk1                                           { ($1::[]):tu_blk list }
  |blk1 lb1 blks1                                 { ($1::$3):tu_blk list }
  |weird_blks1                                    { $1:tu_blk list }
;

weird_blks1:
  |blk_txt1 special_blks1                         { (Cu_blk_txt $1)::$2 : tu_blk list }
  |blk_dsp1 special_blks1                         { (Cu_blk_dsp $1)::$2 : tu_blk list }
;

special_blks1:
  |lb2 special_blk_dsp1                           { (Cu_blk_dsp $2)::[] : tu_blk list }
  |lb2 special_blk_dsp1 lb1 blks1                 { (Cu_blk_dsp $2)::$4 : tu_blk list }
  |lb2 special_blk_dsp1 special_blks1             { (Cu_blk_dsp $2)::$3 : tu_blk list }
;

blk1:
  |blk_txt1                                       { Cu_blk_txt $1 : tu_blk }
  |blk_blt1                                       { Cu_blk_blt $1 : tu_blk }
  |blk_itm1                                       { Cu_blk_itm (parser_env.blk_itm_tag_patch $1) : tu_blk }
  |blk_dsp1                                       { Cu_blk_dsp $1 : tu_blk }
  |blk_vrb1                                       { Cu_blk_vrb $1 : tu_blk }
  |blk_qtn1                                       { Cu_blk_qtn $1 : tu_blk }
  |blk_nte1                                       { Cu_blk_nte $1 : tu_blk }
;

blk_txt1:
  |txt_lines1                                     { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines1:
  |txt_line1 NL                                   { $1 :: [] : ts_txt_line list }
  |txt_line1 lb1 txt_lines1                       { $1 :: $3 : ts_txt_line list }
;

txt_line1:
  |txt_units1                                     { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units1:
  |txt_unit1                                      { ($1::[]):tu_txt_unit list }
  |txt_unit1 txt_units1                           { ($1::$2):tu_txt_unit list }
;

txt_unit1:
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph1                                 { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_nte_inline1                           { Cu_txt_unit_nte_inline $1 : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;

txt_unit_emph1:
  |STAR emph_units1 STAR                          { Cs_txt_unit_emph (Cs_emph_units $2) : ts_txt_unit_emph }
;

emph_units1:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units1                          { $1::$2 : tu_emph_unit list }
  |emph_unit lb1 emph_units1                      { ($1::(Cu_emph_unit_std (Cs_emph_unit_std " "))::$3) : tu_emph_unit list }
 ;

blk_blt1:
  |dash_tab blks2                                 { (Cs_blk_blt (Cs_blks $2)):ts_blk_blt }
;

blk_itm1:
  |itm_lbl_tab blks2                              { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $2}:tr_blk_itm }
  |itm_lbl_tab lb2 blks2                          { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
  |itm_lbl_tab_id tab2 blks2                      { {fld_blk_itm_lbl=first $1;fld_blk_itm_tag_or_id=Some (second $1);fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
;

blk_dsp1:
  |dsp_lines1                                     { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

special_blk_dsp1:
  |special_dsp_lines1                             { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

dsp_lines1:
  |dsp_line NL                                    { ($1::[]):tr_dsp_line list }
  |dsp_line lb1 dsp_lines1                        { ($1::$3):tr_dsp_line list }
  |dsp_line lb2 special_dsp_lines1                { ($1::$3):tr_dsp_line list }
;

special_dsp_lines1:
  |no_lbl_dsp_line NL                             { ($1::[]):tr_dsp_line list }
  |no_lbl_dsp_line lb2 special_dsp_lines1         { ($1::$3):tr_dsp_line list }
  |no_lbl_dsp_line lb1 dsp_lines1                 { ($1::$3):tr_dsp_line list }
;

blk_vrb1:
  |START_VRB vrb_lines1 end_vrb1                  { (Cs_blk_vrb (Cs_vrb_lines $2)):ts_blk_vrb }
;

vrb_lines1:
  |vrb_line1                                      { ($1::[]) : ts_vrb_line list }
  |vrb_line1 vrb_lines1                           { ($1::$2) : ts_vrb_line list }
;

vrb_line1:
  |tab1 VRB_LINE                                  { Cs_vrb_line $2 : ts_vrb_line }
  |VRB_LINE_EMPTY                                 { Cs_vrb_line "" : ts_vrb_line }
;

end_vrb1:
  |TAB_END_VRB                                    { }
;

blk_qtn1:
  |START_QTN qtn_lines1 end_qtn1                  { (Cs_blk_qtn (Cs_qtn_lines $2)):ts_blk_qtn }
;

qtn_lines1:
  |qtn_line1 nls                                  { $1::[] : tu_qtn_line list }
  |qtn_line1 nls qtn_lines1                       { $1::$3 : tu_qtn_line list }
;

qtn_line1:
  |qtn_line_std1                                  { Cu_qtn_line_std $1 : tu_qtn_line }
  |qtn_line_br1                                   { Cu_qtn_line_br $1 : tu_qtn_line }
;

qtn_line_std1:
  |tab1 TAB qtn_units1                            { Cs_qtn_line_std (Cs_qtn_units $3) : ts_qtn_line_std }
;

qtn_line_br1:
  |tab1 BR_TAB qtn_units1                         { Cs_qtn_line_br (Cs_qtn_units $3) : ts_qtn_line_br }
  |tab1 BR_TAB                                    { Cs_qtn_line_br (Cs_qtn_units []) : ts_qtn_line_br }
;

qtn_units1:
  |qtn_unit1                                      { ($1::[]):tu_qtn_unit list }
  |qtn_unit1 qtn_units1                           { ($1::$2):tu_qtn_unit list }
;

qtn_unit1:
  |qtn_unit_wysiwyg                               { Cu_qtn_unit_wysiwyg $1 : tu_qtn_unit }
  |qtn_unit_emph1                                 { Cu_qtn_unit_emph $1 : tu_qtn_unit }
  |qtn_unit_esc                                   { Cu_qtn_unit_esc $1 : tu_qtn_unit }
;

qtn_unit_emph1:
  |STAR emph_units_qtn1 STAR                      { Cs_qtn_unit_emph (Cs_emph_units $2) : ts_qtn_unit_emph }
;

emph_units_qtn1:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units_qtn1                      { ($1::$2) : tu_emph_unit list }
  |NL tab2 emph_units_qtn1                        { (Cu_emph_unit_std (Cs_emph_unit_std " "))::$3 : tu_emph_unit list }
 ;

tab1:
  |TAB                                            { }
;

end_qtn1:
  |TAB_END_QTN                                    { }
;

blk_nte1:
  |star_tab_id lb2 blks2                          { { fld_blk_nte_id=$1; fld_blk_nte_main=Cs_blks $3} : tr_blk_nte }
;


lb1:
  |NL_TAB                                         { }
;

/* inline notes */

txt_unit_nte_inline1:
  |nte_inline1                                    { Cs_txt_unit_nte_inline $1 : ts_txt_unit_nte_inline }
;

nte_inline1:
  |nte_inline_long1                               { $1 : ts_nte_inline}
  |nte_inline_short1                              { $1 : ts_nte_inline}
;

nte_inline_long1:
  |NTE_LBR lb2 blks2 RBR                          { Cs_nte_inline (Cs_blks $3, Cs_int $1) : ts_nte_inline}
;

nte_inline_short1:
  |NTE_LBR blk_txt_nte1 RBR                        { Cs_nte_inline (Cs_blks [Cu_blk_txt $2], Cs_int $1) : ts_nte_inline}
;

blk_txt_nte1:
  |txt_lines_nte1                                  { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines_nte1:
  |txt_line_nte1                                   { ($1::[]):ts_txt_line list }
;

txt_line_nte1:
  |txt_units_nte1                                  { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units_nte1:
  |txt_unit_nte1                                   { $1 :: [] : tu_txt_unit list }
  |txt_unit_nte1 lb1 txt_units_nte1                { $1 :: (Cu_txt_unit_wysiwyg (Cs_txt_unit_wysiwyg " ")):: $3 : tu_txt_unit list }
  |txt_unit_nte1 txt_units_nte1                    { $1 :: $2 : tu_txt_unit list }
;

txt_unit_nte1:
  |txt_unit_wysiwyg_nte                            { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph1                                  { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;



/* ************* Level 2 ************ */

blks2:
  |blk2                                           { ($1::[]):tu_blk list }
  |blk2 lb2 blks2                                 { ($1::$3):tu_blk list }
  |weird_blks2                                    { $1:tu_blk list }
;

weird_blks2:
  |blk_txt2 special_blks2                         { (Cu_blk_txt $1)::$2 : tu_blk list }
  |blk_dsp2 special_blks2                         { (Cu_blk_dsp $1)::$2 : tu_blk list }
;

special_blks2:
  |lb3 special_blk_dsp2                           { (Cu_blk_dsp $2)::[] : tu_blk list }
  |lb3 special_blk_dsp2 lb2 blks2                 { (Cu_blk_dsp $2)::$4 : tu_blk list }
  |lb3 special_blk_dsp2 special_blks2             { (Cu_blk_dsp $2)::$3 : tu_blk list }
;

blk2:
  |blk_txt2                                       { (Cu_blk_txt $1):tu_blk }
  |blk_blt2                                       { (Cu_blk_blt $1):tu_blk }
  |blk_itm2                                       { (Cu_blk_itm (parser_env.blk_itm_tag_patch $1)):tu_blk }
  |blk_dsp2                                       { (Cu_blk_dsp $1):tu_blk }
  |blk_vrb2                                       { (Cu_blk_vrb $1):tu_blk }
  |blk_qtn2                                       { Cu_blk_qtn $1 : tu_blk }
  |blk_nte2                                       { Cu_blk_nte $1 : tu_blk }
;

blk_txt2:
  |txt_lines2                                     { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines2:
  |txt_line2 NL                                   { $1 :: [] : ts_txt_line list }
  |txt_line2 lb2 txt_lines2                       { $1 :: $3 : ts_txt_line list }
;

txt_line2:
  |txt_units2                                     { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units2:
  |txt_unit2                                      { ($1::[]):tu_txt_unit list }
  |txt_unit2 txt_units2                           { ($1::$2):tu_txt_unit list }
;

txt_unit2:
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph2                                 { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_nte_inline2                           { Cu_txt_unit_nte_inline $1 : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;

txt_unit_emph2:
  |STAR emph_units2 STAR                          { Cs_txt_unit_emph (Cs_emph_units $2) : ts_txt_unit_emph }
;

emph_units2:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units2                          { $1::$2 : tu_emph_unit list }
  |emph_unit lb2 emph_units2                      { ($1::(Cu_emph_unit_std (Cs_emph_unit_std " "))::$3) : tu_emph_unit list }
 ;


blk_blt2:
  |dash_tab blks3                                 { (Cs_blk_blt (Cs_blks $2)):ts_blk_blt }
;

blk_itm2:
  |itm_lbl_tab blks3                              { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $2}:tr_blk_itm }
  |itm_lbl_tab lb3 blks3                          { {fld_blk_itm_lbl=$1;fld_blk_itm_tag_or_id=None;fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
  |itm_lbl_tab_id tab3 blks3                      { {fld_blk_itm_lbl=first $1;fld_blk_itm_tag_or_id=Some (second $1);fld_blk_itm_main=Cs_blks $3}:tr_blk_itm }
;

blk_dsp2:
  |dsp_lines2                                     { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

special_blk_dsp2:
  |special_dsp_lines2                             { (Cs_blk_dsp (Cs_dsp_lines $1)):ts_blk_dsp }
;

dsp_lines2:
  |dsp_line NL                                    { ($1::[]):tr_dsp_line list }
  |dsp_line lb2 dsp_lines2                        { ($1::$3):tr_dsp_line list }
  |dsp_line lb3 special_dsp_lines2                { ($1::$3):tr_dsp_line list }
;

special_dsp_lines2:
  |no_lbl_dsp_line NL                             { ($1::[]):tr_dsp_line list }
  |no_lbl_dsp_line lb3 special_dsp_lines2         { ($1::$3):tr_dsp_line list }
  |no_lbl_dsp_line lb2 dsp_lines2                 { ($1::$3):tr_dsp_line list }
;

blk_vrb2:
  |START_VRB vrb_lines2 end_vrb2                  { (Cs_blk_vrb (Cs_vrb_lines $2)):ts_blk_vrb }
;

vrb_lines2:
  |vrb_line2                                      { ($1::[]) : ts_vrb_line list }
  |vrb_line2 vrb_lines2                           { ($1::$2) : ts_vrb_line list }
;

vrb_line2:
  |tab2 VRB_LINE                                  { Cs_vrb_line $2 : ts_vrb_line }
  |VRB_LINE_EMPTY                                 { Cs_vrb_line "" : ts_vrb_line }
;

end_vrb2:
  |TAB_TAB_END_VRB                                { }
;

blk_qtn2:
  |START_QTN qtn_lines2 end_qtn2                  { (Cs_blk_qtn (Cs_qtn_lines $2)):ts_blk_qtn }
;

qtn_lines2:
  |qtn_line2 nls                                  { $1::[] : tu_qtn_line list }
  |qtn_line2 nls qtn_lines2                       { $1::$3 : tu_qtn_line list }
;

qtn_line2:
  |qtn_line_std2                                  { Cu_qtn_line_std $1 : tu_qtn_line }
  |qtn_line_br2                                   { Cu_qtn_line_br $1 : tu_qtn_line }
;

qtn_line_std2:
  |tab2 TAB qtn_units2                            { Cs_qtn_line_std (Cs_qtn_units $3) : ts_qtn_line_std }
;

qtn_line_br2:
  |tab2 BR_TAB qtn_units2                         { Cs_qtn_line_br (Cs_qtn_units $3) : ts_qtn_line_br }
  |tab2 BR_TAB                                    { Cs_qtn_line_br (Cs_qtn_units []) : ts_qtn_line_br }
;

qtn_units2:
  |qtn_unit2                                      { ($1::[]):tu_qtn_unit list }
  |qtn_unit2 qtn_units2                           { ($1::$2):tu_qtn_unit list }
;

qtn_unit2:
  |qtn_unit_wysiwyg                               { Cu_qtn_unit_wysiwyg $1 : tu_qtn_unit }
  |qtn_unit_emph2                                 { Cu_qtn_unit_emph $1 : tu_qtn_unit }
  |qtn_unit_esc                                   { Cu_qtn_unit_esc $1 : tu_qtn_unit }
;

qtn_unit_emph2:
  |STAR emph_units_qtn2 STAR                      { Cs_qtn_unit_emph (Cs_emph_units $2) : ts_qtn_unit_emph }
;

emph_units_qtn2:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units_qtn2                      { ($1::$2) : tu_emph_unit list }
  |NL tab3 emph_units_qtn2                        { (Cu_emph_unit_std (Cs_emph_unit_std " "))::$3 : tu_emph_unit list }
 ;

tab2:
  |tab1 TAB                                       { }
;

end_qtn2:
  |TAB_TAB_END_QTN                                { }
;

blk_nte2:
  |star_tab_id lb3 blks3                          { { fld_blk_nte_id=$1; fld_blk_nte_main=Cs_blks $3} : tr_blk_nte }
;

lb2:
  |NL_TAB_TAB                                     { }
;

/* inline notes */

txt_unit_nte_inline2:
  |nte_inline2                                    { Cs_txt_unit_nte_inline $1 : ts_txt_unit_nte_inline }
;

nte_inline2:
  |nte_inline_long2                               { $1 : ts_nte_inline}
  |nte_inline_short2                              { $1 : ts_nte_inline}
;

nte_inline_long2:
  |NTE_LBR lb2 blks2 RBR                          { Cs_nte_inline (Cs_blks $3, Cs_int $1) : ts_nte_inline}
;

nte_inline_short2:
  |NTE_LBR blk_txt_nte2 RBR                        { Cs_nte_inline (Cs_blks [Cu_blk_txt $2], Cs_int $1) : ts_nte_inline}
;

blk_txt_nte2:
  |txt_lines_nte2                                  { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines_nte2:
  |txt_line_nte2                                   { ($1::[]):ts_txt_line list }
;

txt_line_nte2:
  |txt_units_nte2                                  { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units_nte2:
  |txt_unit_nte2                                   { $1 :: [] : tu_txt_unit list }
  |txt_unit_nte2 lb2 txt_units_nte2                { $1 :: (Cu_txt_unit_wysiwyg (Cs_txt_unit_wysiwyg " ")):: $3 : tu_txt_unit list }
  |txt_unit_nte2 txt_units_nte2                    { $1 :: $2 : tu_txt_unit list }
;

txt_unit_nte2:
  |txt_unit_wysiwyg_nte                            { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph2                                  { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;




/* ************* Level 3 ************ */

blks3:
  |blk3                                           { ($1::[]):tu_blk list }
  |blk3 lb3 blks3                                 { ($1::$3):tu_blk list }
;

blk3:
  |blk_txt3                                       { (Cu_blk_txt $1):tu_blk }
  |blk_vrb3                                       { (Cu_blk_vrb $1):tu_blk }
  |blk_qtn3                                       { Cu_blk_qtn $1 : tu_blk }
  /* et cetera */
;

blk_txt3:
  |txt_lines3                                     { (Cs_blk_txt (Cs_txt_lines $1)):ts_blk_txt }
;

txt_lines3:
  |txt_line3 NL                                   { $1 :: [] : ts_txt_line list }
  |txt_line3 lb3 txt_lines3                       { $1 :: $3 : ts_txt_line list }
;

txt_line3:
  |txt_units3                                     { Cs_txt_line (Cs_txt_units $1) : ts_txt_line }
;

txt_units3:
  |txt_unit3                                      { ($1::[]):tu_txt_unit list }
  |txt_unit3 txt_units3                           { ($1::$2):tu_txt_unit list }
;

txt_unit3:
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph3                                 { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;

txt_unit_emph3:
  |STAR emph_units3 STAR                          { Cs_txt_unit_emph (Cs_emph_units $2) : ts_txt_unit_emph }
;

emph_units3:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units3                          { $1::$2 : tu_emph_unit list }
  |emph_unit lb3 emph_units3                      { ($1::(Cu_emph_unit_std (Cs_emph_unit_std " "))::$3) : tu_emph_unit list }
 ;

blk_vrb3:
  |START_VRB vrb_lines3 end_vrb3                  { (Cs_blk_vrb (Cs_vrb_lines $2)):ts_blk_vrb }
;

vrb_lines3:
  |vrb_line3                                      { ($1::[]) : ts_vrb_line list }
  |vrb_line3 vrb_lines3                           { ($1::$2) : ts_vrb_line list }
;

vrb_line3:
  |tab3 VRB_LINE                                  { Cs_vrb_line $2 : ts_vrb_line }
  |VRB_LINE_EMPTY                                 { Cs_vrb_line "" : ts_vrb_line }
;

end_vrb3:
  |TAB_TAB_TAB_END_VRB                            { }
;

blk_qtn3:
  |START_QTN qtn_lines3 end_qtn3                  { (Cs_blk_qtn (Cs_qtn_lines $2)):ts_blk_qtn }
;

qtn_lines3:
  |qtn_line3 nls                                  { $1::[] : tu_qtn_line list }
  |qtn_line3 nls qtn_lines3                       { $1::$3 : tu_qtn_line list }
;

qtn_line3:
  |qtn_line_std3                                  { Cu_qtn_line_std $1 : tu_qtn_line }
  |qtn_line_br3                                   { Cu_qtn_line_br $1 : tu_qtn_line }
;

qtn_line_std3:
  |tab3 TAB qtn_units3                             { Cs_qtn_line_std (Cs_qtn_units $3) : ts_qtn_line_std }
;

qtn_line_br3:
  |tab3 BR_TAB qtn_units3                          { Cs_qtn_line_br (Cs_qtn_units $3) : ts_qtn_line_br }
  |tab3 BR_TAB                                     { Cs_qtn_line_br (Cs_qtn_units []) : ts_qtn_line_br }
;

qtn_units3:
  |qtn_unit3                                      { ($1::[]):tu_qtn_unit list }
  |qtn_unit3 qtn_units3                           { ($1::$2):tu_qtn_unit list }
;

qtn_unit3:
  |qtn_unit_wysiwyg                               { Cu_qtn_unit_wysiwyg $1 : tu_qtn_unit }
  |qtn_unit_emph3                                 { Cu_qtn_unit_emph $1 : tu_qtn_unit }
  |qtn_unit_esc                                   { Cu_qtn_unit_esc $1 : tu_qtn_unit }
;

qtn_unit_emph3:
  |STAR emph_units_qtn3 STAR                      { Cs_qtn_unit_emph (Cs_emph_units $2) : ts_qtn_unit_emph }
;

emph_units_qtn3:
  |emph_unit                                      { $1::[] : tu_emph_unit list }
  |emph_unit emph_units_qtn3                      { ($1::$2) : tu_emph_unit list }
  |NL tab4 emph_units_qtn3                        { ((Cu_emph_unit_std (Cs_emph_unit_std " "))::$3) : tu_emph_unit list }
 ;

tab3:
  |tab2 TAB                                       { }
;

tab4:
  |tab3 TAB                                       { }
;

end_qtn3:
  |TAB_TAB_TAB_END_QTN                            { }
;

lb3:
  |NL_TAB_TAB_TAB                                 { }
;

/* ************ Common to all levels: ************** */

dsp_line:
  |dsp_lbl_tab dsp_units                          { {fld_dsp_line_lbl=Some $1;fld_dsp_line_id=None;fld_dsp_line_units=Cs_txt_units $2}:tr_dsp_line }
  |dsp_lbl_tab dsp_units tabs dsp_id              { {fld_dsp_line_lbl=Some $1;fld_dsp_line_id=Some $4;fld_dsp_line_units=Cs_txt_units $2}:tr_dsp_line }
;

no_lbl_dsp_line:
  |dsp_units                                      { {fld_dsp_line_lbl=None;fld_dsp_line_id=None;fld_dsp_line_units=Cs_txt_units $1}:tr_dsp_line }
;

dsp_units:
  |dsp_unit                                       { ($1::[]):tu_txt_unit list }
  |dsp_unit dsp_units                             { ($1::$2):tu_txt_unit list }
;

dsp_unit:
  |txt_unit_wysiwyg                               { Cu_txt_unit_wysiwyg $1 : tu_txt_unit }
  |txt_unit_emph                                  { Cu_txt_unit_emph $1 : tu_txt_unit }
  |txt_unit_c_ref                                 { parser_env.c_ref_tag_patch (Cu_txt_unit_c_ref $1) : tu_txt_unit }
  |txt_unit_nte_ref                               { Cu_txt_unit_nte_ref $1 : tu_txt_unit }
  |txt_unit_esc                                   { Cu_txt_unit_esc $1 : tu_txt_unit }
;

txt_unit_wysiwyg:
  |txt                                            { Cs_txt_unit_wysiwyg $1 : ts_txt_unit_wysiwyg }
;

txt_unit_emph:
  |STAR emph_units STAR                             { Cs_txt_unit_emph (Cs_emph_units $2) : ts_txt_unit_emph }
;

emph_units:
  |emph_unit                                     { ($1 :: []) : tu_emph_unit list } 
  |emph_unit emph_units                          { ($1 :: $2) : tu_emph_unit list } 
;

txt_unit_c_ref:
  |c_ref                                          { Cs_txt_unit_c_ref $1 : ts_txt_unit_c_ref }
;

txt_unit_nte_ref:
  |nte_ref                                        { Cs_txt_unit_nte_ref $1 : ts_txt_unit_nte_ref }
;

txt_unit_wysiwyg_nte:
  |txt_nte                                        { Cs_txt_unit_wysiwyg $1 : ts_txt_unit_wysiwyg }
;


txt_unit_esc:
  |ESC_CHAR                                       { Cs_txt_unit_esc $1 : ts_txt_unit_esc }
;

qtn_unit_esc:
  |ESC_CHAR                                       { Cs_qtn_unit_esc $1 : ts_qtn_unit_esc }
;


txt:
  |txt_nte                                        { $1 : string }
  |RBR                                            { "]":string }
;

txt_nte:
  |TXT                                            { $1:string }
  |COLON                                          { ":":string }
  |LBR                                            { "[":string }
  |PILCROW                                        { "¶":string }
  |SECTION                                        { "§":string }
;

emph_unit:
  |emph_unit_std                                  { Cu_emph_unit_std $1 : tu_emph_unit }
  |emph_unit_esc                                  { Cu_emph_unit_esc $1 : tu_emph_unit }
;

emph_unit_std:
  |txt                                            { Cs_emph_unit_std $1 : ts_emph_unit_std }
;

emph_unit_esc:
  |ESC_CHAR                                       { Cs_emph_unit_esc $1 : ts_emph_unit_esc }
;


qtn_unit_wysiwyg:
  |txt                                            { (Cs_qtn_unit_wysiwyg $1):ts_qtn_unit_wysiwyg }
;


c_ref:
  |C_REF                                          { (c_ref_of_string $1):ts_c_ref }
;

nte_ref:
  |NTE_REF                                        { (nte_ref_of_string_int $1):ts_nte_ref }
;

dsp_id:
  |DSP_ID                                         { (id_of_string $1):tr_id }
;

ch_nl:
  |CH_TAG_OR_ID_NL                                { tag_or_id_of_string $1 : tu_tag_or_id }
;

section_nl:
  |SECTION_NL                                     { }
;

section_spaces_tag_or_id_nl:
  |SECTION_SPACES_TAG_OR_ID_NL                    { (tag_or_id_of_string $1):tu_tag_or_id }
;

pilcrow_nl:
  |PILCROW_NL                                     { }
;

pilcrow_spaces_tag_or_id_nl:
  |PILCROW_SPACES_TAG_OR_ID_NL                    { (tag_or_id_of_string $1):tu_tag_or_id }
;

pilcrow_spaces_rpt_spaces_id_nl:
  |PILCROW_SPACES_RPT_SPACES_ID_NL                { Cs_par_rpt (id_of_string $1):ts_par_rpt }
;


dsp_lbl_tab:
  |dsp_auto_tab                                   { (Cu_lbl_auto $1):tu_lbl }
  |dsp_custom_tab                                 { (Cu_lbl_custom $1):tu_lbl }
;

dsp_auto_tab:
  |DSP_AUTO_TAB                                   { Cs_lbl_auto:ts_lbl_auto }
;

dsp_custom_tab:
  |DSP_CUSTOM_TAB                                 { Cs_lbl_custom $1:ts_lbl_custom }
;

itm_lbl_tab:
  |itm_auto_tab                                   { (Cu_lbl_auto $1):tu_lbl }
  |itm_custom_tab                                 { (Cu_lbl_custom $1):tu_lbl }
;

itm_lbl_tab_id:
  |itm_auto_tab_id                                { (Cu_lbl_auto (first $1), second $1): tu_lbl * tu_tag_or_id }
  |itm_custom_tab_id                              { (Cu_lbl_custom (first $1), second $1): tu_lbl * tu_tag_or_id }
;

itm_auto_tab:
  |ITM_AUTO_TAB                                   { Cs_lbl_auto:ts_lbl_auto }
;

itm_custom_tab:
  |ITM_CUSTOM_TAB                                 { (Cs_lbl_custom $1):ts_lbl_custom }
;

itm_auto_tab_id:
  |ITM_AUTO_TAB_ID                                { (Cs_lbl_auto, tag_or_id_of_string (get_id_string $1)): ts_lbl_auto * tu_tag_or_id }
  |ITM_AUTO_TAB_ID nls                            { (Cs_lbl_auto, tag_or_id_of_string (get_id_string $1)): ts_lbl_auto * tu_tag_or_id }
;

itm_custom_tab_id:
  |ITM_CUSTOM_TAB_ID                              { (Cs_lbl_custom (get_custom_string $1), tag_or_id_of_string (get_id_string $1)): ts_lbl_custom * tu_tag_or_id }
  |ITM_CUSTOM_TAB_ID nls                          { (Cs_lbl_custom (get_custom_string $1), tag_or_id_of_string (get_id_string $1)): ts_lbl_custom * tu_tag_or_id }
;

dash_tab:
  |DASH_TAB                                       { }
;

star_tab_id:
  |STAR_TAB_ID                                    { id_of_string (get_id_string $1) : tr_id }
;

tabs:
  |TAB                                            { }
  |tabs TAB                                       { }
;


