# Engines

`ChUciEngine` talks to a chess engine that knows
[UCI](https://en.wikipedia.org/wiki/Universal_Chess_Interface), such as
[Stockfish](https://stockfishchess.org). Load the group `Engine` for it. The
engine is a program that you install yourself, for example with
`brew install stockfish` or `apt install stockfish`.

Engines run on macOS and Linux.

To play against an engine with a board, see [the window](window.md).

## Play a move

```smalltalk
ChUciEngine start: 'stockfish' during: [ :engine |
	| game limit |
	game := ChGame new.
	limit := ChSearchLimit time: 50 milliSeconds.
	[ game position outcomeIfClaimed isOver ] whileFalse: [
		game play: (engine bestMoveFor: game position limit: limit) ].
	game result: game position outcomeIfClaimed result.
	game pgn ]
```

`start:` takes the name of a program or its whole path. An image that was started
from a desktop often does not know the folders of your shell, so the whole path is
safer.

`start:during:` ends the program after the block, also after an error. When you
use `start:` alone, send `quit` at the end.

`ChSearchLimit` tells when a search ends by itself: after a time, at a depth, or
after a number of nodes. It can also give the time that is left on both clocks,
and then the engine decides.

## Analyse a position

`analyse:limit:lines:` answers a `ChSearch` at once, while the engine thinks:

```smalltalk
| engine search |
engine := ChUciEngine start: 'stockfish'.
search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 3.
1 second wait.
search stop.
search wait.
search lines do: [ :line |
	Transcript show: line scoreForWhite; show: ' '; show: line sanText; cr ].
engine quit
```

`lines` answers what the engine has found up to now, the best line first. With
`ChSearchLimit none`, the search goes on until you stop it.

## What waits, and what does not

| Message | It waits for |
| --- | --- |
| `start:`, `analyse:limit:lines:`, `stop`, `lines` | nothing |
| `bestMoveFor:limit:`, `bestMove`, `wait` | the end of the search |
| `name`, `options`, `optionAt:put:`, `waitUntilReady` | the start of the engine |
| `quit` | the end of the program |

Only the process that sends the message waits. The rest of the image goes on. But
when the process of the user interface waits, the windows do not answer. So a
window must not wait. It gives blocks to the search instead:

```smalltalk
search whenChanged: [ :each | self currentWorld defer: [ self showLines: each lines ] ].
search whenOver: [ :each | self currentWorld defer: [ self showMove: each bestMove ] ]
```

These blocks run in a process of their own. `defer:` brings the work back to the
process of the user interface.

## One search at a time

An engine does one search at a time. A new search stops the one before it, and
starts when the engine has answered. For two searches at the same time, start two
engines.

The engine receives all the moves that led to the position, so it knows about
repetitions. Send `newGame` before the first search of another game.

## Options

```smalltalk
engine optionAt: 'Threads' put: 2.
engine optionAt: 'Hash' put: 256.
engine options keys
```

An option is sent before the next search. A name or a value that the engine does
not have signals `ChEngineError`. Do not set `MultiPV` or `UCI_Chess960`: the
library sets them for each search.

## When something fails

`ChEngineError` says that the program does not start, that it ended, or that it
did not answer in time. A program that does not answer is killed, and the searches
that were not over end with the same error. `timeout:` changes how long an engine
may take to start and to stop a search.

No program is left behind. It ends with `quit`, when the image quits, and when the
image crashes, because its input is then closed.

An engine that ends by itself is noticed after one second at most. The reason is a
fault of the Pharo VM: on Linux, the signal that a program has ended (`SIGCHLD`)
can block the whole image. So the library turns this signal off when it starts an
engine, and OSSubprocess looks for ended programs once each second. This is also
true for the other programs that your image runs with OSSubprocess.

## With another project that loads OSSubprocess

The baseline loads OSSubprocess at a commit, because its last release does not run
a program on Pharo 14. When another project in the same image, such as
[chess-coach](https://github.com/guillep/chess-coach), asks for another version,
Metacello signals a conflict. Keep the version that is there:

```smalltalk
Metacello new
	baseline: 'Chess';
	repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
	onConflictUseLoaded;
	load: #( 'Engine' )
```

No class of this library has the name of a class of chess-coach.
