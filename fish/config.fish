if status is-interactive
    # Commands to run in interactive sessions can go here
    set fish_greeting

    # Exa Alias
    alias ls="exa -l --color=auto"
    alias villain "python3 ~/Documents/Tools/Villain/Villain.py"w
    alias hound "bash ~/Documents/Tools/hound/hound.sh"
    alias camphish "bash ~/Documents/Tools/CamPhish/camphish.sh"
    alias crowbar "python3 ~/Documents/Tools/crowbar/crowbar.py"
    alias linpeas "echo '/usr/share/peass-ng/linux/linpeas.sh'"
    alias penelope "python3 ~/Documents/Tools/penelope.py"

    alias grep="grep --color=auto"

    # Initialize Starship for Fish
    starship init fish | source
end

# strix
fish_add_path /home/playera/.strix/bin

# Created by `pipx` on 2026-08-19 08:02:01
set PATH $PATH /home/playera/.local/bin
