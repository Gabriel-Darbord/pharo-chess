#!/bin/sh
# Download the files that ChConformanceFilesTest reads.
#
#     conformance/download.sh FOLDER
#
# The page docs/conformance.md says where they come from, and under which licence.
set -eu

folder=$1
suites=https://raw.githubusercontent.com/niklasf/python-chess/3516d7c6c0879af724c2855fac5a304a4ef40949/examples/perft
lichess=https://database.lichess.org
mkdir -p "$folder/downloads"

# fetch URL SHA256 NAME
fetch() {
  curl --fail --silent --show-error --location --retry 3 --output "$folder/downloads/$3" "$1"
  sum=$(shasum -a 256 "$folder/downloads/$3" | cut -d ' ' -f 1)
  [ "$2" = 0 ] && echo "UNPINNED $1 $sum" && return
  if [ "$sum" != "$2" ]; then
    echo "$1 changed: its SHA-256 is $sum, not $2" >&2
    exit 1
  fi
}

# first COUNT NAME writes the first games of a month of Lichess.
first() {
  zstd --decompress --stdout --quiet "$folder/downloads/$2.pgn.zst" 2>/dev/null |
    awk -v count="$1" '/^\[Event / { games++ } games > count { exit } { print }' > "$folder/$2.pgn"
  echo "$2: $(grep -c '^\[Event ' "$folder/$2.pgn") games"
}

fetch "$suites/random.perft" 8f7aee8acaa2a988cc117befceb7c0d8d3304fa5749861d561ba95fceb1fecdd random.perft
fetch "$suites/chess960.perft" c60d64d9a18a88c243a856efc4fcab9ea43c190be4420d6c972f3b72f03c50ec chess960.perft
cp "$folder"/downloads/*.perft "$folder"

fetch "$lichess/standard/lichess_db_standard_rated_2013-01.pgn.zst" 0 standard.pgn.zst
fetch "$lichess/chess960/lichess_db_chess960_rated_2018-01.pgn.zst" 0 chess960.pgn.zst
curl -sSf "$lichess/standard/sha256sums.txt" | grep standard_rated_2013-01 || true
curl -sSf "$lichess/chess960/sha256sums.txt" | grep chess960_rated_2018-01 || true
first 10000 standard
first 5000 chess960
