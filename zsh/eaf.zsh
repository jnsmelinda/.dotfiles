export EDITOR='code --wait'
export EDITOR_NOWAIT='code'
export BAT_STYLE='full'
export BAT_PAGER='less -rRXF'
export GPG_TTY=$(tty)
export FZF_DEFAULT_OPTS='--height=~100% --layout=reverse'
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window up:3:hidden:wrap --bind 'ctrl-/:toggle-preview' --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort' --color header:italic --header 'Press enter to execute, ^Y to copy, ^/ to preview'"
export FZF_CTRL_T_OPTS="--preview 'bat --color always {}' --bind='enter:execute(code {})+abort' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
export FZF_ALT_C_OPTS="--preview 'tree -C {}'"
export COPYFILE_DISABLE=1 # so that tar works properly on mac

export PATH="/opt/homebrew/bin/openssl:$PATH"
export PATH="/opt/homebrew/opt/curl/bin:$PATH"
export PATH="$PATH:/usr/local/sbin:/opt/homebrew/sbin"
export MANPATH="/usr/local/man:$MANPATH"

export TZ_LIST='US/Eastern,CET'

unset JAVA_HOME

# fzf-tab
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath'
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' prefix ''

alias dotfiles="$EDITOR_NOWAIT $HOME/.dotfiles"
alias la='ls -alh'
alias ls='eza --time-style long-iso --git --icons'
alias cat='bat'
alias ncdu='ncdu --color dark -rr -x --exclude .git --exclude node_modules'
alias visualvm='/Applications/VisualVM.app/Contents/MacOS/visualvm --jdkhome $JAVA_HOME'
alias jmc='/Applications/JDK\ Mission\ Control.app/Contents/MacOS/jmc -vm $JAVA_HOME/bin'
alias glg="git log --color=always --decorate=short --oneline | fzf --reverse --multi --ansi --nth 2.. --preview 'git show {+1} | delta' --bind='enter:execute(git show {1})+abort'"
alias gst="git -c color.status=always status --short | fzf --reverse --multi --ansi --nth -1 --preview 'git diff HEAD {-1} | delta' --preview-window=down:95%"
alias ghi="gh issue list | fzf --reverse --multi --ansi --preview 'gh issue view {1} | bat -p -l md --color always' --bind='enter:execute(gh issue view {1} --web)+abort' --preview-window=down:75%"
alias ghpr="gh pr list | fzf --reverse --multi --ansi --preview 'gh pr view {1} | bat -p -l md --color always' --bind='enter:execute(gh pr view {1} --web)+abort' --bind='ctrl-o:execute(gh pr checkout {1})+abort' --header 'Enter: open in web, ^O: checkout locally' --preview-window=down:75%"
alias trim="awk '{\$1=\$1};1'"
alias wttr="curl 'https://wttr.in/Bellevue?m'"
alias wttr+="curl 'https://v2.wttr.in/Bellevue?m'"
alias moon="curl 'https://wttr.in/Moon'"

alias docker-test='docker run docker/whalesay cowsay Hello World!'
alias docker-stop-all='docker stop $(docker ps -q)'
alias docker-rm-all='docker rm $(docker ps -aq)'
alias docker-rmi-all='docker rmi -f $(docker images -aq)'
alias docker-destroy-all='docker-stop-all && docker-rm-all && docker-rmi-all'

function pidof() {
	pgrep -x "$1"
}

function killpidof() {
    if [ $# -eq 1 ]; then
        sudo kill `pidof $1`
    else
        echo "Usage: $0 <commandName>"
    fi
}

function cmdof() {
    if [ $# -eq 1 ]; then
        ps ax | grep $1
    else
        echo "Usage: $0 <commandName>"
    fi
}

function wholistens() {
    sudo lsof -PiTCP -sTCP:LISTEN
}

function print-colors() { # colors is occupied by zinit (zinit self-update uses it)
    for i in {0..255} ; do
        printf "\x1b[48;5;%sm%3d\e[0m " "$i" "$i"
        if (( i == 15 )) || (( i > 15 )) && (( (i-15) % 6 == 0 )); then
            printf "\n";
        fi
    done
}

function me() {
    curl -s cli.fyi/me
}

function myip() {
    echo "hostname: $(hostname)"
    echo "local: $(mylocalip)"
    echo "public: $(mypublicip)"
}

function mylocalip() {
    ipconfig getifaddr en0
    # ipconfig getifaddr en1 || ipconfig getifaddr en0
}

function mypublicip() {
    # curl --silent 'https://ifconfig.io'
    # curl --silent 'https://v4.ipify.io'
    curl --silent 'https://api.ipify.org'
}

function clipboard-fix() {
    echo 'restarting clipboard services...'
    killall pbs
    killall pboard
    launchctl start com.apple.pboard
    launchctl start com.apple.pbs
    killall Finder
    echo 'please restart your apps'
}

function dns-flush() {
    sudo dscacheutil -flushcache
    sudo killall -HUP mDNSResponder
}

function dns-setup() {
    services=$(networksetup -listallnetworkservices | grep 'Wi-Fi\|Ethernet\|USB')
    while read -r service; do
        echo "Setting DNS for $service"
        networksetup -setdnsservers "$service" '1.1.1.2' '1.0.0.2' '1.1.1.1' '1.0.0.1' '2606:4700:4700::1111' '2606:4700:4700::1001' '8.8.8.8' '8.8.4.4'
    done <<< "$services"
}

function dns-reset() {
    services=$(networksetup -listallnetworkservices | grep 'Wi-Fi\|Ethernet\|USB')
    while read -r service; do
        echo "Resetting DNS for $service"
        networksetup -setdnsservers "$service" empty
    done <<< "$services"
}

function quarantine-fix {
    if [ "$#" -ne 1 ]; then
        echo "Usage: $0 <app-path>";
    else
        xattr -rd com.apple.quarantine "$1"
    fi
}

function update() {
    echo 'zsh upgrade...'
    "$ZSH/tools/upgrade.sh"

    echo 'zinit update...'
    zinit self-update
    zinit update --parallel

    echo 'brew update, upgrade, cleanup...'
    brew update
    brew upgrade # --greedy
    brew upgrade --cask
    brew cleanup

    echo 'tldr update...'
    tldr --update

    echo 'asdf plugin update...'
    asdf plugin update --all

    echo 'npm update...'
    npm update npm -g && npm update -g

    echo 'softwareupdate update...'
    softwareupdate -i -a
}

function install-completions() {
    # first create completion file, e.g.: kind completion zsh > /usr/local/share/zsh/site-functions/_kind
    autoload -U compinit && compinit
}
