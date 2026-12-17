# jump to project under $P_PROJECT_ROOT/<owner>/<name>
# match precedence: exact > prefix > substring > shortcut
# shortcuts match ordered word prefixes across dashes and CamelCase, e.g. b-elem-tem
# multiple matches in same tier: most visited wins (z rank), then shorter name

source "${${(%):-%x}:A:h}/match.zsh"

p() {
  local pattern="$1"

  if [ -z "$pattern" ]; then
    echo "Usage: p <pattern>" >&2
    return 1
  fi

  local base="${P_PROJECT_ROOT:-}"
  if [[ -z "$base" ]]; then
    echo "p: set P_PROJECT_ROOT to your project root in ~/.zshrc" >&2
    return 1
  fi
  if [[ ! -d "$base" ]]; then
    echo "p: project root is not a directory: $base" >&2
    return 1
  fi

  local datafile="${_Z_DATA:-$HOME/.z}"
  local -a reply shortcut
  _zsh_helpers_words "$pattern"
  shortcut=( "${reply[@]}" )

  # z ranks: path -> rank
  typeset -A ranks
  local rpath rrank rtime
  if [ -f "$datafile" ]; then
    while IFS='|' read -r rpath rrank rtime; do
      ranks[$rpath]=$rrank
    done < "$datafile"
  fi

  local dir name score rank
  local best_score=-1 best_rank=-1 best_len=9999 best_dir=

  for dir in "${base:a}"/*/*/(N); do
    dir="${dir%/}"
    name="${dir##*/}"

    if   [ "$name" = "$pattern" ];                                then score=3
    elif [[ "$name" == "$pattern"* ]];                            then score=2
    elif [[ "$name" == *"$pattern"* ]];                           then score=1
    elif _zsh_helpers_shortcut_matches "$name" "${shortcut[@]}"; then score=0
    else continue; fi

    rank=${ranks[$dir]:-0}

    if (( score > best_score )) || \
       { (( score == best_score )) && \
         { (( rank > best_rank )) || \
           { (( rank == best_rank )) && (( ${#name} < best_len )); }; }; }; then
      best_score=$score best_rank=$rank best_len=${#name} best_dir=$dir
    fi
  done

  if [ -z "$best_dir" ]; then
    echo "p: no project matching '$pattern'" >&2
    return 1
  fi

  cd "$best_dir"
}

_p() {
  (( CURRENT == 2 )) || return 1

  local base="${P_PROJECT_ROOT:-}"
  [[ -d "$base" ]] || return 1

  _zsh_helpers_complete "${base:a}"/*/*/(N:t)
}

compdef _p p
