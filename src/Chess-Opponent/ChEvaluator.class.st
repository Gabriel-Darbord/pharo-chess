"
I say how good a position is, without looking at any move. My unit is a hundredth of a pawn, and a positive number is good for the side to move.

	ChEvaluator new valueOf: ChPosition initial. ""10, for the right to move""
	ChEvaluator new valueOf: (ChPosition fromFen: 'k7/8/8/8/8/8/8/KQ6 w - - 0 1'). ""more than 900""

I add up the pieces and the squares they stand on, then look at the pawns, the shelter of the kings, the rooks on open files and the pair of bishops. Each part has one value for the middle of the game and one for the end, and I mix both by the pieces that are left. The numbers are my own, chosen by hand.

Use one evaluator for one process: I keep my work in my variables.

Internal representation:

- `Middle` and `End` hold the value of a piece on a square, at `code * 64 + square`. The values of Black are negative.
- `Phases` holds how much a piece counts for the middle of the game. All pieces together give 24.
- `whitePawns` and `blackPawns` list the squares of the pawns, with their number in the first place.
- `whiteCounts` and `blackCounts` hold the number of pawns on each file, `whiteFront` the lowest rank of a white pawn on each file, or 9, and `blackFront` the highest rank of a black pawn, or 0: a pawn of the other side is passed when it is beyond them. The files are at 2 to 9, so each file has two neighbours.
"
Class {
	#name : 'ChEvaluator',
	#superclass : 'Object',
	#instVars : [
		'board',
		'middle',
		'end',
		'phase',
		'whitePawns',
		'blackPawns',
		'whiteFront',
		'blackFront',
		'whiteCounts',
		'blackCounts'
	],
	#classVars : [
		'End',
		'Middle',
		'Phases'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Opponent',
	#package : 'Chess-Opponent'
}

{ #category : 'private - tables' }
ChEvaluator class >> distanceToEdge: fileOrRank [
	"Answer 0 at the edge and 3 in the middle."

	^ fileOrRank - 1 min: 8 - fileOrRank
]

{ #category : 'private - tables' }
ChEvaluator class >> endValueOf: kind file: file rank: rank [

	| column row bonus |
	column := self distanceToEdge: file.
	row := self distanceToEdge: rank.
	bonus := 0.
	kind = Pawn ifTrue: [
			bonus := 10 + ((rank between: 2 and: 7)
				          ifTrue: [ (rank - 2) squared * 2 ]
				          ifFalse: [ 0 ]) ].
	kind = Knight ifTrue: [ bonus := column + row * 6 - 30 ].
	kind = Bishop ifTrue: [ bonus := column + row * 3 - 8 ].
	kind = Rook ifTrue: [
			bonus := rank = 7
				         ifTrue: [ 25 ]
				         ifFalse: [ 10 ] ].
	kind = Queen ifTrue: [ bonus := column + row * 5 - 5 ].
	kind = King ifTrue: [ bonus := column + row * 10 - 30 ].
	^ (self valueOfKind: kind) + bonus
]

{ #category : 'class initialization' }
ChEvaluator class >> initialize [

	Phases := Array new: Black + King withAll: 0.
	{
		(Knight -> 1).
		(Bishop -> 1).
		(Rook -> 2).
		(Queen -> 4) } do: [ :each |
			Phases
				at: each key put: each value;
				at: Black + each key put: each value ].
	Middle := self tableWith: [ :kind :file :rank | self middleValueOf: kind file: file rank: rank ].
	End := self tableWith: [ :kind :file :rank | self endValueOf: kind file: file rank: rank ]
]

{ #category : 'private - tables' }
ChEvaluator class >> middleBonusOfKingOn: file rank: rank [
	"A king that has castled is safe. In front of its pawns, it is not."

	rank = 1 ifTrue: [ ^ #( 20 35 15 0 0 -10 35 20 ) at: file ].
	^ (rank * -20 max: -80) + 10
]

{ #category : 'private - tables' }
ChEvaluator class >> middleBonusOfPawnIn: column rank: rank [

	| advance |
	(rank = 1 or: [ rank = 8 ]) ifTrue: [ ^ 0 ].
	advance := rank - 2.
	column = 3 ifTrue: [ ^ #( 0 15 30 32 45 65 ) at: advance + 1 ].
	column = 2 ifTrue: [ ^ #( 0 5 12 18 30 60 ) at: advance + 1 ].
	^ #( 0 2 2 8 25 55 ) at: advance + 1
]

{ #category : 'private - tables' }
ChEvaluator class >> middleValueOf: kind file: file rank: rank [

	| column row bonus |
	column := self distanceToEdge: file.
	row := self distanceToEdge: rank.
	bonus := 0.
	kind = Pawn ifTrue: [ bonus := self middleBonusOfPawnIn: column rank: rank ].
	kind = Knight ifTrue: [ bonus := column + row * 8 - 30 ].
	kind = Bishop ifTrue: [ bonus := column + row * 4 - 10 ].
	kind = Rook ifTrue: [
			bonus := column * 3 + (rank = 7
				          ifTrue: [ 20 ]
				          ifFalse: [ 0 ]) ].
	kind = Queen ifTrue: [ bonus := column + row ].
	kind = King ifTrue: [ bonus := self middleBonusOfKingOn: file rank: rank ].
	(rank = 1 and: [ kind = Knight or: [ kind = Bishop ] ]) ifTrue: [ bonus := bonus - 10 ].
	^ (self valueOfKind: kind) + bonus
]

{ #category : 'private - tables' }
ChEvaluator class >> tableWith: aBlock [
	"The block gets a kind, a file and a rank as its owner sees the board."

	| table |
	table := Array new: Black + King * 64 + 64 withAll: 0.
	Pawn to: King do: [ :kind |
			1 to: 64 do: [ :square |
					| file rank |
					file := ChSquares fileOf: square.
					rank := ChSquares rankOf: square.
					table
						at: kind * 64 + square put: (aBlock value: kind value: file value: rank);
						at: Black + kind * 64 + square put: (aBlock value: kind value: file value: 9 - rank) negated ] ].
	^ table
]

{ #category : 'accessing' }
ChEvaluator class >> valueOfKind: kind [
	"Answer the value of a piece wherever it stands."

	^ #( 100 315 330 500 950 0 ) at: kind
]

{ #category : 'private' }
ChEvaluator >> add: aNumber [

	middle := middle + aNumber.
	end := end + aNumber
]

{ #category : 'private' }
ChEvaluator >> addBlackPawns [

	2 to: blackPawns first + 1 do: [ :index |
			| square file rank |
			square := blackPawns at: index.
			file := (square - 1 bitAnd: 7) + 2.
			rank := (square - 1 bitShift: -3) + 1.
			(blackCounts at: file) > 1 ifTrue: [ self add: 10 ].
			((blackCounts at: file - 1) = 0 and: [ (blackCounts at: file + 1) = 0 ]) ifTrue: [ self add: 12 ].
			((whiteFront at: file) > rank and: [ (whiteFront at: file - 1) >= rank and: [ (whiteFront at: file + 1) >= rank ] ]) ifTrue: [
				self addPassedPawnOf: -1 rank: 9 - rank ] ]
]

{ #category : 'private' }
ChEvaluator >> addBlackShelter: square [

	square < 49 ifTrue: [ ^ self ].
	(ChSquares kingTargetsFrom: square) do: [ :target | (board at: target) = (Black + Pawn) ifTrue: [ middle := middle - 9 ] ]
]

{ #category : 'private' }
ChEvaluator >> addChaseWithWhiteKing: whiteKing blackKing: blackKing [
	"Mate needs the king of the loser at the edge, and the other king near it. This matters when the loser has no pawn left to play for."

	| distance |
	distance := ((ChSquares fileOf: whiteKing) - (ChSquares fileOf: blackKing)) abs
	            + ((ChSquares rankOf: whiteKing) - (ChSquares rankOf: blackKing)) abs.
	(end > 350 and: [ blackPawns first = 0 ]) ifTrue: [ ^ end := end + (14 - distance * 6) + (6 - (self centrality: blackKing) * 12) ].
	(end < -350 and: [ whitePawns first = 0 ]) ifTrue: [ end := end - (14 - distance * 6) - (6 - (self centrality: whiteKing) * 12) ]
]

{ #category : 'private' }
ChEvaluator >> addPassedPawnOf: sign rank: rank [
	"No pawn of the other side can stop it any more."

	middle := middle + (sign * (#( 0 5 8 15 30 55 90 0 ) at: rank)).
	end := end + (sign * (#( 0 12 18 35 65 110 170 0 ) at: rank))
]

{ #category : 'private' }
ChEvaluator >> addPieces [

	| whiteBishops blackBishops |
	self clearPawns.
	middle := end := phase := whiteBishops := blackBishops := 0.
	1 to: 64 do: [ :square |
			| code index |
			code := board at: square.
			code = 0 ifFalse: [
					index := (code bitShift: 6) + square.
					middle := middle + (Middle at: index).
					end := end + (End at: index).
					phase := phase + (Phases at: code).
					code = Pawn ifTrue: [ self noteWhitePawn: square ].
					code = (Black + Pawn) ifTrue: [ self noteBlackPawn: square ].
					code = Bishop ifTrue: [ whiteBishops := whiteBishops + 1 ].
					code = (Black + Bishop) ifTrue: [ blackBishops := blackBishops + 1 ] ] ].
	self add: whiteBishops // 2 - (blackBishops // 2) * 30.
	self addRooks
]

{ #category : 'private' }
ChEvaluator >> addRooks [
	"A rook wants a file without pawns of its own, and even more a file without any."

	1 to: 64 do: [ :square |
			| code |
			code := board at: square.
			(code bitAnd: 7) = Rook ifTrue: [
					| file |
					file := (square - 1 bitAnd: 7) + 2.
					code = Rook
						ifTrue: [
								(whiteCounts at: file) = 0 ifTrue: [
										middle := middle + ((blackCounts at: file) = 0
											           ifTrue: [ 25 ]
											           ifFalse: [ 12 ]) ] ]
						ifFalse: [
								(blackCounts at: file) = 0 ifTrue: [
										middle := middle - ((whiteCounts at: file) = 0
											           ifTrue: [ 25 ]
											           ifFalse: [ 12 ]) ] ] ] ]
]

{ #category : 'private' }
ChEvaluator >> addWhitePawns [

	2 to: whitePawns first + 1 do: [ :index |
			| square file rank |
			square := whitePawns at: index.
			file := (square - 1 bitAnd: 7) + 2.
			rank := (square - 1 bitShift: -3) + 1.
			(whiteCounts at: file) > 1 ifTrue: [ self add: -10 ].
			((whiteCounts at: file - 1) = 0 and: [ (whiteCounts at: file + 1) = 0 ]) ifTrue: [ self add: -12 ].
			((blackFront at: file) < rank and: [ (blackFront at: file - 1) <= rank and: [ (blackFront at: file + 1) <= rank ] ]) ifTrue: [
				self addPassedPawnOf: 1 rank: rank ] ]
]

{ #category : 'private' }
ChEvaluator >> addWhiteShelter: square [
	"Count the pawns in front of a king that stayed at home."

	square > 16 ifTrue: [ ^ self ].
	(ChSquares kingTargetsFrom: square) do: [ :target | (board at: target) = Pawn ifTrue: [ middle := middle + 9 ] ]
]

{ #category : 'private' }
ChEvaluator >> centrality: square [
	"Answer 0 in a corner and 6 in the middle."

	| file rank |
	file := ChSquares fileOf: square.
	rank := ChSquares rankOf: square.
	^ (file - 1 min: 8 - file) + (rank - 1 min: 8 - rank)
]

{ #category : 'private' }
ChEvaluator >> clearPawns [

	whitePawns at: 1 put: 0.
	blackPawns at: 1 put: 0.
	1 to: 10 do: [ :file |
			whiteCounts at: file put: 0.
			blackCounts at: file put: 0.
			whiteFront at: file put: 9.
			blackFront at: file put: 0 ]
]

{ #category : 'initialization' }
ChEvaluator >> initialize [

	super initialize.
	whitePawns := Array new: 65.
	blackPawns := Array new: 65.
	whiteCounts := Array new: 10.
	blackCounts := Array new: 10.
	whiteFront := Array new: 10.
	blackFront := Array new: 10
]

{ #category : 'private' }
ChEvaluator >> noteBlackPawn: square [

	| count file |
	count := blackPawns first + 1.
	blackPawns
		at: 1 put: count;
		at: count + 1 put: square.
	file := (square - 1 bitAnd: 7) + 2.
	blackCounts at: file put: (blackCounts at: file) + 1.
	blackFront at: file put: (square - 1 bitShift: -3) + 1
]

{ #category : 'private' }
ChEvaluator >> noteWhitePawn: square [

	| count file |
	count := whitePawns first + 1.
	whitePawns
		at: 1 put: count;
		at: count + 1 put: square.
	file := (square - 1 bitAnd: 7) + 2.
	whiteCounts at: file put: (whiteCounts at: file) + 1.
	(whiteFront at: file) = 9 ifTrue: [ whiteFront at: file put: (square - 1 bitShift: -3) + 1 ]
]

{ #category : 'evaluating' }
ChEvaluator >> valueOf: aPosition [

	| value |
	board := aPosition board.
	self addPieces.
	self addWhitePawns.
	self addBlackPawns.
	self addWhiteShelter: aPosition whiteKing.
	self addBlackShelter: aPosition blackKing.
	phase <= 8 ifTrue: [ self addChaseWithWhiteKing: aPosition whiteKing blackKing: aPosition blackKing ].
	phase > 24 ifTrue: [ phase := 24 ].
	value := middle * phase + (end * (24 - phase)) quo: 24.
	^ (aPosition isWhiteToMove
		   ifTrue: [ value ]
		   ifFalse: [ 0 - value ]) + 10
]
