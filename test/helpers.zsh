# Minimal TAP test harness; each test runs in a subshell inside a fresh $TEST_DIR.

ROOT=${${(%):-%x}:A:h:h}

zmodload zsh/zpty

export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid

TEST_TMP=$(mktemp -d)
trap 'rm -rf -- $TEST_TMP' EXIT

typeset -gi TESTS=0 FAILURES=0

# it <description> <command...>
it() {
  local description=$1
  shift
  (( TESTS++ ))

  if (
    TEST_DIR=$(mktemp -d -p $TEST_TMP)
    cd $TEST_DIR && "$@"
    local result=$?
    zpty -d 2>/dev/null
    exit $result
  ); then
    print -r -- "ok $TESTS - $description"
  else
    (( FAILURES++ ))
    print -r -- "not ok $TESTS - $description"
  fi
}

finish() {
  print -r -- "1..$TESTS"
  (( FAILURES == 0 ))
}

fail() {
  print -ru2 -- "  $*"
  exit 1
}

# assert_eq <actual> <expected>
assert_eq() {
  [[ "$1" == "$2" ]] || fail "expected ${(q+)2}, got ${(q+)1}"
}

# start_shell <setup>
#   starts an interactive zsh with completion enabled, running <setup> after compinit
start_shell() {
  local rc=$TEST_DIR/.test-zshrc

  cat > $rc <<'EOF'
PS1='> '
autoload -Uz compinit && compinit -u -D
_test_print_buffer() {
  print -r -- "BUFFER_START${BUFFER}BUFFER_END"
  BUFFER=
  zle redisplay
}
zle -N _test_print_buffer
bindkey '^X' _test_print_buffer
EOF
  print -r -- "$1" >> $rc
  print -r -- 'print SHELL_READY' >> $rc

  local out
  zpty test_shell 'zsh -f -i'
  zpty -w test_shell "source ${(q)rc}"
  zpty -r test_shell out '*SHELL_READY*' || fail 'shell did not start'
}

# complete <line> [tabs]
#   types <line>, presses Tab (<tabs> times, default 1) and sets REPLY to the resulting command line
complete() {
  local out tabs
  local -i count=${2:-1}
  tabs=${(pl:$count::\t:)}
  zpty -w -n test_shell "$1$tabs"$'\x18'
  zpty -r test_shell out '*BUFFER_END*' || fail "no completion result for ${(q+)1}"
  out=${out%BUFFER_END*}
  REPLY=${out##*BUFFER_START}
}
