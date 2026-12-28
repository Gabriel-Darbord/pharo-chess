"
I write all that I know of the games of a PGN file, one line for each position, so that another library can write the same lines and `diff` compares them:

	(ChGameReport new
		read: 'games.pgn' asFileReference
		report: 'pharo.txt' asFileReference
		written: 'written.pgn' asFileReference) summary

I write a line for each game, with its number and its result, then a line for each node of its tree, with these fields between bars:

- how deep the node is, 0 for the position before the first move
- the move in UCI and in SAN, and its marks
- the position in FEN, and how many legal moves it has
- how the game ended there, without and with the claim of a player
- the comment before the move and the one after it, with single spaces

A game that cannot be read, because a move is not legal or the first position is not known, is the line `unreadable game`. `errors` tells what is wrong in it.

I also write each game again in PGN, on `written`, and count those that I do not read back the same. The script `conformance/report.py` makes the same report with python-chess.
"
Class {
	#name : 'ChGameReport',
	#superclass : 'Object',
	#instVars : [
		'report',
		'written',
		'games',
		'positions',
		'differences',
		'errors'
	],
	#category : 'Chess-Conformance',
	#package : 'Chess-Conformance'
}

{ #category : 'private' }
ChGameReport >> addError: anError [

	errors add: anError messageText.
	report << 'unreadable game'.
	report lf
]

{ #category : 'private' }
ChGameReport >> addFields: aCollection [

	positions := positions + 1.
	aCollection do: [ :field | report << field ] separatedBy: [ report nextPut: $| ].
	report lf
]

{ #category : 'private' }
ChGameReport >> addGame: aGame [

	| pgn |
	games := games + 1.
	report << 'game ' << games asString << ' ' << aGame result.
	report lf.
	self addNode: aGame root depth: 0.
	pgn := aGame pgn.
	written << pgn.
	((ChGame fromPgn: pgn) hasSameContentAs: aGame) ifFalse: [ differences := differences + 1 ]
]

{ #category : 'private' }
ChGameReport >> addNode: aNode depth: anInteger [

	self
		addFields: { anInteger asString } , (self moveFieldsOf: aNode) , (self positionFieldsOf: aNode position)
			, { (self textOf: aNode commentBefore). (self textOf: aNode comment) }.
	aNode children do: [ :child | self addNode: child depth: anInteger + 1 ]
]

{ #category : 'accessing' }
ChGameReport >> differences [
	"Answer how many games were not read back the same."

	^ differences
]

{ #category : 'accessing' }
ChGameReport >> errors [
	"Answer what is wrong in each game that cannot be read."

	^ errors
]

{ #category : 'initialization' }
ChGameReport >> initialize [

	super initialize.
	games := 0.
	positions := 0.
	differences := 0.
	errors := OrderedCollection new
]

{ #category : 'private' }
ChGameReport >> moveFieldsOf: aNode [

	aNode isRoot ifTrue: [ ^ #( '' '' '' ) ].
	^ {
		  (aNode parent position uciOf: aNode move).
		  aNode san.
		  (',' join: (aNode marks sorted collect: [ :mark | mark asString ])) }
]

{ #category : 'private' }
ChGameReport >> positionFieldsOf: aPosition [

	^ {
		  aPosition fen.
		  aPosition legalMoves size asString.
		  aPosition outcome reason.
		  aPosition outcomeIfClaimed reason }
]

{ #category : 'running' }
ChGameReport >> read: aFile report: aReportFile written: aPgnFile [
	"Replace both files."

	aReportFile ensureDelete.
	aPgnFile ensureDelete.
	aFile readStreamDo: [ :input |
			aReportFile writeStreamDo: [ :reportStream |
					aPgnFile writeStreamDo: [ :pgnStream |
							report := reportStream.
							written := pgnStream.
							(ChPgnReader on: input) do: [ :game | self addGame: game ] onError: [ :error | self addError: error ] ] ] ]
]

{ #category : 'accessing' }
ChGameReport >> summary [

	^ '{1} games, {2} positions, {3} games not read back the same, {4} unreadable games' format: {
			  games.
			  positions.
			  differences.
			  errors size }
]

{ #category : 'private' }
ChGameReport >> textOf: aString [
	"Leave out what differs only by the length of the lines."

	^ ' ' join: aString substrings
]
