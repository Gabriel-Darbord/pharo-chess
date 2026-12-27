#!/bin/sh
# Compare what Pharo wrote about the games of a folder with python-chess.
#
#     conformance/compare.sh FOLDER
#
# ChConformanceFilesTest writes FOLDER/pharo first. For each file of games, this
# checks that both reports are the same, and that python-chess reads the games
# that Pharo wrote as it reads the first ones.
set -eu

folder=$1
here=$(dirname "$0")
mkdir -p "$folder/python"

for games in "$folder"/*.pgn; do
  name=$(basename "$games" .pgn)
  python3 "$here/report.py" "$games" "$folder/python/$name.txt"
  python3 "$here/report.py" "$folder/pharo/$name.pgn" "$folder/python/$name.written.txt"
  diff "$folder/python/$name.txt" "$folder/pharo/$name.txt" | head -20
  cmp "$folder/python/$name.txt" "$folder/pharo/$name.txt"
  cmp "$folder/python/$name.txt" "$folder/python/$name.written.txt"
  echo "$name: $(wc -l < "$folder/python/$name.txt") lines, no difference"
done
