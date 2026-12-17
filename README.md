# zsh-helpers

[![CI](https://github.com/nikku/zsh-helpers/actions/workflows/CI.yml/badge.svg)](https://github.com/nikku/zsh-helpers/actions/workflows/CI.yml)

Zsh utilities for navigating projects and Git branches.

## Install

Run `./bin/setup` and add the printed configuration to your `~/.zshrc`, after `compinit`.

## `p <pattern>`

Jumps to a project at `$P_PROJECT_ROOT/<owner>/<name>`.

Matches project names by precedence:

1. Exact: `p properties-panel`
2. Prefix: `p prop`
3. Substring: `p panel`
4. Shortcut, ordered word prefixes across dashes and CamelCase: `p b-elem-tem` → `bpmn-js-element-templates`, `p f-h` → `FreeHand`

Within the same tier, the most visited project wins (if [z](https://github.com/rupa/z) is used), then the shortest name.

Tab [completes](#completion) project names.

## `gm <branch>`

Switches to a Git branch, aware of worktrees:

* Branch checked out in another worktree: changes into that worktree
* Branch only on `origin`: creates a local branch tracking it
* Otherwise: switches to the local branch

Tab [completes](#completion) local branches and `origin` branches by name. Branches of other remotes are not completed or checked out implicitly.

Unlike `p`, `gm` only switches to exact branch names; use completion to search.

## Completion

Both utilities complete names by precedence:

1. Prefix: `prop` → `properties-p`
2. Dash-separated word prefixes: `prop-p` → `properties-panel`
3. Substring: `page` → `multipage-container`
4. Shortcut, ordered word prefixes across dashes and CamelCase: `b-prop` → `bpmn-js-properties-panel`, `f-h` → `FreeHand`

If a substring or shortcut matches multiple names, the first Tab lists them and keeps your input; the next Tab cycles through them.

## Development

Prepare the project by installing Zsh, Git, and GNU coreutils (for `timeout`).

Run all tests from the repository root:

```sh
zsh test/run.zsh
```
