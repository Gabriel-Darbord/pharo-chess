# The board

`ChBoardElement` is a chess board to play on, made with
[Bloc](https://github.com/pharo-graphics/Bloc). Load the group `Board` for it:

```smalltalk
| board |
board := ChBoardElement new.
board chessPosition: (ChPosition fromFen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1').
board openInSpace
```

It works on Pharo 13, 14 and 15. The release of Bloc that it loads is tested by its
authors on Pharo 14 and 15.

## Move a piece

- Drag a piece, or click it and then click its new square. The board shows where the
  piece can go, and only legal moves happen.
- To castle, move the king to its new square or on its own rook. In Chess960 the new
  square can also be the one of another move of the king. Then only the rook means
  castling.
- When a pawn reaches the last rank, choose the new piece on the board. A click
  beside the choices cancels the move.

The board marks the last move, and the king in check.

## Use it in your window

The board plays the moves by itself, unless you give it a block. Then the block
decides, and sends `chessPosition:` to show the result:

```smalltalk
| board game |
game := ChGame new.
board := ChBoardElement new.
board whenMoved: [ :move |
	game play: move.
	board chessPosition: game position ].
board openInSpace
```

- `movableColors:` says whose pieces the person can move: `#( #white )`, or `#(  )` to
  only look at the board.
- `turnAround` shows the board from the other side.
- The board fills the place that its parent gives it, and stays square.

In a window made with Spec, put the board in a `SpBlocPresenter`, as `ChGameWindow`
does:

```smalltalk
| presenter |
presenter := SpBlocPresenter new.
presenter blocElement: ChBoardElement new.
presenter open
```

Send messages to the board from the process of its space. From another process, use
`board space defer: [ ... ]`.

## A picture without a window

`ChBoardDrawing` draws a position into a form:

```smalltalk
| drawing |
drawing := ChBoardDrawing on: ChPosition initial.
drawing size: 480.
PNGReadWriter putForm: drawing asForm onFileNamed: 'board.png'
```

`isWhiteBelow:` turns the board, and `showsCoordinates:` hides the letters and the
numbers.

The drawings of the pieces have their own licence: see [NOTICE](../NOTICE.md).
