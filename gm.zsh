# git multi-worktree helper
#
# gm <branch>
#   branch checked out in another worktree -> cd into that worktree
#   branch only on origin -> create a local tracking branch

source "${${(%):-%x}:A:h}/match.zsh"

gm() {
  local branch="$1"

  if [ -z "$branch" ]; then
    echo "Usage: gm <branch>" >&2
    return 1
  fi

  local wt
  wt=$(git worktree list --porcelain 2>/dev/null | awk -v b="refs/heads/$branch" '
    /^worktree / { dir = substr($0, 10) }
    $0 == "branch " b { print dir; exit }
  ')

  if [ -n "$wt" ]; then
    cd "$wt"
    return
  fi

  local origin_ref="refs/remotes/origin/$branch"
  if [[ "$(git rev-parse --verify --symbolic-full-name "$origin_ref" 2>/dev/null)" == "$origin_ref" ]] &&
     ! git show-ref --verify --quiet "refs/heads/$branch"; then
    git switch --track -c "$branch" -- "$origin_ref"
    return
  fi

  git switch --no-guess -- "$branch"
}

_gm() {
  (( CURRENT == 2 )) || return 1

  local -a branches
  local ref
  for ref in ${(f)"$(git for-each-ref \
    --format='%(if)%(symref)%(then)%(else)%(refname)%(end)' refs/heads refs/remotes/origin 2>/dev/null)"}; do
    case "$ref" in
      refs/heads/*) branches+=( "${ref#refs/heads/}" ) ;;
      refs/remotes/origin/*) branches+=( "${ref#refs/remotes/origin/}" ) ;;
    esac
  done

  _zsh_helpers_complete "${branches[@]}"
}

compdef _gm gm
