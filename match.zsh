# shared name matching and completion

# _zsh_helpers_words <name>
#   sets reply to the lowercase words of name, split at dashes and CamelCase
_zsh_helpers_words() {
  emulate -L zsh
  setopt extendedglob

  local name=$1
  local -a match mbegin mend

  name=${name//(#b)([[:upper:]])([[:upper:]][[:lower:]])/${match[1]}-${match[2]}}
  name=${name//(#b)([[:lower:][:digit:]])([[:upper:]])/${match[1]}-${match[2]}}
  reply=( ${(s:-:)${(L)name}} )
}

# _zsh_helpers_shortcut_matches <name> <word...>
#   succeeds if words are ordered prefixes of the words of name, e.g. b-elem-tem
_zsh_helpers_shortcut_matches() {
  local -a reply
  _zsh_helpers_words "$1"
  shift
  (( $# > 0 )) || return 1

  local word
  for word in "${reply[@]}"; do
    if [[ "$word" == "$1"* ]]; then
      shift
      (( $# == 0 )) && return 0
    fi
  done

  return 1
}

# _zsh_helpers_complete <candidate...>
#   completes the current word, by precedence:
#   prefix > dash-separated word prefixes > substring > shortcut
#
#   ambiguous substring or shortcut matches keep the typed word and are listed;
#   pressing Tab again cycles through them
_zsh_helpers_complete() {
  local -a candidates matches reply shortcut
  candidates=( ${(u)@} )

  compadd -a candidates && return
  compadd -M 'r:|-=*' -a candidates && return

  local query=$PREFIX$SUFFIX candidate
  [[ -n "$query" ]] || return 1

  matches=( ${(M)candidates:#*$query*} )

  if (( ! $#matches )); then
    _zsh_helpers_words "$query"
    shortcut=( "${reply[@]}" )

    for candidate in "${candidates[@]}"; do
      if _zsh_helpers_shortcut_matches "$candidate" "${shortcut[@]}"; then
        matches+=( "$candidate" )
      fi
    done
  fi

  (( $#matches )) || return 1

  compadd -U -a matches

  if (( $#matches > 1 )); then
    if [[ -n "$compstate[old_list]" ]]; then
      compstate[insert]=menu
    else
      compstate[insert]=
      compstate[list]='list force'
    fi
  fi
}
