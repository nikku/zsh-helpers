#!/usr/bin/env zsh

source ${0:A:h}/helpers.zsh

# start_match_shell <candidate...>
#   starts a shell where `x` completes the given candidates
start_match_shell() {
  start_shell "source ${(q)ROOT}/match.zsh
_x() { _zsh_helpers_complete ${(j: :)${(q)@}} }
compdef _x x"
}

test_prefix() {
  start_match_shell properties-panel properties-provider panel-properties

  complete 'x prop'
  assert_eq "$REPLY" 'x properties-p'

  complete 'x properties-pa'
  assert_eq "$REPLY" 'x properties-panel '
}

test_word_prefixes() {
  start_match_shell properties-panel bpmn-js-properties-panel example-data-properties-provider

  complete 'x prop-p'
  assert_eq "$REPLY" 'x properties-panel '
}

test_substring() {
  start_match_shell main multipage-container release

  complete 'x page'
  assert_eq "$REPLY" 'x multipage-container '
}

test_shortcut() {
  start_match_shell main bpmn-js-properties-panel FreeHand

  complete 'x b-prop'
  assert_eq "$REPLY" 'x bpmn-js-properties-panel '

  complete 'x f-h'
  assert_eq "$REPLY" 'x FreeHand '
}

test_substring_over_shortcut() {
  start_match_shell bpmn-main-pages team-page

  complete 'x m-page'
  assert_eq "$REPLY" 'x team-page '
}

test_ambiguous_search() {
  start_match_shell main multipage-container nikku-multi-page-forms

  complete 'x page'
  assert_eq "$REPLY" 'x page'

  complete 'x page' 2
  assert_eq "$REPLY" 'x multipage-container'

  complete 'x page' 3
  assert_eq "$REPLY" 'x nikku-multi-page-forms'
}

test_duplicates() {
  start_match_shell main multipage-container multipage-container

  complete 'x page'
  assert_eq "$REPLY" 'x multipage-container '
}

test_no_match() {
  start_match_shell main multipage-container

  complete 'x zzz'
  assert_eq "$REPLY" 'x zzz'
}

it 'completes prefix' test_prefix
it 'completes dash-separated word prefixes' test_word_prefixes
it 'completes substring' test_substring
it 'completes shortcut' test_shortcut
it 'prefers substring over shortcut' test_substring_over_shortcut
it 'lists ambiguous search matches, then cycles' test_ambiguous_search
it 'ignores duplicate candidates' test_duplicates
it 'keeps input without match' test_no_match

finish
