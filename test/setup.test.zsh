#!/usr/bin/env zsh

source ${0:A:h}/helpers.zsh

test_prints_helper_paths() {
  local output
  output=$(cd / && $ROOT/bin/setup) || fail 'bin/setup failed'

  assert_eq "${(F)${(@M)${(@f)output}:#  source *}}" \
    "  source \"$ROOT/p.zsh\""$'\n'"  source \"$ROOT/gm.zsh\""
}

it 'prints helper paths' test_prints_helper_paths

finish
