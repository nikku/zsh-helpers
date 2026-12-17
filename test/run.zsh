#!/usr/bin/env zsh
# Runs all test files.

cd ${0:A:h}

typeset -i result=0
for file in *.test.zsh; do
  print -r -- "# $file"
  timeout 120 zsh -f $file || result=1
done

exit $result
