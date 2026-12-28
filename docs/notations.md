# FEN, moves and PGN

## FEN

`ChPosition fromFen:` reads a position, and `fen` writes it.

- The two counters at the end may be missing. They are then 0 and 1.
- For Chess960, castling is read as `KQkq` and as the letters of the files of the
  rooks, such as `HAha`. It is written as `KQkq`. The letter of the file is
  written only when another rook stands farther out on the same side.
- The square of en passant is written only when a pawn can capture there.

## Moves

There are two ways to write a move:

- **SAN**, such as `Nf3`, is for people. Use `moveFromSan:`, `playSan:` and
  `sanOf:`.
- **UCI**, such as `g1f3`, is for engines. Use `moveFromUci:`, `playUci:` and
  `uciOf:`.

```smalltalk
| position |
position := ChPosition fromFen: '4k3/P7/8/8/8/8/8/R3K2R w KQ - 0 1'.
position sanOf: (position moveFromUci: 'a7a8q'). "'a8=Q+'"
position sanOf: (position moveFromUci: 'e1c1'). "'O-O-O'"
position uciOf: (position moveFromSan: 'Rf1'). "'h1f1'"
```

SAN is read with some freedom, because old files are not strict: `0-0` for
`O-O`, `e8Q` for `e8=Q`, `Ng1f3` for `Nf3`, and a missing or wrong `+` or `#`.
It is always written in the strict form.

`--`, `Z0` and `0000` pass the turn. This is never a legal move, but annotated
games use it.

## A game

`ChGame` is a game as PGN describes it: tags, a tree of moves, and a result.

```smalltalk
| game |
game := ChGame new.
game tagAt: 'White' put: 'Anna'.
game tagAt: 'Black' put: 'Boris'.
game playSan: 'e4'.
game playSan: 'e5'.
game last comment: 'The open game'.
game last parent playSan: 'c5'.
game result: '1/2-1/2'.
game pgn
```

The tree is made of instances of `ChGameNode`. A node is a move, with the
position after it. The first child of a node goes on with the main line. Each
other child starts a variation.

```smalltalk
| game node |
game := ChGame fromPgn: '1. e4 $1 e5 { Solid } (1... c5 2. Nf3) 2. Nc3 *'.
node := game root next.
node san. "'e4'"
node marks asArray. "#(1)"
node next comment. "'Solid'"
(node children collect: [ :each | each san ]) asArray. "#('e5' 'c5')"
(game root mainLine collect: [ :each | each san ]) asArray. "#('e4' 'e5' 'Nc3')"
game last position fullmoveNumber. "2"
```

A mark is the number that PGN calls NAG. `!`, `?`, `!!`, `??`, `!?` and `?!` are
read as the marks 1 to 6, and written as `$1` to `$6`.

`promote:` and `remove:` change the order of the variations.

## Files of games

`ChPgnReader` reads one game after the other from a stream, so the size of the
file does not matter. `ChPgnWriter` writes games on a stream.

```smalltalk
| games text |
text := String streamContents: [ :stream |
	| writer |
	writer := ChPgnWriter on: stream.
	writer write: (ChGame fromPgn: '1. e4 e5 1/2-1/2').
	writer write: (ChGame fromPgn: '1. d4 d5 *') ].
games := (ChPgnReader on: text readStream) upToEnd.
games size. "2"
games first result. "'1/2-1/2'"
```

For a file, use the stream of `readStreamDo:`. Its encoding is UTF-8.

```smalltalk
'games.pgn' asFileReference readStreamDo: [ :stream |
	(ChPgnReader on: stream) do: [ :game | Transcript show: (game tagAt: 'White'); cr ] ]
```

A game that is written is read back the same: tags, moves, comments, variations,
marks and result. The text itself can differ, for example in its line ends.

A game that starts from another position has the tag `FEN`. A Chess960 game has
the tag `Variant` too.

## Errors

A text that cannot be read signals `ChNotationError`. `line` and `column` count
from 1. The line is `nil` for a FEN or a move, which have only one.

```smalltalk
[ ChGame fromPgn: '1. e4 e5
2. Nf3 Ke4 *' ]
	on: ChNotationError
	do: [ :error | error messageText ] "'line 2, column 8: ''Ke4'' is not a legal move here'"
```

One wrong game does not end the reading of a file. With `do:onError:`, the
reader gives the error and goes on with the next game:

```smalltalk
| games errors |
games := OrderedCollection new.
errors := OrderedCollection new.
(ChPgnReader on: '1. e5 *

[White "Anna"]

1. e4 *' readStream)
	do: [ :game | games add: game ]
	onError: [ :error | errors add: error line ].
games size. "1"
errors asArray. "#(1)"
```

After an error, the next game starts in one of these places:

- after the result of the wrong game;
- at a line that starts with a tag;
- at `1.` after a blank line.

When the wrong game has tags and its moves have not started, the first `1.` belongs
to it. So the moves of a refused game are not read as a game without tags.

A comment without its closing brace ends at a tag or at `1.`, but not at a result.
There is one exception: when a closing brace comes later in the file, the comment
goes on to it, as PGN says. It stops before that only when another comment opens
after the tags of another game. Here a tag is a name and a quoted value between
brackets, so a comment can hold a text such as `[see the diagram]`.
