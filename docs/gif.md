# An animated picture of a game

`ChGifWriter` makes a GIF of the main line of a game. Load the group `Board` for it.
It opens no window.

```smalltalk
| writer |
writer := ChGifWriter on: (ChGame fromPgn: '1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0').
writer
	size: 360;
	delay: 800 milliSeconds;
	saveAs: 'game.gif' asFileReference
```

![A game of 1858 between Paul Morphy and two amateurs](images/game.gif)

- `size:` is the length of a side in pixels.
- `delay:` is how long each position stays. The last one stays three times as long.
- `isWhiteBelow: false` shows the board from the side of Black.
- `showsCoordinates: false` hides the letters and the numbers.
- `gif` answers the bytes instead of writing a file.

## From a position in FEN

A PGN text can name its first position with a tag:

```smalltalk
ChGame fromPgn: '[SetUp "1"]
[FEN "4k3/P7/8/8/8/8/8/4K3 w - - 0 1"]

1. a8=Q+ Ke7 *'
```

You can also build the game move by move. A game without moves gives a picture of one
position:

```smalltalk
| game |
game := ChGame from: (ChPosition fromFen: '4k3/P7/8/8/8/8/8/4K3 w - - 0 1').
game playSan: 'a8=Q+'.
(ChGifWriter on: game) saveAs: 'promotion.gif' asFileReference
```

## From the window

`Save GIF` in [the window](window.md) does the same for the game that it shows, from
the side that is below. It works in the background, and stops when you close the
window.
