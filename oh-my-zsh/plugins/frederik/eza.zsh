alias __eza_long="eza --long --git --no-quotes --icons=always"
alias __eza_long_all="__eza_long -a"
alias __eza_long_concise="__eza_long --no-filesize --no-user --no-permissions"
alias __eza_long_tree="__eza_long_concise --tree"
alias __eza_long_tree_all="__eza_long_concise --tree -a"

# `ls` takes the usual GNU ls flags and displays the result with eza. eza gives
# some of the same letters another meaning (-t, -S, -h, -F, -a), so they are
# translated here. Anything not translated, and any output that is not a
# terminal (pipes, redirects, $(ls)), goes to the real ls.
unalias ls 2>/dev/null
function ls {
  emulate -L zsh
  local arg flag sort="" long="" reverse="" only_paths=""
  local -a opts paths

  if [[ ! -t 1 ]] || (( ! $+commands[eza] )); then
    command ls "$@"
    return
  fi

  for arg in "$@"; do
    if [[ -n $only_paths || $arg != -?* ]]; then
      paths+=("$arg")
    elif [[ $arg == -- ]]; then
      only_paths=1
    elif [[ $arg == -[^-]* ]]; then
      for flag in ${(s::)arg#-}; do
        case $flag in
          l) long=1 ;;
          a) opts+=(-a -a) ;;       # with . and ..
          A) opts+=(-a) ;;
          t) sort=time ;;
          S) sort=size ;;
          r) reverse=1 ;;
          h) ;;                     # eza sizes are always human-readable
          F) opts+=(--classify=auto) ;;
          1|d|R) opts+=(-$flag) ;;
          *) command ls --color=auto "$@"; return ;;
        esac
      done
    else
      command ls --color=auto "$@"
      return
    fi
  done

  [[ -n $long ]] && opts+=(--long --group --git)
  case $sort in
    time) opts+=(--sort=age) ;;     # newest first
    size) opts+=(--sort=size)       # eza sorts smallest first, ls largest first
          [[ -n $reverse ]] && reverse="" || reverse=1 ;;
  esac
  [[ -n $reverse ]] && opts+=(--reverse)

  # Without a path, eza may wait for file names on stdin.
  (( $#paths )) || paths=(.)
  command eza --no-quotes --icons=auto $opts -- "${paths[@]}"
}

alias l="__eza_long_concise"
alias ll="ls -l"
alias la="ls -la"
alias lsa="la"

alias lt="__eza_long_tree"
alias lt1="__eza_long_tree -L=1"
alias lt2="__eza_long_tree -L=2"
alias lt3="__eza_long_tree -L=3"
alias lt4="__eza_long_tree -L=4"
alias lt5="__eza_long_tree -L=5"

alias lat="__eza_long_tree_all"
alias lat1="__eza_long_tree_all -L=1"
alias lat2="__eza_long_tree_all -L=2"
alias lat3="__eza_long_tree_all -L=3"
alias lat4="__eza_long_tree_all -L=4"
alias lat5="__eza_long_tree_all -L=5"

alias tree="__eza_long_tree"
alias treea="__eza_long_tree_all"
