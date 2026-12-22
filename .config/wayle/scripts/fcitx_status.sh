#!/bin/bash

# fcitx5-remote: 0 = none, 1 = English (inactive), 2 = Bopomofo (active)
if [[ "$(fcitx5-remote)" == "2" ]]; then
    echo "注"
else
    echo "英"
fi
