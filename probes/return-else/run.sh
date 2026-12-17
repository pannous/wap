#!/usr/bin/env bash
# run.sh <tree> <file.wap>: the program run by the tree's compiler, as the tests run it
tree=$1
source "$tree/test/wap/compile.sh"
ran probe "$(cat "$2")"
