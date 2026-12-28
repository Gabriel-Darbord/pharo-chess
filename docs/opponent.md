# The opponent in Pharo

`ChOpponent` plays chess in Pharo alone. There is no program to install. Load the
group `Opponent` for it, or play against it in [the window](window.md).

```smalltalk
(ChOpponent level: ChLevel club) bestMoveFor: ChPosition initial
```

`bestMoveFor:` makes your process wait. `search:` answers at once, and the opponent
thinks in the background, below the priority of your code:

```smalltalk
| search |
search := (ChOpponent level: ChLevel expert) search: ChPosition initial.
search whenOver: [ :each | each bestMove traceCr ]
```

`stop` ends a search early. It then answers the best move found so far.

## The levels

| Level | How it plays |
| --- | --- |
| Beginner | It looks at its own move only, and misses many moves. It does not see that a piece is protected. |
| Casual | It follows captures to their end, but not the answer to a quiet move. |
| Club | It sees the answer to each move. |
| Strong | It looks as far as a small number of positions allows. |
| Expert | It does the same with many more positions, and thinks for a few seconds at most. |

Every level judges a position with a small error, larger at the low levels, so two
games are not the same. The two highest levels count positions and not time, so they
play as well on a slow computer, only later. No level thinks longer than
`ChLevel>>time`. The class comment of `ChLevel` explains the rest, and you can make
your own:

```smalltalk
ChOpponent level: (ChLevel strong nodes: 50000)
```

## How strong it is

`ChMatch`, of the group `Conformance`, plays games between two players that change
sides after each game:

```smalltalk
| expert match |
expert := ChOpponent level: ChLevel expert.
match := ChMatch
	of: [ :position | expert bestMoveFor: position ]
	against: [ :position | position legalMoves atRandom ].
match play: 100.
match summary
```

A move that is not legal ends a match with an error. These matches had none:

| Player | Against | Won | Drawn | Lost |
| --- | --- | --- | --- | --- |
| Beginner | random moves | 39 | 1 | 0 |
| Casual | Beginner | 58 | 2 | 0 |
| Club | Casual | 56 | 0 | 4 |
| Strong | Club | 94 | 4 | 2 |
| Expert | Strong | 97 | 2 | 1 |
| Expert | random moves | 100 | 0 | 0 |
| Expert | Stockfish 19, limited to Elo 1700 | 16 | 2 | 2 |
| Expert | Stockfish 19, limited to Elo 2000 | 17 | 0 | 3 |
| Expert | Stockfish 19, limited to Elo 2300 | 8 | 6 | 6 |

Stockfish was limited with its options `UCI_LimitStrength` and `UCI_Elo`, and had 100
milliseconds for each move. Expert had its usual time, which is longer. In these
conditions, Expert is about as strong as Stockfish limited to 2300.

This is a rough measure. Twenty games are few, and Stockfish sets its Elo for games
with more time. Do not read it as a rating against people. [Engines](engines.md) tells
how to play against Stockfish yourself.

## How it thinks

`ChThinker` looks ahead with the usual means of chess programs: alpha-beta, a table
of the positions it has seen, and captures followed to their end. Its class comment
lists them. `ChEvaluator` judges a position by its pieces, their squares, the pawns
and the safety of the king. The opponent has no opening book and no endgame tables.
