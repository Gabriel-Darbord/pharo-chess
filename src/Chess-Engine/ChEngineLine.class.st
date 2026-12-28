"
I am one of the lines of play that an engine found in a position, with what it thinks of it.

	| line |
	line := search lines first.
	line rank. ""1 for the best line""
	line depth. ""how many moves of one side the engine looked ahead""
	line score. ""a ChEngineScore, seen from the side to move""
	line scoreForWhite.
	line moves. ""an Array of ChMove""
	line sanText. ""'1. e4 e5 2. Nf3'""

`bound` is #lower or #upper when the engine only knows that the real score is higher or lower, and nil otherwise.

Internal representation: `words` are the moves in UCI, which I read only when somebody asks for them.
"
Class {
	#name : 'ChEngineLine',
	#superclass : 'Object',
	#instVars : [
		'position',
		'rank',
		'depth',
		'score',
		'bound',
		'nodes',
		'time',
		'words'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChEngineLine class >> fromInfo: aCollection in: aPosition [
	"The words are those that follow `info` in a line of the engine. Answer nil when they are no line of play."

	| line |
	line := self new setPosition: aPosition words: aCollection.
	line isComplete ifFalse: [ ^ nil ].
	^ line
]

{ #category : 'accessing' }
ChEngineLine >> bound [

	^ bound
]

{ #category : 'accessing' }
ChEngineLine >> depth [

	^ depth
]

{ #category : 'testing' }
ChEngineLine >> isComplete [

	^ score isNotNil and: [ words isNotEmpty ]
]

{ #category : 'accessing' }
ChEngineLine >> moves [

	^ self positions collect: [ :each | each lastMove ]
]

{ #category : 'accessing' }
ChEngineLine >> nodes [
	"Answer how many positions the engine looked at, or nil."

	^ nodes
]

{ #category : 'accessing' }
ChEngineLine >> position [
	"Answer the position from which my moves start."

	^ position
]

{ #category : 'accessing' }
ChEngineLine >> positions [
	"Answer the position after each of my moves. Stop at a move that is not legal: an engine can write one at the end of a long line."

	| last |
	last := position.
	^ Array streamContents: [ :stream |
		  [ words do: [ :word | stream nextPut: (last := last playUci: word) ] ]
			  on: ChNotationError
			  do: [ :error | error return ] ]
]

{ #category : 'printing' }
ChEngineLine >> printOn: aStream [

	aStream << 'a ChEngineLine ('.
	aStream
		print: self scoreForWhite;
		space.
	aStream << self sanText << ')'
]

{ #category : 'accessing' }
ChEngineLine >> rank [

	^ rank
]

{ #category : 'private' }
ChEngineLine >> readField: word from: stream [
	"Pass over the words that I do not know. The free text of `string` ends the line."

	word = 'string' ifTrue: [ ^ stream upToEnd ].
	word = 'pv' ifTrue: [ ^ words := stream upToEnd ].
	word = 'score' ifTrue: [ ^ self readScoreFrom: stream ].
	word = 'lowerbound' ifTrue: [ ^ bound := #lower ].
	word = 'upperbound' ifTrue: [ ^ bound := #upper ].
	word = 'multipv' ifTrue: [ ^ rank := self readIntegerFrom: stream ].
	word = 'depth' ifTrue: [ ^ depth := self readIntegerFrom: stream ].
	word = 'nodes' ifTrue: [ ^ nodes := self readIntegerFrom: stream ].
	word = 'time' ifTrue: [ ^ time := (self readIntegerFrom: stream) milliSeconds ]
]

{ #category : 'private' }
ChEngineLine >> readIntegerFrom: stream [

	^ (stream next ifNil: [ '' ]) asInteger ifNil: [ 0 ]
]

{ #category : 'private' }
ChEngineLine >> readScoreFrom: stream [

	| unit number |
	unit := stream next.
	number := self readIntegerFrom: stream.
	score := unit = 'mate'
		         ifTrue: [ ChEngineScore mateIn: number ]
		         ifFalse: [ ChEngineScore centipawns: number ]
]

{ #category : 'converting' }
ChEngineLine >> sanText [
	"Answer my moves with their numbers, as in PGN."

	^ String streamContents: [ :stream |
		  self positions
			  do: [ :each | self writeMoveTo: each on: stream ]
			  separatedBy: [ stream space ] ]
]

{ #category : 'accessing' }
ChEngineLine >> score [

	^ score
]

{ #category : 'accessing' }
ChEngineLine >> scoreForWhite [

	^ position isWhiteToMove
		  ifTrue: [ score ]
		  ifFalse: [ score negated ]
]

{ #category : 'initialization' }
ChEngineLine >> setPosition: aPosition words: aCollection [

	| stream |
	position := aPosition.
	rank := 1.
	words := #(  ).
	stream := aCollection readStream.
	[ stream atEnd ] whileFalse: [ self readField: stream next from: stream ]
]

{ #category : 'accessing' }
ChEngineLine >> time [
	"Answer how long the engine had searched, or nil."

	^ time
]

{ #category : 'private' }
ChEngineLine >> writeMoveTo: aPosition on: stream [

	| before |
	before := aPosition previous.
	before isWhiteToMove ifTrue: [ stream << before fullmoveNumber asString << '. ' ].
	(before isWhiteToMove not and: [ before == position ]) ifTrue: [ stream << before fullmoveNumber asString << '... ' ].
	stream << (before sanOf: aPosition lastMove)
]
