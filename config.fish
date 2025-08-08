export XDG_CURRENT_DESKTOP="sway"
export TERMINFO="/usr/share/terminfo"
export PAGER=less
alias ls="exa"
alias emacscli="emacs -nw"
alias cellij="zellij --layout /Users/ben/.config/zellij/clean.kdl"
alias bye="exit"
alias gs="git status -s"
source "$HOME/.cargo/env.fish"
export RINGMACADDR="90:48:6C:73:1C:8E"    
export PATH="/home/ben/go/bin:/opt/homebrew/bin:$HOME/.cargo/bin:$PATH:/opt/local/bin:/usr/local/go/bin:/opt/zig"
export EDITOR="nvim" #end of an era
export VISUAL="nvim" #end of an era
export TZ="America/New_York"
export MANPAGER="nvim +Man!"
alias Hw="VISUAL='emacs -nw' jrn -c '/c/jrn/planner.toml'"
alias hw="VISUAL='emacs -nw' jrn -c '/c/jrn/planner.toml' edit-today"
alias dl="yt-dlp -x --audio-format mp3"

function gac --description "git add \$1 && git commit -sm \$2"
    git add $argv[1] && git commit -sm $argv[2]
end

function kill_monkbd_ps
    for item in (ps -A | rg fish | rg "\?")
        kill -9 (echo $item | rg -o '[0-9]{4,7}')
    end
end

function if_playing_else
    if [ (playerctl status) = "Playing" ]
        echo $argv[1]
    else
        echo $argv[2]
    end
end

function get_song
    playerctl metadata | rg ":title" | sed 's/:title/\n/g' | tail -n1 | sed 's/  //g'
end

function mon_kbd
    while true
        set kb (swaymsg -t subscribe '["input"]'\
            | jq --unbuffered 'select(.change = "xkb_layout")'\
            | rg "xkb_active_layout_name" \
            | sed 's/\"xkb_active_layout_name\": //g' \
            | sed 's/"//g' \
            | sed 's/,//g' \
            | sed 's/ //g')
        zenity --notification --text "KB/CHANGE: $kb"
        echo "CHANGE_KBD: $kb"
    end
end

function mon_kbd2
    set kb (swaygetkbd)
    while true
        set new_kb (swaygetkbd)
        if [ $kb != $new_kb ]
            zenity --notification --text "Keyboard Layout: $new_kb"
            set kb $new_kb
        end
    end
end

set -x PATH "/Library/Frameworks/Python.framework/Versions/3.11/bin" "$PATH"

function music_command
    echo -n $1 > /tmp/player.pipe
end

function play_music
    echo -n "p" > /tmp/player.pipe
end

function next_music 
    echo -n ">" > /tmp/player.pipe
end

function back_music
    echo -n "<" > /tmp/player.pipe
end

function move_backward_music
    echo -n "\e[D" > /tmp/player.pipe
end

function move_forward_music
    echo -n "\e[C" > /tmp/player.pipe
end

function quit_music
    echo -n "q" > /tmp/player.pipe
end

function pplayer
    set -f name /tmp/player.pipe
    rm -rf $name
    mkfifo $name
    mplayer $argv < $name 
end

function get_todos
    set -l todos (wc -l ~/todo.md | sed 's/ \/home\/ben\/todo\.md//')
    if [ "$todos" != "0" ]
        echo "$(set_color red)(T$todos) "
    end
end

function play_folder
    for song in (/bin/ls .)
        zenity --notification --text "Playing \"$song\"" &>/dev/null
        echo "$(set_color yellow):: $(set_color blue)Playing $(set_color green)\"$song\""
        play $song &>/dev/null
    end
end

function qutebrowser_is_open
    set -l command (ps -A | grep "qutebrowser" | wc -l)
    if [ "$command" != 0 ]
        true
    else
        false
    end
end

function set_dark_mode
    zenity --notification --text "Dark Mode Enabled"
    if qutebrowser_is_open
        qutebrowser :config-source
    end
    echo -n "dark" > ~/.color_theme
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
end

function set_light_mode
    zenity --notification --text "Light Mode Enabled"
    if qutebrowser_is_open
        qutebrowser :config-source
    end
    echo -n "light" > ~/.color_theme
    export COLOR_THEME="light"
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
    echo (cat ~/.config/gtk-4.0/settings.ini | sed 's/dark-theme\=1/dark-theme\=0/g')# > ~/.config/gtk-4.0/settings.ini
end

function is_dark_mode
    if [ "$(cat ~/.color_theme)" = "dark" ]
        echo "dark"
    else if [ "$(cat ~/.color_theme)" = "light" ]
        echo "light"
    end
end

function get_volume
    set -l vol (pactl get-sink-volume @DEFAULT_SINK@ | rg -o "[0-9]{0,3}%")
    set -l left (echo $vol | head -n1)
    set -l right (echo $vol | tail -n1)
    echo "($left)"
end

function bye
    zellij ka -y
    exit
end

function cidtottf -d "u/def fn"
    fontforge -lang=FF -c 'Open($1); Generate($2); Close();' $1 $2
end

function brightness
    brightnessctl | rg -o "([0-9]{0,3}%)" | rg -o "[0-9]{0,3}"
end

function move_to_work -a "Moves given directory to ~/work directory"
    mv $argv[1] ~/work/$argv[1] && echo "Moved $argv[1] to ~/work!"
end

function get_battery_thing_no_color
    set -l batt (get_batt)
    set -l charging (batt_get_charging)
    
    echo "$charging$batt%"
end

function get_battery_thing
    set -l batt (get_batt)
    set -l batt_clr (color_from_num $batt)
    set -l charging (batt_get_charging)

    if [ "$batt" = "100" ]
        echo ""
    else
        echo "$(color $batt_clr "$charging$batt% ")"
    end
end

function batt_get_charging
    if [ "$(upower -i /org/freedesktop/UPower/devices/battery_macsmc_battery  | rg "state:" | rg -o "discharging")" = "discharging" ]
        echo ""
    else
        echo "↑"
    end
end

function get_batt
    upower -i /org/freedesktop/UPower/devices/battery_macsmc_battery | rg "percentage:" | rg -o "[0-9]{1,3}"
end
function color_from_num
    set -l num $argv[1]

    if [ "$num" -gt 100 ]
        echo "Error: num is greater than 100! What the!?"
    else if [ "$num" -gt 60 ]
        echo "green"
    else if [ "$num" -gt 25 ]
        echo "yellow"
    else
        echo "red"
    end
end

function get_dollar_or_hash
    if fish_is_root_user
        echo "#"
    else
        echo "\$"
    end
end

function get_dir_nice
    set -l uname (whoami)
    set -l pdir (dirname $PWD)

    if [ $pdir = "/home" ]
        if [ $PWD = $HOME ]
            echo "~"
        else
            echo "~$(basename $PWD)"
        end
    else
        echo (basename $PWD)
    end
end

function fish_prompt
    set -l todos (get_todos)
    set -l uname (whoami)
    set -l hname (hostname)
    set -l dir (get_dir_nice)
    set -l batt $(get_battery_thing)
    set -l thing (get_dollar_or_hash)
   
    echo "$todos$batt\
$(blue '[')\
$(cyan $uname)\
$(green '@')\
$(yellow $hname)\
 $(red $dir)\
$(blue ']')$thing "
end

function mkcd
    mkdir $argv
    cd $argv
end

if status is-interactive
    if [ "$TMUX" = "" ] 
        tmux a
    end
end

function cyan
    echo "$(set_color cyan)$argv[1]$(set_color normal)"
end

function blue
    echo "$(set_color blue)$argv[1]$(set_color normal)"
end

function red
    echo "$(set_color red)$argv[1]$(set_color normal)"
end

function green
    echo "$(set_color green)$argv[1]$(set_color normal)"
end

function yellow
    echo "$(set_color yellow)$argv[1]$(set_color normal)"
end

function magenta
    echo "$(set_color magenta)$arv[1]$(set_color normal)"
end

function color 
    echo "$(set_color $argv[1])$argv[2]$(set_color normal)"
end
