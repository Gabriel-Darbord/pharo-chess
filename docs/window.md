# The window to play in

`ChGameWindow` is a window to play a game and to look at games. Load the group
`Window` for it, then choose `Tools > Chess` in the menu of Pharo, or evaluate:

```smalltalk
ChGameWindow open
```

You play White against the easiest opponent. To look at a game instead:

```smalltalk
ChGameWindow openGame: (ChGame fromPgn: '1. e4 e5 2. Nf3 Nc6 *')
```

![The window with a game of 1858](images/window-light.png)

It follows the theme of Pharo:

![The window in a dark theme, with the moves of the queen shown](images/window-dark.png)

## Move

Drag a piece, or click it and then click its new square. [The board](board.md) says
more, also about castling and promotion.

## Start a new game

`New game` asks for the two players and for the first position:

![The questions for a new game](images/new-game.png)

- **A player** is a person, the [opponent in Pharo](opponent.md) at one of its
  levels, or a chess engine such as Stockfish. Two persons can play on one board, and
  two programs can play against each other.
- **The first position** is the usual one, the one on the board, or any position in
  FEN. A text that is not a position is refused, and the window says why.
- **The program** is the path of the engine. It is only asked for when the players
  of an engine are there.

When a person plays Black against a program, Black is at the bottom of the board.

## Play against Stockfish

Load the group `Engine` with the window:

```smalltalk
Metacello new
	baseline: 'Chess';
	repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
	load: #( 'Window' 'Engine' )
```

The dialog then also offers the engine at several strengths. Install the program
yourself, as [Engines](engines.md) says. When it is in one of the usual folders, the
window finds it. To use another one in every new game:

```smalltalk
ChEnginePlayer program: '/path/to/stockfish'
```

The strength is an Elo number that the engine tries to reach. An engine that cannot
limit its strength does not play when you ask for one, and the window says so.

## Look at the moves

- Click a move in the list to see its position. The buttons `<<`, `<`, `>` and `>>`
  do the same, and so do the arrow keys, Home and End.
- The text below the list shows the comment on the move, and the other moves that
  the game has in its place.
- A move that you play from an earlier position starts a new line, and the game goes
  on from there. The old moves stay in the game as a variation, and PGN keeps them.

`Take back` removes the last moves, back to the last position where a person had to
move. `Turn` shows the board from the other side.

## The end of a game

The line in bold says who has to move and, at the end, the result with its reason,
such as `White wins by checkmate (1-0)`.

- `Resign` gives the game to the other side.
- `Claim draw` works when the rules let the player who has to move ask for a draw: the
  same position for the third time, or 50 moves without a capture and without a move
  of a pawn. This is also possible when the next move would bring this about. Between
  two programs, the game then ends by itself.

## Open and save

- `Open` reads a PGN file. When it holds many games, a list lets you choose one. A
  game with an error is left out. The file can be in UTF-8, or in Windows-1252 as many
  old files are.
- `Save` writes the whole game as PGN, with its variations and comments.
- `Save GIF` makes an [animated picture](gif.md) of the game.
- `Copy FEN` puts the shown position in the clipboard.

## When the window closes

The opponent stops thinking, and the engine that the window started ends. The dialogs
of the window close too.

## Without the window

`ChGameSession` holds what the window shows: the game, its players and the moves of
the computer. Its class comment has an example that plays without a window. `ChPlayer`
says how to add another sort of player: the dialog offers it as soon as its class is
loaded.
