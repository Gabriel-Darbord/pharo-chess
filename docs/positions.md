# Positions and rules

`ChPosition` is the centre of the library. A position knows its pieces, its
legal moves, and whether the game is over.

## Play moves

A position never changes. To play a move answers a new position:

```smalltalk
| position move |
position := ChPosition initial.
position := position playSan: 'e4'.
position := position playUci: 'e7e5'.
position := position playAllSan: 'Nf3 Nc6'.

move := position moveFromSan: 'Bb5'.
position isLegal: move. "true"
position isCapture: move. "false"
position := position play: move.

position lastMove = move. "true"
position previous fen. "'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3'"
```

So nothing has to be undone: `previous` answers the position before the last
move. A position keeps all those before it, because the rule of repetition needs
them. A position made from a FEN has no previous one.

`play:` signals `ChIllegalMove` for a move that is not legal.

## Look at the board

A square is an integer: a1 is 1, b1 is 2, and h8 is 64. `ChSquares` changes a
name into an integer and back. `at:` takes a name, and `pieceAt:` an integer.
Both answer `nil` for an empty square.

```smalltalk
| position |
position := ChPosition initial.
(position at: 'g8') name. "'black knight'"
(position at: 'g8') fenLetter. "$n"
(position pieceAt: (ChSquares named: 'e1')) name. "'white king'"
(position at: 'e4') isNil. "true"
ChSquares nameOf: 64. "'h8'"
```

`piecesDo:` goes over all pieces, with their squares.

## Ends of the game

`outcome` answers a `ChOutcome`. It tells whether the game is over, why, and who
won:

```smalltalk
| outcome |
outcome := (ChPosition initial playAllSan: 'f3 e5 g4 Qh4') outcome.
outcome isOver. "true"
outcome reason. "#checkmate"
outcome winner. "#black"
outcome result. "'0-1'"
```

The rules know two kinds of draw:

| The game is over by itself | A player must claim the draw |
| --- | --- |
| `#stalemate` | `#threefoldRepetition` |
| `#insufficientMaterial` | `#fiftyMoves` |
| `#fivefoldRepetition` | |
| `#seventyFiveMoves` | |

`outcome` answers those of the first column only. `outcomeIfClaimed` answers all
of them. `canClaimDraw` tells whether the side to move can claim. As in the laws
of chess, this side can also claim before it plays the move that makes the third
repetition or ends the fifty moves.

Two choices of the library:

- `#insufficientMaterial` means that no sequence of moves can mate, judged by the
  pieces only: a king alone, one knight or one bishop more, or bishops that are
  all on squares of one colour. A position that is blocked by its pawns is not
  recognised.
- Two positions are the same for the rule of repetition when the same moves are
  possible in both. A right to capture en passant counts only when a pawn can
  really do it.

## Chess960

`ChPosition chess960:` answers a starting position by its number, from 0 to 959.
Number 518 is the one of standard chess.

```smalltalk
| position |
position := ChPosition chess960: 0.
position fen. "'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KQkq - 0 1'"
position isChess960. "true"
```

Castling is the king that goes to the square of its own rook, in standard chess
too. This is the only way to write every castling of Chess960. It matters only
when you make a `ChMove` yourself, or read its squares. `kingTargetOf:` answers
the square where the king ends.

```smalltalk
| position move |
position := ChPosition fromFen: '4k3/8/8/8/8/8/8/4K2R w K - 0 1'.
move := position moveFromSan: 'O-O'.
ChSquares nameOf: move to. "'h1'"
ChSquares nameOf: (position kingTargetOf: move). "'g1'"
position uciOf: move. "'e1g1'"
```

## Positions that are refused

A position must have one king of each colour, no pawn on the first or the last
rank, and no king that can be captured. The rights to castle and to capture en
passant must fit the pieces. If not, `ChInvalidPosition` says what is wrong, or
`ChNotationError` when the position comes from a FEN.

The library does not check that a real game can reach the position. Nine queens
are fine.
