#!/bin/bash

# Print the number of pending repo + AUR updates. System python first, same reason as the paru alias in .zshrc.
export PATH=/usr/bin:$PATH

# Each monitor's bar runs this at the same time, and parallel checkupdates runs fail on their shared database.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/wayle-updates.lock"
flock 9

{
    checkupdates
    paru -Qua
} 2>/dev/null | wc -l
