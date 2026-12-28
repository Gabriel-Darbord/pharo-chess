"
I find a good move by looking ahead, as deep as my level allows. `ChOpponent` runs me in the background; I make the process that calls me wait:

	(ChThinker level: ChLevel expert) bestMoveIn: ChPosition initial

`bestMoveIn:while:` answers the best move I have as soon as its block answers false.

I use the usual means of chess programs (see https://www.chessprogramming.org):

- alpha-beta with a window of one point for all moves but the first, one move deeper each time;
- quiescence: at the end of a line I go on with captures, so I do not stop in the middle of an exchange;
- a table of the positions I have seen, since many lines lead to the same one;
- the null move: when the other side may play twice and I am still too good, I do not look further;
- fewer moves ahead for moves that come late in the order, and one more in check.

Values are in hundredths of a pawn for the side to move. `Mate` minus a number of moves is a mate in this number.

Internal representation:

- `tableKeys` holds the key of the position in each place of the table, and `tableEntries` what I know about it, packed in one integer: see `store:value:bound:move:depth:ply:`.
- A key is made of one random number for each piece on its square, for the rights to castle, for the square of en passant and for the side to move. The numbers are the same in every image.
- `killers` holds two quiet moves for each distance from the root that were too good there. `history` counts how often a piece was too good on a square.
- `seed` changes the noise from one thinker to the next.
"
Class {
	#name : 'ChThinker',
	#superclass : 'Object',
	#instVars : [
		'level',
		'random',
		'seed',
		'evaluator',
		'tableKeys',
		'tableEntries',
		'killers',
		'history',
		'nodes',
		'deadline',
		'isStopped',
		'best',
		'bestValue',
		'depth',
		'goesOn'
	],
	#classVars : [
		'BlackKey',
		'CastlingKeys',
		'PassantKeys',
		'PieceKeys'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Opponent',
	#package : 'Chess-Opponent'
}

{ #category : 'class initialization' }
ChThinker class >> initialize [

	| random |
	random := Random seed: 20261228.
	PieceKeys := self keys: Black + King * 64 + 64 with: random.
	CastlingKeys := self keys: 64 with: random.
	PassantKeys := self keys: 64 with: random.
	BlackKey := (self keys: 1 with: random) first
]

{ #category : 'private' }
ChThinker class >> keys: anInteger with: aRandom [
	"Two halves, because a Random has no more than 31 good bits."

	^ (1 to: anInteger) collect: [ :index | ((aRandom nextInteger: 16r3FFFFFFF) bitShift: 30) + (aRandom nextInteger: 16r3FFFFFFF) ]
]

{ #category : 'instance creation' }
ChThinker class >> level: aLevel [

	^ self level: aLevel random: Random new
]

{ #category : 'instance creation' }
ChThinker class >> level: aLevel random: aRandom [
	"The same seed gives the same moves, as long as the time does not end a search."

	^ self new setLevel: aLevel random: aRandom
]

{ #category : 'accessing' }
ChThinker class >> mate [

	^ 30000
]

{ #category : 'thinking' }
ChThinker >> bestMoveIn: aPosition [
	"Answer the move that I would play, or nil when there is no legal move."

	^ self bestMoveIn: aPosition while: [ true ]
]

{ #category : 'thinking' }
ChThinker >> bestMoveIn: aPosition while: aBlock [
	"Answer the best move I have when the block answers false. I evaluate it often, so it must be short."

	| moves |
	self start: aBlock.
	moves := self movesSeenIn: aPosition.
	moves ifEmpty: [ ^ nil ].
	best := moves first.
	[ isStopped or: [ depth >= level depth or: [ moves size = 1 or: [ self hasMate ] ] ] ] whileFalse: [
			depth := depth + 1.
			self tryAll: moves in: aPosition.
			moves
				remove: best;
				addFirst: best ].
	^ best
]

{ #category : 'accessing' }
ChThinker >> bestValue [
	"Answer what the last move is worth for the side that plays it, or nil when I had no choice."

	^ bestValue
]

{ #category : 'private - table' }
ChThinker >> boundOf: entry [

	^ (entry bitShift: -16) bitAnd: 3
]

{ #category : 'private - searching' }
ChThinker >> canSkipTurnIn: aPosition key: key depth: left beta: beta ply: ply [
	"Answer whether I am better than beta even when the other side plays twice. In endings with pawns only, moving can be a disadvantage, so I do not ask then."

	| next |
	(left < 3 or: [ beta abs > 20000 or: [ aPosition lastMove isNull or: [ (self hasPieces: aPosition) not ] ] ]) ifTrue: [ ^ false ].
	(self judge: aPosition key: key) < beta ifTrue: [ ^ false ].
	next := aPosition playUnchecked: ChMove null.
	^ (self
		   search: next
		   key: key
		   depth: left - 3
		   alpha: 0 - beta
		   beta: 1 - beta
		   ply: ply + 1) negated >= beta and: [ isStopped not ]
]

{ #category : 'private - searching' }
ChThinker >> countNode [
	"Stop when the level, the time or the caller says so. The clock is read now and then only, since reading it costs time."

	nodes := nodes + 1.
	nodes >= level nodes ifTrue: [ ^ isStopped := true ].
	(nodes bitAnd: 1023) = 0 ifFalse: [ ^ self ].
	(Time millisecondClockValue > deadline or: [ goesOn value not ]) ifTrue: [ isStopped := true ].
	Processor yield
]

{ #category : 'accessing' }
ChThinker >> depth [
	"Answer how many moves ahead I looked for the last move."

	^ depth
]

{ #category : 'private - table' }
ChThinker >> depthOf: entry [

	^ (entry bitShift: -18) bitAnd: 255
]

{ #category : 'private - table' }
ChThinker >> entryAt: key [
	"Answer 0 when I do not know the position."

	| index |
	index := (key bitAnd: 131071) + 1.
	^ (tableKeys at: index) = key
		  ifTrue: [ tableEntries at: index ]
		  ifFalse: [ 0 ]
]

{ #category : 'private - keys' }
ChThinker >> fullKey: key of: aPosition [

	| result rooks |
	result := aPosition isWhiteToMove
		          ifTrue: [ key ]
		          ifFalse: [ key bitXor: BlackKey ].
	aPosition enPassantSquare > 0 ifTrue: [ result := result bitXor: (PassantKeys at: aPosition enPassantSquare) ].
	rooks := aPosition castlingRooks.
	1 to: 4 do: [ :index | (rooks at: index) > 0 ifTrue: [ result := result bitXor: (CastlingKeys at: (rooks at: index)) ] ].
	^ result
]

{ #category : 'private - judging' }
ChThinker >> gainOf: aMove in: aPosition [

	| captured |
	aMove isPromotion ifTrue: [ ^ 1000 ].
	captured := (aPosition board at: aMove to) bitAnd: 7.
	^ captured = 0
		  ifTrue: [ 100 ]
		  ifFalse: [ ChEvaluator valueOfKind: captured ]
]

{ #category : 'private' }
ChThinker >> hasMate [

	^ bestValue isNotNil and: [ bestValue abs > (self class mate - 200) ]
]

{ #category : 'private - searching' }
ChThinker >> hasPieces: aPosition [
	"Answer whether the side to move has more than pawns."

	| board first last |
	board := aPosition board.
	first := (aPosition isWhiteToMove
		          ifTrue: [ White ]
		          ifFalse: [ Black ]) + Knight.
	last := first + 3.
	1 to: 64 do: [ :square | ((board at: square) between: first and: last) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'initialization' }
ChThinker >> initialize [

	super initialize.
	evaluator := ChEvaluator new.
	tableKeys := Array new: 131072 withAll: 0.
	tableEntries := Array new: 131072 withAll: 0.
	isStopped := false
]

{ #category : 'private - searching' }
ChThinker >> isDraw: aPosition [
	"One repetition is enough: who can repeat once can repeat again."

	aPosition halfmoveClock < 4 ifTrue: [ ^ aPosition halfmoveClock = 0 and: [ aPosition hasInsufficientMaterial ] ].
	^ aPosition halfmoveClock >= 100 or: [ aPosition repetitions > 1 ]
]

{ #category : 'private - table' }
ChThinker >> isKnown: value bound: bound alpha: alpha beta: beta [
	"Answer whether the table is enough to answer the search."

	value >= beta ifTrue: [ ^ (bound bitAnd: 1) = 1 ].
	value <= alpha ifTrue: [ ^ (bound bitAnd: 2) = 2 ].
	^ bound = 3
]

{ #category : 'private - judging' }
ChThinker >> judge: aPosition key: key [
	"The noise depends on the position only, so that I do not change my mind while I think."

	^ (evaluator valueOf: aPosition) + (((key bitXor: seed) bitAnd: 1023) * level noise // 1024) - (level noise // 2)
]

{ #category : 'private - table' }
ChThinker >> moveCodeOf: entry [

	^ entry bitShift: -26
]

{ #category : 'private' }
ChThinker >> movesSeenIn: aPosition [
	"Answer the moves in any order, without those that my level misses. It always sees one."

	| moves seen |
	moves := aPosition legalMoves shuffleBy: random.
	level oversight = 0 ifTrue: [ ^ moves asOrderedCollection ].
	seen := moves select: [ :move | (random nextInteger: 100) > level oversight ].
	^ (seen ifEmpty: [ moves first: (1 min: moves size) ]) asOrderedCollection
]

{ #category : 'accessing' }
ChThinker >> nodes [
	"Answer how many positions I looked at for the last move."

	^ nodes
]

{ #category : 'private - ordering' }
ChThinker >> noteQuiet: aMove in: aPosition depth: left ply: ply [

	| index |
	(killers at: ply * 2 + 1) = aMove ifFalse: [
			killers
				at: ply * 2 + 2 put: (killers at: ply * 2 + 1);
				at: ply * 2 + 1 put: aMove ].
	index := ((aPosition board at: aMove from) bitShift: 6) + aMove to.
	history at: index put: ((history at: index) + (left * left) min: 80000)
]

{ #category : 'private - keys' }
ChThinker >> pieceKeyAfter: aMove from: aPosition to: next key: key [
	"Only two squares change, but for castling and en passant."

	| from to board piece captured result |
	from := aMove from.
	to := aMove to.
	board := aPosition board.
	piece := board at: from.
	captured := board at: to.
	result := (key bitXor: (PieceKeys at: (piece bitShift: 6) + from)) bitXor: (PieceKeys at: ((next board at: to) bitShift: 6) + to).
	captured = 0 ifTrue: [
			^ ((piece bitAnd: 7) = Pawn and: [ to = aPosition enPassantSquare ])
				  ifTrue: [ self pieceKeyOf: next board ]
				  ifFalse: [ result ] ].
	(captured bitAnd: Black) = (piece bitAnd: Black) ifTrue: [ ^ self pieceKeyOf: next board ].
	^ result bitXor: (PieceKeys at: (captured bitShift: 6) + to)
]

{ #category : 'private - keys' }
ChThinker >> pieceKeyOf: board [

	| key |
	key := 0.
	board doWithIndex: [ :code :square | code = 0 ifFalse: [ key := key bitXor: (PieceKeys at: (code bitShift: 6) + square) ] ].
	^ key
]

{ #category : 'private - ordering' }
ChThinker >> scoresOf: moves in: aPosition first: moveCode ply: ply [
	"The sooner a good move comes, the fewer moves I look at. The order is: the best move I know, captures of big pieces by small ones, quiet moves that were good nearby."

	| board scores killer other |
	board := aPosition board.
	scores := Array new: moves size.
	killer := killers at: ply * 2 + 1.
	other := killers at: ply * 2 + 2.
	1 to: moves size do: [ :index |
			| move piece captured score |
			move := moves at: index.
			piece := board at: move from.
			captured := board at: move to.
			score := (captured = 0 or: [ (captured bitAnd: Black) = (piece bitAnd: Black) ])
				         ifTrue: [
						         (move = killer or: [ move = other ])
							         ifTrue: [ 90000 ]
							         ifFalse: [ history at: (piece bitShift: 6) + move to ] ]
				         ifFalse: [ 100000 + ((captured bitAnd: 7) * 16) - (piece bitAnd: 7) ].
			move promotionCode > 0 ifTrue: [
					score := score + (move promotionCode = Queen
						          ifTrue: [ 200000 ]
						          ifFalse: [ 0 ]) ].
			(moveCode > 0 and: [ move hash = moveCode ]) ifTrue: [ score := score + 1000000 ].
			scores at: index put: score ].
	^ scores
]

{ #category : 'private - searching' }
ChThinker >> search: aPosition key: key depth: depthLeft alpha: alpha beta: beta ply: ply [
	"Answer the value of the position when it is between alpha and beta. Else, answer a value on the same side of them."

	| isCheck left fullKey entry known |
	self countNode.
	(isStopped or: [ self isDraw: aPosition ]) ifTrue: [ ^ 0 ].
	isCheck := aPosition isCheck.
	left := isCheck
		        ifTrue: [ depthLeft + 1 ]
		        ifFalse: [ depthLeft ].
	(left <= 0 or: [ ply > 100 ]) ifTrue: [
			^ self
				  settle: aPosition
				  key: key
				  alpha: alpha
				  beta: beta ].
	fullKey := self fullKey: key of: aPosition.
	entry := self entryAt: fullKey.
	(self depthOf: entry) >= left ifTrue: [
			known := self valueOf: entry ply: ply.
			(self
				 isKnown: known
				 bound: (self boundOf: entry)
				 alpha: alpha
				 beta: beta) ifTrue: [ ^ known ] ].
	(isCheck not and: [
			 self
				 canSkipTurnIn: aPosition
				 key: key
				 depth: left
				 beta: beta
				 ply: ply ]) ifTrue: [ ^ beta ].
	^ self
		  tryMovesOf: aPosition
		  key: key
		  fullKey: fullKey
		  first: (self moveCodeOf: entry)
		  isCheck: isCheck
		  depth: left
		  alpha: alpha
		  beta: beta
		  ply: ply
]

{ #category : 'initialization' }
ChThinker >> setLevel: aLevel random: aRandom [

	level := aLevel.
	random := aRandom.
	seed := random nextInteger: 16rFFFFF
]

{ #category : 'private - searching' }
ChThinker >> settle: aPosition key: key alpha: alpha beta: beta [
	"Go on with captures and promotions only, since the side to move may also leave them."

	| low top moves scores |
	top := self judge: aPosition key: key.
	(level isCareful not or: [ top >= beta ]) ifTrue: [ ^ top ].
	low := alpha max: top.
	moves := (ChMoveGenerator on: aPosition) captures asArray.
	scores := self
		          scoresOf: moves
		          in: aPosition
		          first: 0
		          ply: 1.
	1 to: moves size do: [ :index |
			| move next value |
			move := self takeBestOf: moves scores: scores from: index.
			(self gainOf: move in: aPosition) + top + 150 > alpha ifTrue: [
					self countNode.
					isStopped ifTrue: [ ^ 0 ].
					next := aPosition playUnchecked: move.
					value := 0 - (self
						          settle: next
						          key: (self
								           pieceKeyAfter: move
								           from: aPosition
								           to: next
								           key: key)
						          alpha: 0 - beta
						          beta: 0 - low).
					value > low ifTrue: [ low := value ].
					low >= beta ifTrue: [ ^ low ] ] ].
	^ low
]

{ #category : 'private' }
ChThinker >> start: aBlock [

	goesOn := aBlock.
	isStopped := false.
	nodes := depth := 0.
	bestValue := nil.
	deadline := Time millisecondClockValue + level time asMilliSeconds.
	killers := Array new: 512.
	history := Array new: Black + King * 64 + 64 withAll: 0
]

{ #category : 'private - table' }
ChThinker >> store: key value: value bound: bound move: aMove depth: left ply: ply [
	"The bound tells what the value is: 1 for at least, 2 for at most, 3 for exact. A mate is stored as its distance from the position, not from the root."

	| index stored |
	index := (key bitAnd: 131071) + 1.
	stored := value.
	value > 20000 ifTrue: [ stored := value + ply ].
	value < -20000 ifTrue: [ stored := value - ply ].
	tableKeys at: index put: key.
	tableEntries at: index put: stored + 32768 + (bound bitShift: 16) + ((left min: 255) bitShift: 18) + (aMove hash bitShift: 26)
]

{ #category : 'private - ordering' }
ChThinker >> takeBestOf: moves scores: scores from: start [
	"Bring the best move that is left to the place `start`. Most of the time only a few are needed, so I do not sort them all."

	| top topScore move |
	top := start.
	topScore := scores at: start.
	start + 1 to: scores size do: [ :index |
			(scores at: index) > topScore ifTrue: [
					top := index.
					topScore := scores at: index ] ].
	move := moves at: top.
	moves
		at: top put: (moves at: start);
		at: start put: move.
	scores
		at: top put: (scores at: start);
		at: start put: topScore.
	^ move
]

{ #category : 'private' }
ChThinker >> tryAll: moves in: aPosition [
	"When I am stopped in the middle, the best move up to there is still good: the best one of the depth before was the first."

	| key alpha isFirst |
	key := self pieceKeyOf: aPosition board.
	alpha := -32000.
	isFirst := true.
	moves do: [ :move |
			| next nextKey value |
			next := aPosition playUnchecked: move.
			nextKey := self
				           pieceKeyAfter: move
				           from: aPosition
				           to: next
				           key: key.
			isFirst ifFalse: [
					value := 0 - (self
						          search: next
						          key: nextKey
						          depth: depth - 1
						          alpha: -1 - alpha
						          beta: 0 - alpha
						          ply: 1) ].
			(isFirst or: [ value > alpha ]) ifTrue: [
					value := 0 - (self
						          search: next
						          key: nextKey
						          depth: depth - 1
						          alpha: -32000
						          beta: 0 - alpha
						          ply: 1) ].
			isStopped ifTrue: [ ^ self ].
			isFirst := false.
			value > alpha ifTrue: [
					alpha := bestValue := value.
					best := move ] ]
]

{ #category : 'private - searching' }
ChThinker >> tryMovesOf: aPosition key: key fullKey: fullKey first: moveCode isCheck: isCheck depth: left alpha: alpha beta: beta ply: ply [

	| moves scores low top topMove |
	moves := (ChMoveGenerator on: aPosition) moves asArray.
	moves ifEmpty: [
			^ isCheck
				  ifTrue: [ ply - self class mate ]
				  ifFalse: [ 0 ] ].
	scores := self
		          scoresOf: moves
		          in: aPosition
		          first: moveCode
		          ply: ply.
	low := alpha.
	top := -32000.
	1 to: moves size do: [ :index |
			| move next nextKey value isQuiet |
			move := self takeBestOf: moves scores: scores from: index.
			isQuiet := (scores at: index) < 100000.
			next := aPosition playUnchecked: move.
			nextKey := self
				           pieceKeyAfter: move
				           from: aPosition
				           to: next
				           key: key.
			index = 1
				ifTrue: [
						value := 0 - (self
							          search: next
							          key: nextKey
							          depth: left - 1
							          alpha: 0 - beta
							          beta: 0 - low
							          ply: ply + 1) ]
				ifFalse: [
						| reduction |
						reduction := (isQuiet and: [ index > 4 and: [ left >= 3 and: [ isCheck not ] ] ])
							             ifTrue: [
									             index > 12
										             ifTrue: [ 2 ]
										             ifFalse: [ 1 ] ]
							             ifFalse: [ 0 ].
						value := 0 - (self
							          search: next
							          key: nextKey
							          depth: left - 1 - reduction
							          alpha: -1 - low
							          beta: 0 - low
							          ply: ply + 1).
						(reduction > 0 and: [ value > low ]) ifTrue: [
								value := 0 - (self
									          search: next
									          key: nextKey
									          depth: left - 1
									          alpha: -1 - low
									          beta: 0 - low
									          ply: ply + 1) ].
						(value > low and: [ value < beta ]) ifTrue: [
								value := 0 - (self
									          search: next
									          key: nextKey
									          depth: left - 1
									          alpha: 0 - beta
									          beta: 0 - low
									          ply: ply + 1) ] ].
			isStopped ifTrue: [ ^ 0 ].
			value > top ifTrue: [
					top := value.
					topMove := move.
					value > low ifTrue: [ low := value ].
					low >= beta ifTrue: [
							isQuiet ifTrue: [
									self
										noteQuiet: move
										in: aPosition
										depth: left
										ply: ply ].
							self
								store: fullKey
								value: top
								bound: 1
								move: move
								depth: left
								ply: ply.
							^ top ] ] ].
	self
		store: fullKey
		value: top
		bound: (top > alpha
				 ifTrue: [ 3 ]
				 ifFalse: [ 2 ])
		move: topMove
		depth: left
		ply: ply.
	^ top
]

{ #category : 'private - table' }
ChThinker >> valueOf: entry ply: ply [

	| value |
	value := (entry bitAnd: 65535) - 32768.
	value > 20000 ifTrue: [ ^ value - ply ].
	value < -20000 ifTrue: [ ^ value + ply ].
	^ value
]
