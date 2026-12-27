"
I read games in PGN from a stream of characters, one after the other, so a file of any size can be read:

	'games.pgn' asFileReference readStreamDo: [ :stream |
		(ChPgnReader on: stream) do: [ :game | Transcript show: game; cr ] ]

I keep all that PGN says of a game: tags, comments, variations, marks and the result. I play every move, so a game that I answer has legal moves only.

What is wrong is a `ChNotationError`, with its line and column. After an error, `next` goes on with the next game. So this reads all the good games of a file:

	(ChPgnReader on: stream)
		do: [ :game | games add: game ]
		onError: [ :error | Transcript show: error messageText; cr ]

Internal representation: `node` is the last node I made. `variations` holds, for each variation that is open, its place and the node to go back to at its end. A place is a point: the column @ the line. `places` holds the place of the value of each tag.
"
Class {
	#name : 'ChPgnReader',
	#superclass : 'Object',
	#instVars : [
		'scanner',
		'tags',
		'places',
		'game',
		'node',
		'variations',
		'isVariationStart',
		'commentBefore',
		'isBroken'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChPgnReader class >> on: aStream [
	"The stream answers characters. A stream on a file decodes UTF-8 by itself, see `FileReference>>readStream`."

	^ self new setStream: aStream
]

{ #category : 'private - annotations' }
ChPgnReader >> addComment: aString [

	isVariationStart ifFalse: [ ^ node addComment: aString ].
	commentBefore := commentBefore
		                 ifEmpty: [ aString ]
		                 ifNotEmpty: [ commentBefore , String lf , aString ]
]

{ #category : 'private - annotations' }
ChPgnReader >> addMark: anInteger at: place [

	(node isRoot or: [ isVariationStart ]) ifTrue: [ self fail: 'a mark needs a move before it' at: place ].
	node addMark: anInteger
]

{ #category : 'reading' }
ChPgnReader >> atEnd [

	self recover.
	^ scanner peek isNil
]

{ #category : 'reading' }
ChPgnReader >> do: aBlock [
	"Evaluate the block with each game."

	[ self atEnd ] whileFalse: [ aBlock value: self next ]
]

{ #category : 'reading' }
ChPgnReader >> do: aBlock onError: anErrorBlock [
	"Evaluate the first block with each game that is right, and the second with the error of each other one."

	[ self atEnd ] whileFalse: [
		| next |
		next := [ self next ]
			        on: ChNotationError
			        do: [ :error |
				        anErrorBlock value: error.
				        nil ].
		next ifNotNil: [ aBlock value: next ] ]
]

{ #category : 'private - moves' }
ChPgnReader >> endGameWith: aString [

	(ChGame results includes: aString) ifTrue: [ game setResult: aString ]
]

{ #category : 'private - variations' }
ChPgnReader >> endVariation [

	variations ifEmpty: [ self fail: 'this parenthesis closes no variation' ].
	isVariationStart ifTrue: [ self fail: 'the variation has no move' ].
	scanner skip.
	node := variations removeLast value
]

{ #category : 'private - errors' }
ChPgnReader >> fail: aString [

	^ self fail: aString at: self place
]

{ #category : 'private - errors' }
ChPgnReader >> fail: aString at: place [

	^ ChNotationError new signal: aString line: place y column: place x
]

{ #category : 'private - tags' }
ChPgnReader >> isChess960 [
	"Sites write the same variant in several ways, such as Chess960, Chess 960 and Fischerandom."

	| variant |
	variant := ((tags at: 'Variant' ifAbsent: [ ^ false ]) select: [ :character | character isAlphaNumeric ]) asLowercase.
	(#( 'chess960' 'fischerandom' 'fischerrandom' ) includes: variant) ifTrue: [ ^ true ].
	(#( '' 'chess' 'standard' 'normal' 'fromposition' ) includes: variant) ifTrue: [ ^ false ].
	^ self fail: 'the rules of this variant are not known' at: (places at: 'Variant')
]

{ #category : 'private - tags' }
ChPgnReader >> isTagOfNextGame [
	"Two games without moves are apart only by a blank line. The first tag after it is one that the game has already."

	^ scanner isAfterBlankLine and: [ tags includesKey: scanner peekTagName ]
]

{ #category : 'reading' }
ChPgnReader >> next [
	"Answer the next game, or nil at the end."

	self atEnd ifTrue: [ ^ nil ].
	isBroken := true.
	self
		readTags;
		startGame;
		readMoves.
	isBroken := false.
	^ game
]

{ #category : 'private - errors' }
ChPgnReader >> place [

	^ scanner column @ scanner lineNumber
]

{ #category : 'private - annotations' }
ChPgnReader >> readComment [

	| place |
	place := self place.
	scanner skip.
	self addComment: (scanner nextComment ifNil: [ self fail: 'the comment has no closing brace' at: place ])
]

{ #category : 'private - moves' }
ChPgnReader >> readElement: character [
	"Answer whether the game ends here."

	character
		caseOf: {
				([ $( ] -> [ self startVariation ]).
				([ $) ] -> [ self endVariation ]).
				([ ${ ] -> [ self readComment ]).
				([ $; ] -> [ self readLineComment ]).
				([ $$ ] -> [ self readNumberedMark ]).
				([ $! ] -> [ self readMark ]).
				([ $? ] -> [ self readMark ]).
				([ $. ] -> [ scanner skip ]) }
		otherwise: [ ^ self readWord ].
	^ false
]

{ #category : 'private - annotations' }
ChPgnReader >> readLineComment [
	"Lines that follow each other are one comment. The space after the semicolon is not part of it."

	| lines |
	lines := OrderedCollection new.
	[ scanner peek = $; ] whileTrue: [
		scanner skip.
		lines add: (scanner restOfLine withoutPrefix: ' ') ].
	self addComment: (String lf join: lines)
]

{ #category : 'private - annotations' }
ChPgnReader >> readMark [

	| place mark |
	place := self place.
	mark := #( '!' '?' '!!' '??' '!?' '?!' ) indexOf: scanner nextMark.
	mark = 0 ifTrue: [ self fail: 'this mark is not known' at: place ].
	self addMark: mark at: place
]

{ #category : 'private - moves' }
ChPgnReader >> readMove: aString at: place [

	| move |
	move := [ node position moveFromSan: aString ]
		        on: ChNotationError
		        do: [ :error | self fail: error problem at: place + (error column - 1 @ 0) ].
	node := node addChildAfter: move.
	node commentBefore: commentBefore.
	commentBefore := ''.
	isVariationStart := false
]

{ #category : 'private - moves' }
ChPgnReader >> readMoves [
	"Stop after the result. A game without one ends where the next game starts."

	| character |
	[ (character := scanner peek) isNil or: [ character = $[ ] ] whileFalse: [ (self readElement: character) ifTrue: [ ^ self ] ].
	variations ifNotEmpty: [ self fail: 'the variation has no closing parenthesis' at: variations last key ].
	self endGameWith: (game tagAt: 'Result')
]

{ #category : 'private - annotations' }
ChPgnReader >> readNumberedMark [

	| place digits |
	place := self place.
	scanner skip.
	digits := scanner nextDigits.
	digits ifEmpty: [ self fail: 'a mark needs a number after $' at: place ].
	self addMark: digits asInteger at: place
]

{ #category : 'private - tags' }
ChPgnReader >> readTag [

	| name value place |
	scanner
		skip;
		peek.
	name := scanner nextTagName.
	name ifEmpty: [ self fail: 'the name of the tag is missing' ].
	scanner peek = $" ifFalse: [ self fail: 'the value of the tag must start with a double quote' ].
	scanner skip.
	place := scanner column @ scanner lineNumber.
	value := scanner nextString ifNil: [ self fail: 'the value of the tag has no closing double quote' at: place ].
	scanner peek = $] ifFalse: [ self fail: 'the tag must end with ]' ].
	scanner skip.
	tags at: name put: value.
	places at: name put: place
]

{ #category : 'private - tags' }
ChPgnReader >> readTags [

	tags := OrderedDictionary new.
	places := Dictionary new.
	[ scanner peek = $[ and: [ self isTagOfNextGame not ] ] whileTrue: [ self readTag ]
]

{ #category : 'private - moves' }
ChPgnReader >> readWord [
	"Read a move, the number of a move or the result. Answer whether the game ends here."

	| place word |
	place := self place.
	word := scanner nextWord.
	word ifEmpty: [ self fail: 'this character has no meaning here' ].
	(word allSatisfy: [ :character | character between: $0 and: $9 ]) ifTrue: [ ^ false ].
	(ChGame results includes: word) ifTrue: [
		variations ifEmpty: [ self endGameWith: word ].
		^ variations isEmpty ].
	self readMove: word at: place.
	^ false
]

{ #category : 'private' }
ChPgnReader >> recover [

	isBroken ifFalse: [ ^ self ].
	isBroken := false.
	scanner skipToNextGame
]

{ #category : 'initialization' }
ChPgnReader >> setStream: aStream [

	scanner := ChPgnScanner on: aStream.
	isBroken := false
]

{ #category : 'private - tags' }
ChPgnReader >> startGame [

	game := ChGame from: self startPosition tags: tags.
	node := game root.
	variations := OrderedCollection new.
	isVariationStart := false.
	commentBefore := ''
]

{ #category : 'private - tags' }
ChPgnReader >> startPosition [

	| position |
	position := (tags includesKey: 'FEN')
		            ifTrue: [
			            [ ChPosition fromFen: (tags at: 'FEN') ]
				            on: ChNotationError
				            do: [ :error | self fail: error problem at: (places at: 'FEN') + (error column - 1 @ 0) ] ]
		            ifFalse: [ ChPosition initial ].
	^ self isChess960
		  ifTrue: [ position asChess960 ]
		  ifFalse: [ position ]
]

{ #category : 'private - variations' }
ChPgnReader >> startVariation [

	(node isRoot or: [ isVariationStart ]) ifTrue: [ self fail: 'a variation needs a move before it' ].
	variations addLast: self place -> node.
	scanner skip.
	node := node parent.
	isVariationStart := true
]

{ #category : 'reading' }
ChPgnReader >> upToEnd [
	"Answer all the games that are left."

	^ Array streamContents: [ :stream | self do: [ :each | stream nextPut: each ] ]
]
