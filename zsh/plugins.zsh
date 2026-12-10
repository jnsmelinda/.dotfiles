### Added by Zinit's installer
if [[ ! -f $HOME/.zinit/bin/zinit.zsh ]]; then
    print -P "%F{33}▓▒░ %F{220}Installing %F{33}DHARMA%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.zinit" && command chmod g-rwX "$HOME/.zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.zinit/bin" && \
        print -P "%F{33}▓▒░ %F{34}Installation successful.%f%b" || \
        print -P "%F{160}▓▒░ The clone has failed.%f%b"
fi

source "$HOME/.zinit/bin/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-rust \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-bin-gem-node
### End of Zinit's installer chunk

zinit wait lucid light-mode for \
    atinit'ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay' \
    Aloxaf/fzf-tab \
    zdharma-continuum/fast-syntax-highlighting \
    OMZP::colored-man-pages \
    blockf zsh-users/zsh-completions \
    atload'!_zsh_autosuggest_start' zsh-users/zsh-autosuggestions \

zinit snippet OMZL::completion.zsh
zinit snippet OMZL::git.zsh
export HIST_STAMPS='yyyy-mm-dd'
zinit snippet OMZL::history.zsh

zinit wait lucid light-mode for \
    djui/alias-tips \
    Tarrasch/zsh-bd \
    Valodim/zsh-curl-completion \
    rupa/z

export ASDF_GROOVY_DISABLE_JAVA_HOME_EXPORT=true
export ASDF_JAVA_CACHE_DIR="${TMPDIR:-/tmp}/asdf-java.cache/"
zinit wait lucid light-mode for \
    OMZP::asdf \
    pick'set-java-home.zsh' "$HOME/.asdf/plugins/java"
# prune cache:
# export ASDF_JAVA_CACHE_DIR="${TMPDIR:-/tmp}/asdf-java-$(whoami).cache/"
# ls -al "$ASDF_JAVA_CACHE_DIR"
# rm -rf "$ASDF_JAVA_CACHE_DIR"
# check settings:
# cat "$HOME/.asdfrc"

zinit wait svn lucid light-mode for \
    OMZP::mvn \
    blockf OMZP::docker-compose

zinit wait lucid light-mode for \
    OMZP::fzf

zinit lucid light-mode for \
    OMZP::git \
    pick'eaf.zsh' %HOME/.dotfiles/zsh

source $HOME/.dotfiles/zsh/async-prompt.zsh
