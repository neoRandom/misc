# suppress-huge-completion.zsh

## What it is

A Zsh completion hook that silently drops a completion list too tall for the
screen. It hides both the list and the question Zsh would ask about it:

    zsh: do you wish to see all 5580 possibilities (5582 lines)?

Lists that fit on screen are unchanged.

## Why it was created

With zsh-autocomplete, typing `uvx ` (no Tab) raised that question and
interrupted typing. The `n` or Backspace pressed in response could end up on the
command line.

Zsh 5.9 has no option that answers "no" automatically, and a large `LISTMAX`
prints the whole list instead.

## Usage

Copy the script, then source it in `~/.zshrc` **after** zsh-autocomplete:

    source /path/to/zsh-autocomplete/zsh-autocomplete.plugin.zsh
    source /path/to/suppress-huge-completion.zsh

Start a new shell.

## How it works

- A completion post-function sets `compstate[list]=''` when the list needs at
  least `$LINES` lines.
- It is registered from a one-shot `precmd` hook, because `compinit` empties
  `comppostfuncs`.

## Limits

- Assumes `LISTMAX` is unset or `0`.
- A second Tab, Ctrl-D or a key bound to `list-choices` can still ask.
- Tested with Zsh 5.9, zsh-autocomplete and a test completion with 5580
  candidates. The original `uvx` case was not reproduced.
