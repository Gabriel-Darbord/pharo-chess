# Chess for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-chess/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-chess/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Play chess in Pharo, look at games, and use chess in your own programs.

![The window to play in](docs/images/window-light.png)

- **A game to play**: a window where you play a person, an opponent written in Pharo,
  or Stockfish. It starts from any position, takes moves back, and opens and saves
  PGN.
- **An opponent in Pharo**: five levels, the lowest for a beginner. There is nothing
  to install.
- **A board** made with [Bloc](https://github.com/pharo-graphics/Bloc), for your own
  windows too, and games as animated GIF.
- **Rules**: positions, all legal moves, and every end of a game: checkmate,
  stalemate, repetition, 50 and 75 moves, not enough material. Chess960 too.
- **Notations**: FEN, moves such as `Nf3` and `g1f3`, and PGN with its
  comments, variations and marks. An error says where it is in the text.
- **Engines**: play against a UCI engine such as Stockfish, or let it analyse a
  position with several lines. The image is never blocked.

## Play

Load the window, and open it. It is also in the menu, under `Tools > Chess`.

```smalltalk
Metacello new
	baseline: 'Chess';
	repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
	load: 'Window'.

(Smalltalk at: #ChGameWindow) open
```

Drag a piece, or click it and then click its new square.

![A game of 1858 between Paul Morphy and two amateurs](docs/images/game.gif)

## Use the library

The library is for Pharo what
[python-chess](https://github.com/niklasf/python-chess) is for Python:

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
other groups, send `load: #( 'Window' 'Engine' )` in place of `load`:

- `Core`: the rules and the notations. It is the default.
- `Window`: the window to play in, with the board and the opponent. With `Engine`
  too, it also offers Stockfish.
- `Board`: the board alone, and the GIF. It loads Bloc.
- `Opponent`: the opponent in Pharo alone. It needs nothing but Pharo.
- `Engine`: the client for UCI engines. It also loads
  [OSSubprocess](https://github.com/pharo-contributions/OSSubprocess), and runs
  on macOS and Linux. The engine itself is a program that you install.
- `Conformance`: the comparison with published counts and with python-chess, and
  matches between two players.
- `Tests`, `EngineTests`, `OpponentTests`, `BoardTests` and `WindowTests`: the tests.
- `all`: every group.

## What it does not cover

- Chess960 is the only variant.
- There is no clock, and no game over the network.
- The window does not show what an engine thinks of a position. The library does:
  see [Engines](docs/engines.md).
- It does not read opening books or endgame tables.
- Engines do not run on Windows, because OSSubprocess does not.

## Documentation

- [The window to play in](docs/window.md)
- [The opponent in Pharo, and how strong it is](docs/opponent.md)
- [The board](docs/board.md)
- [An animated picture of a game](docs/gif.md)
- [Positions and rules](docs/positions.md)
- [FEN, moves and PGN](docs/notations.md)
- [Engines](docs/engines.md)
- [How the rules are checked, and how fast they are](docs/conformance.md)
- [Changes](CHANGELOG.md)

## Licence

[MIT](LICENSE). The drawings of the pieces are by Colin M.L. Burnett, under a BSD
licence: see [NOTICE](NOTICE.md).
