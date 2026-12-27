# Chess for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-chess/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-chess/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

A chess library for Pharo, as [python-chess](https://github.com/niklasf/python-chess)
is for Python. It has no user interface: it is made for the programs that need chess.

- **Rules**: positions, all legal moves, and every end of a game: checkmate,
  stalemate, repetition, 50 and 75 moves, not enough material. Chess960 too.
- **Notations**: FEN, moves such as `Nf3` and `g1f3`, and PGN with its
  comments, variations and marks. An error says where it is in the text.
- **Engines**: play against a UCI engine such as Stockfish, or let it analyse a
  position with several lines. The image is never blocked.

## Example

```smalltalk
| position game |
position := ChPosition initial playAllSan: 'e4 e5 Qh5 Nc6 Bc4 Nf6'.
position legalMoves size. "43"
position fen. "'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4'"

position := position playSan: 'Qxf7#'.
position outcome reason. "#checkmate"
position outcome result. "'1-0'"

game := ChGame fromPgn: '1. e4 e5 (1... c5 { The Sicilian }) 2. Nf3 $1 *'.
game last position isCheck. "false"
(game root next children collect: [ :node | node san ]) asArray. "#('e5' 'c5')"
```

## Load it

```smalltalk
Metacello new
	baseline: 'Chess';
	repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
	load
```

This loads the rules and the notations, which need nothing but Pharo. To load
other groups, send `load: #( 'Core' 'Engine' )` in place of `load`:

- `Core`: the rules and the notations. It is the default.
- `Engine`: the client for UCI engines. It also loads
  [OSSubprocess](https://github.com/pharo-contributions/OSSubprocess), and runs
  on macOS and Linux. The engine itself is a program that you install.
- `Conformance`: the comparison with published counts and with python-chess.
- `Tests` and `EngineTests`: the tests of the other groups.
- `all`: every group.

## What it does not cover

- There is no board to look at, and no window.
- Chess960 is the only variant.
- It does not play by itself: a move to play comes from an engine.
- It does not read opening books or endgame tables.
- Engines do not run on Windows, because OSSubprocess does not.

## Documentation

- [Positions and rules](docs/positions.md)
- [FEN, moves and PGN](docs/notations.md)
- [Engines](docs/engines.md)
- [How the rules are checked, and how fast they are](docs/conformance.md)
- [Changes](CHANGELOG.md)

## Licence

[MIT](LICENSE)
