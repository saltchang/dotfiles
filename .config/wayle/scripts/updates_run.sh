#!/bin/bash

# System python first, same reason as the paru alias in .zshrc.
export PATH=/usr/bin:$PATH
paru -Syu
read -r -n 1 -p "Press any key to exit..."
