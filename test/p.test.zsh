#!/usr/bin/env zsh

source ${0:A:h}/helpers.zsh

compdef() { : }
source $ROOT/p.zsh

# setup_projects <owner/name...>
setup_projects() {
  P_PROJECT_ROOT=$TEST_DIR/projects
  _Z_DATA=$TEST_DIR/z

  local project
  for project; do
    mkdir -p $P_PROJECT_ROOT/$project
  done
}

setup_default_projects() {
  setup_projects \
    bpmn-io/properties-panel \
    bpmn-io/bpmn-js-properties-panel \
    bpmn-io/bpmn-js-element-templates \
    camunda/example-data-properties-provider \
    microsoft/FreeHand \
    misc/zpa-pa \
    misc/panel-panther \
    misc/proj-one \
    misc/proj-longer
}

# expect_jump <pattern> <project>
expect_jump() {
  p $1 || fail "p $1 failed"
  assert_eq ${PWD:t} $2
}


# p

test_usage() {
  local err
  err=$(p 2>&1) && fail 'expected failure'
  assert_eq "$err" 'Usage: p <pattern>'
}

test_missing_root() {
  local err
  unset P_PROJECT_ROOT
  err=$(p prop 2>&1) && fail 'expected failure'
  assert_eq "$err" 'p: set P_PROJECT_ROOT to your project root in ~/.zshrc'
}

test_no_match() {
  setup_default_projects

  local err
  err=$(p zzz 2>&1) && fail 'expected failure'
  assert_eq "$err" "p: no project matching 'zzz'"
}

test_exact() {
  setup_default_projects
  expect_jump properties-panel properties-panel
}

test_prefix() {
  setup_default_projects
  expect_jump prop properties-panel
}

test_substring() {
  setup_default_projects
  expect_jump pa-pa zpa-pa
}

test_shortcut() {
  setup_default_projects
  expect_jump b-elem-tem bpmn-js-element-templates
}

test_camel_case_shortcut() {
  setup_default_projects
  expect_jump f-h FreeHand
}

test_shorter_name() {
  setup_default_projects
  expect_jump es-pan properties-panel
  expect_jump proj proj-one
}

test_z_rank() {
  setup_default_projects
  print -r -- "${P_PROJECT_ROOT:a}/misc/proj-longer|10|0" > $_Z_DATA
  expect_jump proj proj-longer
}

it 'prints usage without pattern' test_usage
it 'requires P_PROJECT_ROOT' test_missing_root
it 'fails without match' test_no_match
it 'jumps to exact match' test_exact
it 'prefers prefix over substring match' test_prefix
it 'prefers substring over shortcut match' test_substring
it 'jumps to shortcut match' test_shortcut
it 'jumps to CamelCase shortcut match' test_camel_case_shortcut
it 'prefers shorter name on tie' test_shorter_name
it 'prefers higher z rank on tie' test_z_rank


# completion

start_p_shell() {
  start_shell "P_PROJECT_ROOT=${(q)P_PROJECT_ROOT}; source ${(q)ROOT}/p.zsh"
}

test_complete_prefix() {
  setup_default_projects
  start_p_shell

  complete 'p prop'
  assert_eq "$REPLY" 'p properties-panel '
}

test_complete_word_prefixes() {
  setup_default_projects
  start_p_shell

  complete 'p prop-'
  assert_eq "$REPLY" 'p properties-panel '

  complete 'p prop-p'
  assert_eq "$REPLY" 'p properties-panel '
}

test_complete_shortcuts() {
  setup_default_projects
  start_p_shell

  complete 'p b-elem-tem'
  assert_eq "$REPLY" 'p bpmn-js-element-templates '

  complete 'p f-h'
  assert_eq "$REPLY" 'p FreeHand '
}

test_complete_ambiguous() {
  setup_projects bpmn-io/properties-panel bpmn-io/properties-provider
  start_p_shell

  complete 'p prop-p'
  assert_eq "$REPLY" 'p properties-p'
}

test_complete_no_match() {
  setup_default_projects
  start_p_shell

  complete 'p zzz'
  assert_eq "$REPLY" 'p zzz'
}

test_complete_search() {
  setup_projects \
    bpmn-io/bpmn-js-properties-panel \
    bpmn-io/bpmn-js-example-react-properties-panel \
    bpmn-io/form-js
  start_p_shell

  complete 'p b-prop'
  assert_eq "$REPLY" 'p b-prop'

  complete 'p b-prop' 2
  assert_eq "$REPLY" 'p bpmn-js-example-react-properties-panel'
}

it 'completes prefix' test_complete_prefix
it 'completes dash-separated word prefixes' test_complete_word_prefixes
it 'completes shortcuts' test_complete_shortcuts
it 'completes common prefix of ambiguous matches' test_complete_ambiguous
it 'keeps input without match' test_complete_no_match
it 'lists ambiguous search matches' test_complete_search

finish
