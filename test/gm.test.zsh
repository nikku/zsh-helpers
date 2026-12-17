#!/usr/bin/env zsh

source ${0:A:h}/helpers.zsh

compdef() { : }
source $ROOT/gm.zsh

# creates $TEST_DIR/repo, cloned from origin, with an additional fork remote
setup_repos() {
  local origin=$TEST_DIR/origin fork=$TEST_DIR/fork
  REPO=$TEST_DIR/repo

  git init -q -b main $origin
  git -C $origin commit -q --allow-empty -m origin
  git -C $origin branch feature
  git -C $origin branch topic/nested
  git -C $origin branch shared

  git init -q -b main $fork
  git -C $fork commit -q --allow-empty -m fork
  git -C $fork branch feature
  git -C $fork branch fork-only

  git clone -q $origin $REPO
  git -C $REPO remote add fork $fork
  git -C $REPO fetch -q fork
  git -C $REPO branch local-only
  git -C $REPO branch shared
  git -C $REPO symbolic-ref refs/remotes/origin/alias refs/remotes/fork/fork-only
  git -C $REPO worktree add -q -b linked $TEST_DIR/linked

  cd $REPO
}

current_branch() {
  git symbolic-ref --short HEAD
}

upstream() {
  git for-each-ref --format='%(upstream)' refs/heads/$1
}

assert_no_branch() {
  git show-ref --verify --quiet refs/heads/$1 && fail "unexpected branch $1"
  return 0
}


# gm

test_usage() {
  local err
  err=$(gm 2>&1) && fail 'expected failure'
  assert_eq "$err" 'Usage: gm <branch>'
}

test_local_branch() {
  setup_repos

  gm local-only &>/dev/null || fail 'gm failed'
  assert_eq "$(current_branch)" local-only
}

test_previous_branch() {
  setup_repos

  gm local-only &>/dev/null || fail 'gm failed'
  gm - &>/dev/null || fail 'gm - failed'
  assert_eq "$(current_branch)" main
}

test_linked_worktree() {
  setup_repos

  gm linked &>/dev/null || fail 'gm failed'
  assert_eq ${PWD:A} ${TEST_DIR:A}/linked
  assert_eq "$(git -C $REPO symbolic-ref --short HEAD)" main
}

test_origin_branch() {
  setup_repos
  git config checkout.defaultRemote fork

  gm feature &>/dev/null || fail 'gm failed'
  assert_eq "$(current_branch)" feature
  assert_eq "$(upstream feature)" refs/remotes/origin/feature
}

test_nested_origin_branch() {
  setup_repos

  gm topic/nested &>/dev/null || fail 'gm failed'
  assert_eq "$(current_branch)" topic/nested
  assert_eq "$(upstream topic/nested)" refs/remotes/origin/topic/nested
}

test_local_over_origin() {
  setup_repos

  gm shared &>/dev/null || fail 'gm failed'
  assert_eq "$(current_branch)" shared
  assert_eq "$(upstream shared)" ''
}

test_non_origin_branch() {
  setup_repos

  gm fork-only &>/dev/null && fail 'expected failure'
  assert_eq "$(current_branch)" main
  assert_no_branch fork-only
}

test_symbolic_origin_ref() {
  setup_repos

  gm alias &>/dev/null && fail 'expected failure'
  assert_eq "$(current_branch)" main
  assert_no_branch alias
}

it 'prints usage without branch' test_usage
it 'switches to local branch' test_local_branch
it 'switches to previous branch' test_previous_branch
it 'changes into linked worktree' test_linked_worktree
it 'creates tracking branch for origin branch' test_origin_branch
it 'creates tracking branch for nested origin branch' test_nested_origin_branch
it 'prefers local branch over origin branch' test_local_over_origin
it 'ignores branches of other remotes' test_non_origin_branch
it 'ignores symbolic origin refs' test_symbolic_origin_ref


# completion

start_gm_shell() {
  start_shell "cd ${(q)REPO}; source ${(q)ROOT}/gm.zsh"
}

test_complete_local() {
  setup_repos
  start_gm_shell

  complete 'gm loc'
  assert_eq "$REPLY" 'gm local-only '

  complete 'gm sha'
  assert_eq "$REPLY" 'gm shared '
}

test_complete_origin() {
  setup_repos
  start_gm_shell

  complete 'gm fea'
  assert_eq "$REPLY" 'gm feature '

  complete 'gm topic/'
  assert_eq "$REPLY" 'gm topic/nested '
}

test_complete_excluded() {
  setup_repos
  start_gm_shell

  complete 'gm origin/fea'
  assert_eq "$REPLY" 'gm origin/fea'

  complete 'gm fork-'
  assert_eq "$REPLY" 'gm fork-'

  complete 'gm ali'
  assert_eq "$REPLY" 'gm ali'

  complete 'gm HE'
  assert_eq "$REPLY" 'gm HE'
}

test_complete_search() {
  setup_repos
  git -C $TEST_DIR/origin branch nikku-multi-page-forms
  git fetch -q origin
  git branch multipage-container
  start_gm_shell

  complete 'gm page'
  assert_eq "$REPLY" 'gm page'

  complete 'gm page' 2
  assert_eq "$REPLY" 'gm multipage-container'

  gm page &>/dev/null && fail 'expected failure'
  assert_eq "$(current_branch)" main
}

it 'completes local branches' test_complete_local
it 'completes origin branches by name' test_complete_origin
it 'does not complete qualified, non-origin or symbolic refs' test_complete_excluded
it 'completes branches by search, but switches exactly' test_complete_search

finish
