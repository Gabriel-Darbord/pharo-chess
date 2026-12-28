"
I know the 64 squares of the board. A square is an integer: a1 is 1, b1 is 2, h1 is 8, a2 is 9 and h8 is 64. The integer 0 means no square.

	ChSquares named: 'e4'. ""29""
	ChSquares nameOf: 29. ""'e4'""
	ChSquares fileOf: 29. ""5""
	ChSquares rankOf: 29. ""4""

I also hold, for each square, where a piece on it can go on an empty board. The move generator reads these tables.

- `raysFrom:` answers eight lists of squares, from the nearest to the farthest. They go up, down, right, left, then up right, down left, up left and down right, as White sees the board. So the rays 1 to 4 are those of a rook and 5 to 8 those of a bishop, and two opposite rays follow each other.
- `knightTargetsFrom:` and `kingTargetsFrom:` answer one list of squares.
- `whitePawnTargetsFrom:` and `blackPawnTargetsFrom:` answer the squares on which a pawn captures.
"
Class {
	#name : 'ChSquares',
	#superclass : 'Object',
	#classVars : [
		'BlackPawnTargets',
		'KingTargets',
		'KnightTargets',
		'Names',
		'Rays',
		'WhitePawnTargets'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'accessing' }
ChSquares class >> atFile: file rank: rank [
	"Answer the square, or 0 when it is outside the board."

	^ ((file between: 1 and: 8) and: [ rank between: 1 and: 8 ])
		  ifTrue: [ rank - 1 * 8 + file ]
		  ifFalse: [ 0 ]
]

{ #category : 'tables' }
ChSquares class >> blackPawnTargetsFrom: square [

	^ BlackPawnTargets at: square
]

{ #category : 'private' }
ChSquares class >> directions [

	^ {
		  (0 @ 1).
		  (0 @ -1).
		  (1 @ 0).
		  (-1 @ 0).
		  (1 @ 1).
		  (-1 @ -1).
		  (-1 @ 1).
		  (1 @ -1) }
]

{ #category : 'accessing' }
ChSquares class >> fileLetterOf: square [

	^ 'abcdefgh' at: (self fileOf: square)
]

{ #category : 'accessing' }
ChSquares class >> fileOf: square [
	"Answer 1 for the a-file, up to 8 for the h-file."

	^ (square - 1 bitAnd: 7) + 1
]

{ #category : 'class initialization' }
ChSquares class >> initialize [

	Names := (1 to: 64) collect: [ :square | String with: (self fileLetterOf: square) with: (self rankDigitOf: square) ].
	Rays := (1 to: 64) collect: [ :square | self directions collect: [ :step | self rayFrom: square step: step ] ].
	KnightTargets := self targetsWithSteps: {
			                 (1 @ 2).
			                 (2 @ 1).
			                 (2 @ -1).
			                 (1 @ -2).
			                 (-1 @ -2).
			                 (-2 @ -1).
			                 (-2 @ 1).
			                 (-1 @ 2) }.
	KingTargets := self targetsWithSteps: self directions.
	WhitePawnTargets := self targetsWithSteps: {
			                    (-1 @ 1).
			                    (1 @ 1) }.
	BlackPawnTargets := self targetsWithSteps: {
			                    (-1 @ -1).
			                    (1 @ -1) }
]

{ #category : 'testing' }
ChSquares class >> isLight: square [
	"The corner a1 is dark."

	^ ((self fileOf: square) + (self rankOf: square)) odd
]

{ #category : 'tables' }
ChSquares class >> kingTargetsFrom: square [

	^ KingTargets at: square
]

{ #category : 'tables' }
ChSquares class >> knightTargetsFrom: square [

	^ KnightTargets at: square
]

{ #category : 'accessing' }
ChSquares class >> nameOf: square [

	^ Names at: square
]

{ #category : 'accessing' }
ChSquares class >> named: aString [
	"Answer the square with this name, such as 'e4'."

	^ self named: aString ifNone: [ NotFound signalFor: aString ]
]

{ #category : 'accessing' }
ChSquares class >> named: aString ifNone: aBlock [

	aString size = 2 ifTrue: [
			| square |
			square := self atFile: ('abcdefgh' indexOf: aString first) rank: ('12345678' indexOf: aString second).
			square = 0 ifFalse: [ ^ square ] ].
	^ aBlock value
]

{ #category : 'accessing' }
ChSquares class >> rankDigitOf: square [

	^ '12345678' at: (self rankOf: square)
]

{ #category : 'accessing' }
ChSquares class >> rankOf: square [

	^ (square - 1 bitShift: -3) + 1
]

{ #category : 'private' }
ChSquares class >> rayFrom: square step: step [

	| target |
	target := square.
	^ Array streamContents: [ :ray | [ (target := self squareFrom: target step: step) = 0 ] whileFalse: [ ray nextPut: target ] ]
]

{ #category : 'tables' }
ChSquares class >> raysFrom: square [

	^ Rays at: square
]

{ #category : 'private' }
ChSquares class >> squareFrom: square step: step [

	^ self atFile: (self fileOf: square) + step x rank: (self rankOf: square) + step y
]

{ #category : 'private' }
ChSquares class >> targetsWithSteps: steps [

	^ (1 to: 64) collect: [ :square |
		  steps collect: [ :step | self squareFrom: square step: step ] thenReject: [ :target | target = 0 ] ]
]

{ #category : 'tables' }
ChSquares class >> whitePawnTargetsFrom: square [

	^ WhitePawnTargets at: square
]
