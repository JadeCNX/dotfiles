# Name the current herdr tab "<icon> <cwd basename>", e.g. " .dotfiles".
# Icon is a Nerd Font glyph picked by hashing the tab id: looks random, but stays
# the same for a tab across cd. Refreshed on shell start and on every cd.
[[ -n $HERDR_TAB_ID ]] || return

_herdr_tab_icons=(
  $'' $'' $'' $'' $'' $'' $'' $''
  $'' $'' $'' $'' $'' $'' $'' $''
  $'' $'' $'' $'' $'' $'' $'' $''
  $'' $'' $'' $'' $'' $'' $'' $''
)

_herdr_tab_name() {
  local c h=0
  for c in ${(s::)HERDR_TAB_ID}; do (( h = (h * 31 + #c) % 1000003 )); done
  herdr tab rename $HERDR_TAB_ID "$_herdr_tab_icons[h % $#_herdr_tab_icons + 1] ${PWD:t}" &>/dev/null &!
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _herdr_tab_name
_herdr_tab_name
