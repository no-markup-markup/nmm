:- module nmm.parser.xml.

% file created by Claude Opus 5.5 (effort: Extra), then carefully reviewed by
% Anders

% INTERFACE

%% INTERFACE DECLARATION

:- interface.


%% MODULE IMPORTS

:- use_module term_to_xml.


%% F_TO_XML

% Generic XML conversion of parse trees. The term c(A1,...,An) becomes the
% element <c>X1...Xn</c>, where Xi are the children contributed by Ai:
%
%   string        |-> its text
%   list or maybe |-> the children contributed by its elements
%                     (no element of its own)
%   anything else |-> the single element f_to_xml(Ai)
%
% This replaces the hand-written f_*_to_xml functions, which all followed
% this scheme: every element name is the constructor name, and arguments
% appear in order.

:- func (
  f_to_xml(T::in) = (term_to_xml.xml::out(term_to_xml.xml_doc))
) is det.



% IMPLEMENTATION

%% IMPLEMENTATION DECLARATION

:- implementation.


%% MODULE IMPORTS

:- use_module deconstruct.
:- use_module type_desc.
:- use_module univ.


%% F_TO_XML

f_to_xml(TERM) = term_to_xml.elem(FUNCTOR,[],f_args_to_xml(ARGS)) :-
  deconstruct.deconstruct(TERM,deconstruct.do_not_allow,FUNCTOR,_,ARGS).

%%% HELPER F_ARGS_TO_XML

:- func f_args_to_xml(list(univ.univ)) = list(term_to_xml.xml).
f_args_to_xml(ARGS) = list.condense(list.map(f_arg_to_xml,ARGS)).

%%% HELPER F_ARG_TO_XML

:- func f_arg_to_xml(univ.univ) = list(term_to_xml.xml).
f_arg_to_xml(ARG) = XMLS :-
  VALUE = univ.univ_value(ARG),
  TYPE  = univ.univ_type(ARG),
  (
    if      univ.univ_to_type(ARG,STR)   then
      XMLS = [term_to_xml.data(STR)]
    else if p_type(TYPE,"list","list")   then
      p_list_to_xml(ARG,[],XMLS)
    else if p_type(TYPE,"maybe","maybe") then
      % deconstruct gives [X] for yes(X), and [] for no
      deconstruct.deconstruct(VALUE,deconstruct.do_not_allow,_,_,ARGS),
      XMLS = f_args_to_xml(ARGS)
    else
      XMLS = [f_to_xml(VALUE)]
  ).

%%% HELPER P_LIST_TO_XML

% the children contributed by the elements of the list in LIST, in order
% - for a list cell, deconstruct gives [HEAD,TAIL], and for [] it gives []
% - the cells are walked with a tail call, so that a long list (such as the
%   blocks of a large document) does not need a stack frame per element
:- pred p_list_to_xml(
  univ.univ, list(list(term_to_xml.xml)), list(term_to_xml.xml)
).
:- mode p_list_to_xml(
  in,        in,                          out
) is det.
p_list_to_xml(LIST,XMLSS_REV,XMLS) :-
  deconstruct.deconstruct(
    univ.univ_value(LIST),deconstruct.do_not_allow,_,_,ARGS
  ),
  (
    if ARGS = [HEAD,TAIL] then
      p_list_to_xml(TAIL,[f_arg_to_xml(HEAD)|XMLSS_REV],XMLS)
    else
      XMLS = list.condense(list.reverse(XMLSS_REV))
  ).

%%% HELPER P_TYPE

% whether TYPE is the type MOD.NAME (for any type arguments)
:- pred p_type(type_desc.type_desc::in, str::in, str::in) is semidet.
p_type(TYPE,MOD,NAME) :-
  type_desc.type_ctor_name_and_arity(type_desc.type_ctor(TYPE),MOD_,NAME_,_),
  MOD_  = MOD,
  NAME_ = NAME.
