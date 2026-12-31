#! /usr/bin/env python3

# Print what the CLIs of bin/nmm-ocaml and bin/nmm-mercury have but the CLI of
# bin/nmm lacks, one item per line. Used by .github/workflows/cli-options.yml,
# which recognizes the items by their wording: change it in both places.
#
# To run locally, in the repo root do:
#
#   nix develop --command make bin
#   nix develop --command python3.13 .github/missing-cli-options.py
#
# Only the names of subcommands and options are compared: not the values that
# an option accepts, and not that the binaries can read from standard input.

# IMPORTS

import importlib.machinery
import importlib.util
import pathlib
import re
import subprocess
import sys

from typing import Final as F

import typer.main

# WHAT CORRESPONDS TO WHAT

# subcommands of the binaries and the corresponding subcommands of bin/nmm;
# here and below, '' stands for no subcommand, as in `nmm --option`
_subcmds : F[dict[str,dict[str,str]]] = {
  'nmm-ocaml': {
    '':               '',
    'txt-of-nmm':     'nmm2txt',
    'html-of-nmm':    'nmm2html',
    'axml-of-nmm':    'nmm2xml',
    'txt-of-axml':    'xml2txt',
    'html-of-axml':   'xml2html',
    'normalize-axml': 'normalize-xml',
    'validate-xml':   'validate-xml',
    'validate-axml':  'validate-xml',
  },
  'nmm-mercury': {
    '':        '',
    'nmm2xml': 'nmm2xml',
    'lex2txt': 'lex-nmm',
  },
}

# options that have another name in bin/nmm
_renamed_options : F[dict[str,str]] = {
  '--tags':  '--tags-file',
  '--width': '--text-width',
}

# what bin/nmm lacks on purpose; examples of how to add an option:
# 'nmm-ocaml txt-of-nmm --blind', 'nmm-ocaml --option'
_ignored : F[set[str]] = {
  'nmm-ocaml help',
  'nmm-mercury help',
  'nmm-mercury -h',        # same as 'nmm-mercury --help'
  'nmm-mercury test',
}

# HELPERS

_path_to_bin : F[pathlib.Path] = \
  pathlib.Path(__file__).resolve().parent.parent/'bin'

def _join(*words:str) -> str:
  return ' '.join(word for word in words if word != '')

def _get_help(bin_name:str,*args:str) -> str:
  return subprocess.run(
    [_path_to_bin/bin_name,*args],
    stdout = subprocess.PIPE,
    text   = True,
    check  = True,
  ).stdout

def _find_options(text:str) -> set[str]:
  return set(re.findall(r'(?<![\w-])--?\w[\w-]*',text))

# the functions _get_*_options return a dictionary from subcommands to options

def _get_nmm_options() -> dict[str,set[str]]:
  # import bin/nmm instead of parsing its help, which is made for humans
  sys.dont_write_bytecode = True # leave no bin/__pycache__ behind
  loader : F = importlib.machinery.SourceFileLoader(
    'nmm',str(_path_to_bin/'nmm')
  )
  spec   : F = importlib.util.spec_from_loader('nmm',loader)
  assert spec is not None
  nmm    : F = importlib.util.module_from_spec(spec)
  loader.exec_module(nmm)
  cli    : F = typer.main.get_group(nmm._cli)
  # not among the params below
  help_options : F[list[str]] = \
    cli.context_settings.get('help_option_names',['--help'])
  return {
    subcmd: set(help_options).union(
      *(param.opts + param.secondary_opts for param in cmd.params)
    )
    for subcmd,cmd in [('',cli),*cli.commands.items()]
  }

def _get_ocaml_options() -> dict[str,set[str]]:
  main_help : F[str]                = _get_help('nmm-ocaml','help')
  options   : F[dict[str,set[str]]] = {}
  for subcmd in re.findall(r'^ +\| (\w[\w-]*)',main_help,re.M):
    subcmd_help     = _get_help('nmm-ocaml',subcmd,'--help')
    options[subcmd] = _find_options(subcmd_help)
    if 'OPTIONS' in subcmd_help and not options[subcmd]:
      sys.exit(f'error: cannot parse `nmm-ocaml {subcmd} --help`')
  # the main help also lists the options of the subcommands, so what belongs to
  # no subcommand is the rest
  options[''] = _find_options(main_help).difference(*options.values())
  return options

def _get_mercury_options() -> dict[str,set[str]]:
  main_help : F[str]                = _get_help('nmm-mercury','help')
  options   : F[dict[str,set[str]]] = {'': set()}
  # one line per usage; a subcommand can have several
  for usage in re.findall(r'^ +nmm-mercury (\S.*)$',main_help,re.M):
    subcmd = '' if usage.startswith('-') else usage.split()[0]
    options.setdefault(subcmd,set()).update(_find_options(usage))
  # an option that is only listed elsewhere: assume it belongs to no subcommand
  options[''] |= _find_options(main_help).difference(*options.values())
  return options

# MAIN

def _main():
  nmm_options : F[dict[str,set[str]]]           = _get_nmm_options()
  bin_options : F[dict[str,dict[str,set[str]]]] = {
    'nmm-ocaml':   _get_ocaml_options(),
    'nmm-mercury': _get_mercury_options(),
  }

  # fail if _subcmds is outdated, or if some help could not be parsed
  for bin_name,nmm_subcmds in _subcmds.items():
    for subcmd,nmm_subcmd in nmm_subcmds.items():
      if subcmd not in bin_options[bin_name]:
        sys.exit(f'error: found no subcommand `{bin_name} {subcmd}`')
      if nmm_subcmd not in nmm_options:
        sys.exit(f'error: found no subcommand `nmm {nmm_subcmd}`')

  for bin_name,options_of_subcmd in bin_options.items():
    for subcmd,options in options_of_subcmd.items():
      bin_cmd = _join(bin_name,subcmd)
      if bin_cmd in _ignored:
        continue
      if subcmd not in _subcmds[bin_name]:
        print(f'`nmm` has nothing for `{bin_cmd}`')
        continue
      nmm_subcmd = _subcmds[bin_name][subcmd]
      for option in sorted(options):
        if f'{bin_cmd} {option}' in _ignored:
          continue
        if _renamed_options.get(option,option) not in nmm_options[nmm_subcmd]:
          print(f'`{_join('nmm',nmm_subcmd)}` lacks `{option}` of `{bin_cmd}`')

if __name__ == '__main__':
  _main()
