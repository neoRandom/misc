# Silently drop completion listings that would trigger
# "zsh: do you wish to see all N possibilities?"
#
# Place in ~/.zshrc AFTER the line that sources zsh-autocomplete.
# Assumes LISTMAX is unset or 0 (zsh then asks when list lines >= $LINES).
# Covers as-you-type listing. Does not cover a second Tab, Ctrl-D, or a key
# bound to list-choices.

.suppress-huge-list() {
  (( compstate[list_lines] >= LINES )) && compstate[list]=''
}

# compinit empties comppostfuncs, and zsh-autocomplete runs compinit at the
# first prompt, so register from a one-shot precmd hook.
.arm-suppress-huge-list() {
  comppostfuncs+=( .suppress-huge-list )
  add-zsh-hook -d precmd .arm-suppress-huge-list
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd .arm-suppress-huge-list
