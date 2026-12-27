# How the rules are checked, and how fast they are

## Counts of legal moves

`perft:` counts the sequences of legal moves of some length. It is the usual test
of a move generator, because the right counts are published:

```smalltalk
ChPosition initial perft: 3. "8902"
```

`ChPerftTest` checks the six positions of the
[Chess Programming Wiki](https://www.chessprogramming.org/Perft_Results), and
some of Chess960. It runs with the other tests.

`ChPerftSuite` checks a whole file of counts. The files `random.perft` and
`chess960.perft` of python-chess hold thousands of positions.

## Speed

`perft: 5` from the starting position counts 4,865,609 sequences. This takes
about 0.35 seconds on an Apple M5 Max, with Pharo 13, 14 and 15. That is about 14
million per second. Other positions give between 8 and 18 million per second.

As most programs do, `perft:` does not play the last move of a sequence: it only
counts the legal moves. To measure it on your computer:

```smalltalk
[ ChPosition initial perft: 5 ] timeToRun
```

## Comparison with python-chess

Real games find what chosen positions do not. For each position of thousands of
games, the library and [python-chess](https://github.com/niklasf/python-chess)
each write one line, and the lines must be the same. A line holds:

- the move in SAN and in UCI, and its marks;
- the position in FEN, and how many legal moves it has;
- how the game ended there, without and with the claim of a player;
- the comments.

The library also writes each game in PGN again. It must read the same game back,
and python-chess must read the same game too.

The database has a few games that nobody can replay, because their first position
is missing. Both libraries must refuse the same games.

This runs in the workflow `optional.yml`, on games of standard chess and of
Chess960. To run it yourself on macOS or Linux, you need `curl`, `zstd` and
Python 3:

```sh
python3 -m venv python
. python/bin/activate
pip install --require-hashes --requirement conformance/requirements.txt
conformance/download.sh "$PWD/conformance-data"
```

Load the group `Tests` in an image that was started with the environment variable
`CHESS_CONFORMANCE`, which holds the whole path of `conformance-data`. Then run
`ChConformanceFilesTest`. At the end, compare:

```sh
conformance/compare.sh "$PWD/conformance-data"
```

The test takes every `*.pgn` and `*.perft` file of the folder, so you can add your
own. `conformance/random_games.py` makes games of random moves, with variations,
comments and marks. They reach positions that people avoid.

## Where the files come from

Nothing of this is in the repository. `conformance/download.sh` downloads each
file at a fixed version, and checks its SHA-256.

| Files | Source | Licence |
| --- | --- | --- |
| Games | [Lichess database](https://database.lichess.org) | CC0 |
| Counts | [python-chess](https://github.com/niklasf/python-chess/tree/master/examples/perft) | GPL-3.0 or later |
| The module `chess` | [python-chess](https://pypi.org/project/chess/) | GPL-3.0 or later |

## The tests with an engine

The tests of the group `EngineTests` that need a real engine are skipped, unless
the environment variable `CHESS_ENGINE` holds the path of one. One of them plays
a game against it until its end, and checks that the program is gone.
