"
I find the legal moves of one position. Users ask the position instead:

	ChPosition initial legalMoves size. ""20""

I never make a move to see whether it leaves the king in check. I look from the king first, along the eight rays and at the knight's and pawn's distance, and keep:

- `checkCount`, how many pieces give check. With two, only the king moves.
- `evasions`, when one piece gives check: a board with 1 on the squares that stop the check, by capture or by a piece in between.
- `pinAxes`, when a piece is pinned: a board with the line on which that piece may still move. The line is 1 for a file, 2 for a rank, 3 and 4 for the two diagonals.

En passant is the exception: it takes two pawns off their squares at once, so I look at the board that it leaves.
"
Class {
	#name : 'ChMoveGenerator',
	#superclass : 'Object',
	#instVars : [
		'board',
		'castlingRooks',
		'enPassantSquare',
		'own',
		'enemy',
		'kingSquare',
		'checkCount',
		'evasions',
		'pinAxes',
		'moves'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
ChMoveGenerator class >> on: aPosition [
	"Answer a generator for the side to move."

	^ self on: aPosition forWhite: aPosition isWhiteToMove
]

{ #category : 'instance creation' }
ChMoveGenerator class >> on: aPosition forWhite: aBoolean [

	^ self new setPosition: aPosition forWhite: aBoolean
]

{ #category : 'private - moves' }
ChMoveGenerator >> addCastlingWith: rook kingTo: kingTarget rookTo: rookTarget [

	| without |
	rook = 0 ifTrue: [ ^ self ].
	((kingSquare min: rook) min: (kingTarget min: rookTarget)) to:
	((kingSquare max: rook) max: (kingTarget max: rookTarget)) do: [ :square |
		((board at: square) = 0 or: [ square = kingSquare or: [ square = rook ] ]) ifFalse: [ ^ self ] ].
	without := board copy.
	without
		at: kingSquare put: 0;
		at: rook put: 0.
	(kingSquare min: kingTarget) to: (kingSquare max: kingTarget) do: [ :square |
		(self isAttacked: square on: without) ifTrue: [ ^ self ] ].
	moves addLast: (ChMove fromSquare: kingSquare toSquare: rook)
]

{ #category : 'private - moves' }
ChMoveGenerator >> addCastlings [

	| index corner |
	own = White
		ifTrue: [
			index := 1.
			corner := 1 ]
		ifFalse: [
			index := 3.
			corner := 57 ].
	self addCastlingWith: (castlingRooks at: index) kingTo: corner + 6 rookTo: corner + 5.
	self addCastlingWith: (castlingRooks at: index + 1) kingTo: corner + 2 rookTo: corner + 3
]

{ #category : 'private - checks' }
ChMoveGenerator >> addCheckAlong: ray upTo: anIndex [

	checkCount := checkCount + 1.
	evasions := ByteArray new: 64.
	1 to: anIndex do: [ :index | evasions at: (ray at: index) put: 1 ]
]

{ #category : 'private - checks' }
ChMoveGenerator >> addCheckFrom: square [

	checkCount := checkCount + 1.
	evasions := ByteArray new: 64.
	evasions at: square put: 1
]

{ #category : 'private - moves' }
ChMoveGenerator >> addKingCaptures [

	| without |
	without := nil.
	(ChSquares kingTargetsFrom: kingSquare) do: [ :to |
			| piece |
			piece := board at: to.
			(piece > 0 and: [ (piece bitAnd: Black) = enemy ]) ifTrue: [
					without ifNil: [
							without := board copy.
							without at: kingSquare put: 0 ].
					(self isAttacked: to on: without) ifFalse: [ moves addLast: (ChMove fromSquare: kingSquare toSquare: to) ] ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addKingMoves [

	| targets without |
	without := nil.
	targets := ChSquares kingTargetsFrom: kingSquare.
	1 to: targets size do: [ :index |
		| to piece |
		to := targets at: index.
		piece := board at: to.
		(piece = 0 or: [ (piece bitAnd: Black) = enemy ]) ifTrue: [
			without ifNil: [
				without := board copy.
				without at: kingSquare put: 0 ].
			(self isAttacked: to on: without) ifFalse: [ moves addLast: (ChMove fromSquare: kingSquare toSquare: to) ] ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addKnightMovesFrom: from [

	| targets |
	targets := ChSquares knightTargetsFrom: from.
	1 to: targets size do: [ :index |
		| to piece |
		to := targets at: index.
		piece := board at: to.
		(piece = 0 or: [ (piece bitAnd: Black) = enemy ]) ifTrue: [ self addMoveFrom: from to: to ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addMoveFrom: from to: to [

	(self stopsCheck: to) ifTrue: [ moves addLast: (ChMove fromSquare: from toSquare: to) ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addMovesOf: kind from: square axis: axis [
	"The axis is the line on which the piece is pinned, or 0."

	kind = Pawn ifTrue: [ ^ self addPawnMovesFrom: square axis: axis ].
	kind = Knight ifTrue: [
		axis = 0 ifTrue: [ self addKnightMovesFrom: square ].
		^ self ].
	kind = Bishop ifTrue: [ ^ self addSlidesFrom: square directions: 5 to: 8 axis: axis ].
	kind = Rook ifTrue: [ ^ self addSlidesFrom: square directions: 1 to: 4 axis: axis ].
	kind = Queen ifTrue: [ self addSlidesFrom: square directions: 1 to: 8 axis: axis ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addPawnAdvancesFrom: from [

	| step to |
	step := own = White
		        ifTrue: [ 8 ]
		        ifFalse: [ -8 ].
	to := from + step.
	(board at: to) = 0 ifFalse: [ ^ self ].
	self addPawnMoveFrom: from to: to.
	(ChSquares rankOf: from) = (own = White
		 ifTrue: [ 2 ]
		 ifFalse: [ 7 ]) ifFalse: [ ^ self ].
	to := to + step.
	(board at: to) = 0 ifTrue: [ self addMoveFrom: from to: to ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addPawnCapturesFrom: from axis: axis [

	| targets |
	targets := self pawnTargetsFrom: from.
	1 to: targets size do: [ :index |
		| to piece |
		to := targets at: index.
		piece := board at: to.
		(axis = 0 or: [ axis = (self diagonalFrom: from to: to) ]) ifTrue: [
			piece = 0
				ifTrue: [
					(to = enPassantSquare and: [ self isEnPassantLegalFrom: from ]) ifTrue: [
						moves addLast: (ChMove fromSquare: from toSquare: to) ] ]
				ifFalse: [ (piece bitAnd: Black) = enemy ifTrue: [ self addPawnMoveFrom: from to: to ] ] ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addPawnMoveFrom: from to: to [

	(to between: 9 and: 56) ifTrue: [ ^ self addMoveFrom: from to: to ].
	(self stopsCheck: to) ifFalse: [ ^ self ].
	Queen to: Knight by: -1 do: [ :kind |
		moves addLast: (ChMove fromSquare: from toSquare: to promotionCode: kind) ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addPawnMovesFrom: from axis: axis [

	axis <= 1 ifTrue: [ self addPawnAdvancesFrom: from ].
	axis = 1 ifFalse: [ self addPawnCapturesFrom: from axis: axis ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addPieceMoves [

	| axis |
	axis := 0.
	1 to: 64 do: [ :square |
		| piece |
		piece := board at: square.
		(piece > 0 and: [ (piece bitAnd: Black) = own ]) ifTrue: [
			pinAxes ifNotNil: [ axis := pinAxes at: square ].
			self addMovesOf: (piece bitAnd: 7) from: square axis: axis ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addSlidesFrom: from along: ray [

	1 to: ray size do: [ :index |
		| to piece |
		to := ray at: index.
		piece := board at: to.
		(piece = 0 or: [ (piece bitAnd: Black) = enemy ]) ifTrue: [ self addMoveFrom: from to: to ].
		piece = 0 ifFalse: [ ^ self ] ]
]

{ #category : 'private - moves' }
ChMoveGenerator >> addSlidesFrom: from directions: first to: last axis: axis [

	| rays |
	rays := ChSquares raysFrom: from.
	first to: last do: [ :direction |
		(axis = 0 or: [ direction + 1 // 2 = axis ]) ifTrue: [ self addSlidesFrom: from along: (rays at: direction) ] ]
]

{ #category : 'accessing' }
ChMoveGenerator >> captures [
	"Answer the legal moves that take a piece. This is faster than to choose them among all the moves."

	moves := OrderedCollection new: 16.
	self findChecksAndPins.
	self keepCaptures.
	checkCount < 2 ifTrue: [ self addPieceMoves ].
	self addKingCaptures.
	^ moves
]

{ #category : 'private - moves' }
ChMoveGenerator >> diagonalFrom: from to: to [
	"Answer 3 for the diagonal that goes up to the right, else 4, as in `pinAxes`."

	^ (to - from) abs = 9
		  ifTrue: [ 3 ]
		  ifFalse: [ 4 ]
]

{ #category : 'private - checks' }
ChMoveGenerator >> findChecksAndPins [

	| rays targets |
	checkCount := 0.
	evasions := nil.
	pinAxes := nil.
	rays := ChSquares raysFrom: kingSquare.
	1 to: 8 do: [ :direction | self lookFromKingAlong: (rays at: direction) direction: direction ].
	targets := ChSquares knightTargetsFrom: kingSquare.
	1 to: targets size do: [ :index |
		(board at: (targets at: index)) = (enemy + Knight) ifTrue: [ self addCheckFrom: (targets at: index) ] ].
	targets := self pawnTargetsFrom: kingSquare.
	1 to: targets size do: [ :index |
		(board at: (targets at: index)) = (enemy + Pawn) ifTrue: [ self addCheckFrom: (targets at: index) ] ]
]

{ #category : 'testing' }
ChMoveGenerator >> hasEnPassant [
	"Answer whether a pawn can legally capture en passant."

	enPassantSquare = 0 ifTrue: [ ^ false ].
	^ (self squaresOfPawnsCapturingOn: enPassantSquare) anySatisfy: [ :from | self isEnPassantLegalFrom: from ]
]

{ #category : 'testing' }
ChMoveGenerator >> isAttacked: square [
	"Answer whether the other side attacks the square."

	^ self isAttacked: square on: board
]

{ #category : 'private - attacks' }
ChMoveGenerator >> isAttacked: square on: aBoard [

	| targets pawn knight king |
	knight := enemy + Knight.
	targets := ChSquares knightTargetsFrom: square.
	1 to: targets size do: [ :index | (aBoard at: (targets at: index)) = knight ifTrue: [ ^ true ] ].
	pawn := enemy + Pawn.
	targets := self pawnTargetsFrom: square.
	1 to: targets size do: [ :index | (aBoard at: (targets at: index)) = pawn ifTrue: [ ^ true ] ].
	king := enemy + King.
	targets := ChSquares kingTargetsFrom: square.
	1 to: targets size do: [ :index | (aBoard at: (targets at: index)) = king ifTrue: [ ^ true ] ].
	^ self isAttackedFromFar: square on: aBoard
]

{ #category : 'private - attacks' }
ChMoveGenerator >> isAttackedFromFar: square on: aBoard [

	| rays queen slider |
	rays := ChSquares raysFrom: square.
	queen := enemy + Queen.
	slider := enemy + Rook.
	1 to: 8 do: [ :direction |
		| ray index size piece |
		direction = 5 ifTrue: [ slider := enemy + Bishop ].
		ray := rays at: direction.
		size := ray size.
		index := 1.
		[ index <= size and: [ (piece := aBoard at: (ray at: index)) = 0 ] ] whileTrue: [ index := index + 1 ].
		(index <= size and: [ piece = slider or: [ piece = queen ] ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
ChMoveGenerator >> isCheck [

	^ self isAttacked: kingSquare on: board
]

{ #category : 'private - moves' }
ChMoveGenerator >> isEnPassantLegalFrom: from [

	| after |
	after := board copy.
	after
		at: from put: 0;
		at: enPassantSquare put: own + Pawn;
		at: (own = White
				 ifTrue: [ enPassantSquare - 8 ]
				 ifFalse: [ enPassantSquare + 8 ])
		put: 0.
	^ (self isAttacked: kingSquare on: after) not
]

{ #category : 'private - checks' }
ChMoveGenerator >> isSlider: piece along: direction [

	| kind |
	kind := piece bitAnd: 7.
	^ kind = Queen or: [
		  kind = (direction <= 4
			   ifTrue: [ Rook ]
			   ifFalse: [ Bishop ]) ]
]

{ #category : 'private - checks' }
ChMoveGenerator >> keepCaptures [
	"Take a square without an enemy for a square that does not stop the check, so that no piece goes there. En passant does not look at `evasions`."

	| targets |
	targets := ByteArray new: 64.
	1 to: 64 do: [ :square |
			| piece |
			piece := board at: square.
			(piece > 0 and: [ (piece bitAnd: Black) = enemy and: [ self stopsCheck: square ] ]) ifTrue: [ targets at: square put: 1 ] ].
	evasions := targets
]

{ #category : 'private - checks' }
ChMoveGenerator >> lookFromKingAlong: ray direction: direction [
	"Find the piece that gives check along the ray, or the piece that is pinned on it."

	| blocker |
	blocker := 0.
	1 to: ray size do: [ :index |
		| square piece |
		square := ray at: index.
		piece := board at: square.
		piece = 0 ifFalse: [
			(piece bitAnd: Black) = own
				ifTrue: [
					blocker = 0 ifFalse: [ ^ self ].
					blocker := square ]
				ifFalse: [
					(self isSlider: piece along: direction) ifFalse: [ ^ self ].
					^ blocker = 0
						  ifTrue: [ self addCheckAlong: ray upTo: index ]
						  ifFalse: [ self pin: blocker direction: direction ] ] ] ]
]

{ #category : 'accessing' }
ChMoveGenerator >> moves [
	"Answer the legal moves."

	moves := OrderedCollection new: 48.
	self findChecksAndPins.
	checkCount < 2 ifTrue: [ self addPieceMoves ].
	self addKingMoves.
	checkCount = 0 ifTrue: [ self addCastlings ].
	^ moves
]

{ #category : 'private - attacks' }
ChMoveGenerator >> pawnTargetsFrom: square [
	"Answer where a pawn of mine captures from the square. An enemy pawn on one of these squares attacks this one."

	^ own = White
		  ifTrue: [ ChSquares whitePawnTargetsFrom: square ]
		  ifFalse: [ ChSquares blackPawnTargetsFrom: square ]
]

{ #category : 'private - checks' }
ChMoveGenerator >> pin: square direction: direction [

	pinAxes ifNil: [ pinAxes := ByteArray new: 64 ].
	pinAxes at: square put: direction + 1 // 2
]

{ #category : 'initialization' }
ChMoveGenerator >> setPosition: aPosition forWhite: aBoolean [

	board := aPosition board.
	castlingRooks := aPosition castlingRooks.
	enPassantSquare := aPosition enPassantSquare.
	aBoolean
		ifTrue: [
			own := White.
			enemy := Black.
			kingSquare := aPosition whiteKing ]
		ifFalse: [
			own := Black.
			enemy := White.
			kingSquare := aPosition blackKing ]
]

{ #category : 'private - attacks' }
ChMoveGenerator >> squaresOfPawnsCapturingOn: square [

	| pawn |
	pawn := own + Pawn.
	^ (own = White
		   ifTrue: [ ChSquares blackPawnTargetsFrom: square ]
		   ifFalse: [ ChSquares whitePawnTargetsFrom: square ]) select: [ :from | (board at: from) = pawn ]
]

{ #category : 'private - checks' }
ChMoveGenerator >> stopsCheck: square [

	^ evasions isNil or: [ (evasions at: square) = 1 ]
]
