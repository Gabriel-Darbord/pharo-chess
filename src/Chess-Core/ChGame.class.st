"
I am a game as PGN describes it: tags such as the names of the players, a tree of moves with comments and variations, and a result.

	| game |
	game := ChGame fromPgn: '[White ""Anna""]

	1. e4 e5 (1... c5 { sharp }) 2. Nf3 *'.
	game tagAt: 'White'. ""'Anna'""
	game last position fen. ""the position after 2. Nf3""
	(game root mainLine collect: [ :node | node san ]) asArray. ""#('e4' 'e5' 'Nf3')""
	game pgn. ""the text again""

To make a game, play moves from the last node:

	| game |
	game := ChGame new.
	game tagAt: 'White' put: 'Anna'.
	game playSan: 'e4'.
	game playSan: 'e5'.
	game result: '1/2-1/2'.
	game pgn

`ChGame from:` starts from another position. `ChPgnReader` reads a file with many games.
"
Class {
	#name : 'ChGame',
	#superclass : 'Object',
	#instVars : [
		'tags',
		'root',
		'result'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChGame class >> from: aPosition [
	"Answer a game without moves that starts from the position, with the seven tags that every PGN has."

	| game |
	game := self from: aPosition tags: self roster.
	aPosition isChess960 ifTrue: [ game tagAt: 'Variant' put: 'Chess960' ].
	(aPosition = ChPosition initial and: [ aPosition isChess960 not ]) ifFalse: [
		game
			tagAt: 'SetUp' put: '1';
			tagAt: 'FEN' put: aPosition fen ].
	^ game
]

{ #category : 'instance creation' }
ChGame class >> from: aPosition tags: aDictionary [
	"Answer a game that has these tags only."

	^ self basicNew setPosition: aPosition tags: aDictionary
]

{ #category : 'instance creation' }
ChGame class >> fromPgn: aString [
	"Answer the first game of the text. Signal ChNotationError when the text is wrong or has no game."

	^ (ChPgnReader on: aString readStream) next ifNil: [ ChNotationError new signal: 'there is no game in the text' line: 1 column: 1 ]
]

{ #category : 'instance creation' }
ChGame class >> new [
	"Answer a game of standard chess without moves, with the seven tags that every PGN has."

	^ self from: ChPosition initial
]

{ #category : 'accessing' }
ChGame class >> results [

	^ #( '1-0' '0-1' '1/2-1/2' '*' )
]

{ #category : 'accessing' }
ChGame class >> roster [
	"Answer the tags that the PGN standard asks for, with the values it gives to what is not known."

	^ OrderedDictionary newFrom: {
			  ('Event' -> '?').
			  ('Site' -> '?').
			  ('Date' -> '????.??.??').
			  ('Round' -> '?').
			  ('White' -> '?').
			  ('Black' -> '?').
			  ('Result' -> '*') }
]

{ #category : 'comparing' }
ChGame >> hasSameContentAs: aGame [
	"Answer whether both games have the same tags, moves, comments, marks and result."

	^ result = aGame result and: [
		  tags associations = aGame tags associations and: [ root hasSameTreeAs: aGame root ] ]
]

{ #category : 'accessing' }
ChGame >> last [
	"Answer the last node of the main line."

	| node |
	node := root.
	[ node next isNil ] whileFalse: [ node := node next ].
	^ node
]

{ #category : 'converting' }
ChGame >> pgn [

	^ String streamContents: [ :stream | self writePgnOn: stream ]
]

{ #category : 'playing' }
ChGame >> play: aMove [
	"Add the move at the end of the main line and answer its node."

	^ self last play: aMove
]

{ #category : 'playing' }
ChGame >> playSan: aString [

	^ self last playSan: aString
]

{ #category : 'playing' }
ChGame >> playUci: aString [

	^ self last playUci: aString
]

{ #category : 'accessing' }
ChGame >> position [
	"Answer the position at the end of the main line."

	^ self last position
]

{ #category : 'printing' }
ChGame >> printOn: aStream [

	aStream << 'a ChGame (' << (self tagAt: 'White') << ' - ' << (self tagAt: 'Black') << ' ' << result << ')'
]

{ #category : 'accessing' }
ChGame >> result [
	"Answer '1-0', '0-1', '1/2-1/2', or '*' for a game that is not over or whose result is not known."

	^ result
]

{ #category : 'accessing' }
ChGame >> result: aString [
	"Set the result after the moves and in the tag."

	self setResult: aString.
	self tagAt: 'Result' put: aString
]

{ #category : 'accessing' }
ChGame >> root [
	"Answer the node before the first move."

	^ root
]

{ #category : 'initialization' }
ChGame >> setPosition: aPosition tags: aDictionary [

	tags := aDictionary.
	result := '*'.
	root := ChGameNode parent: nil position: aPosition
]

{ #category : 'accessing' }
ChGame >> setResult: aString [
	"Set the result after the moves only. A file can have another one in its tag."

	(self class results includes: aString) ifFalse: [ NotFound signalFor: aString ].
	result := aString
]

{ #category : 'accessing - tags' }
ChGame >> tagAt: aString [
	"Answer the value of the tag, or an empty string."

	^ tags at: aString ifAbsent: [ '' ]
]

{ #category : 'accessing - tags' }
ChGame >> tagAt: aString put: aValue [
	"The name has letters, digits and underscores only. PGN has no line ends in a value, so they become spaces."

	(aString isNotEmpty and: [ aString allSatisfy: [ :character | character isAlphaNumeric or: [ character = $_ ] ] ]) ifFalse: [
		ChError signal: aString printString , ' cannot be the name of a tag' ].
	tags at: aString put: (aValue withUnixLineEndings copyReplaceAll: String lf with: ' ')
]

{ #category : 'accessing - tags' }
ChGame >> tags [
	"Answer the values of the tags by name, in the order in which they are written."

	^ tags
]

{ #category : 'converting' }
ChGame >> writePgnOn: aStream [

	(ChPgnWriter on: aStream) write: self
]
