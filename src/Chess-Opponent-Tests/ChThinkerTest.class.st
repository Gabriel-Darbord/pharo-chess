"
I test that the opponent finds what it must find: mates, pieces that nobody protects, a draw in a lost position. I use few positions for each move, so I am fast.
"
Class {
	#name : 'ChThinkerTest',
	#superclass : 'TestCase',
	#category : 'Chess-Opponent-Tests',
	#package : 'Chess-Opponent-Tests'
}

{ #category : 'helpers' }
ChThinkerTest >> assertMateFrom: aFen [
	"Play against moves at random until mate."

	| thinker random position isMine |
	thinker := self thinker: 20000.
	random := Random seed: 42.
	position := ChPosition fromFen: aFen.
	isMine := true.
	[ position outcomeIfClaimed isOver ] whileFalse: [
			position := position play: (isMine
					             ifTrue: [ thinker bestMoveIn: position ]
					             ifFalse: [ position legalMoves atRandom: random ]).
			isMine := isMine not ].
	self assert: position outcome reason equals: #checkmate
]

{ #category : 'helpers' }
ChThinkerTest >> sanIn: aFen [

	| position |
	position := ChPosition fromFen: aFen.
	^ position sanOf: (self thinker bestMoveIn: position)
]

{ #category : 'tests' }
ChThinkerTest >> testALevelThatSeesNothingStillPlays [

	| level |
	level := ChLevel new
		         depth: 1;
		         oversight: 100;
		         yourself.
	self assert: (ChPosition initial isLegal: ((ChThinker level: level) bestMoveIn: ChPosition initial))
]

{ #category : 'tests' }
ChThinkerTest >> testKeysFollowTheMoves [
	"The key after a move is made from the key before it. It must be the key of the whole board."

	| thinker |
	thinker := self thinker.
	#( 'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1'
	   'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1'
	   'rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3' ) do: [ :fen |
			| position |
			position := ChPosition fromFen: fen.
			position legalMoves do: [ :move |
					| next key |
					next := position play: move.
					key := thinker
						       pieceKeyAfter: move
						       from: position
						       to: next
						       key: (thinker pieceKeyOf: position board).
					self assert: key equals: (thinker pieceKeyOf: next board).
					next legalMoves do: [ :answer |
							| last |
							last := next play: answer.
							self
								assert: (thinker
										 pieceKeyAfter: answer
										 from: next
										 to: last
										 key: key)
								equals: (thinker pieceKeyOf: last board) ] ] ]
]

{ #category : 'tests - moves' }
ChThinkerTest >> testLeavesAPieceThatIsProtected [

	self deny: (self sanIn: '4k3/2p5/3p4/8/8/8/3Q4/4K3 w - - 0 1') equals: 'Qxd6'
]

{ #category : 'tests - moves' }
ChThinkerTest >> testMateInOne [

	self assert: (self sanIn: 'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4') equals: 'Qxf7#'
]

{ #category : 'tests - endings' }
ChThinkerTest >> testMateWithAQueen [

	self assertMateFrom: '8/8/8/4k3/8/8/8/KQ6 w - - 0 1'
]

{ #category : 'tests - endings' }
ChThinkerTest >> testMateWithARook [

	self assertMateFrom: '8/8/8/4k3/8/8/8/KR6 w - - 0 1'
]

{ #category : 'tests - moves' }
ChThinkerTest >> testMateWithASacrifice [
	"The rook on h8 is given, then the queen mates."

	self assert: (self sanIn: '2rr3k/pp3pp1/1nnqbN1p/3pN3/2pP4/2P3Q1/PPB4P/R4RK1 w - - 0 1') equals: 'Qg6'
]

{ #category : 'tests' }
ChThinkerTest >> testNoLegalMove [

	self assert: (self thinker bestMoveIn: (ChPosition fromFen: 'k7/8/1Q6/8/8/8/8/K7 b - - 0 1')) isNil
]

{ #category : 'tests' }
ChThinkerTest >> testNodesAreLimited [

	| thinker |
	thinker := self thinker: 3000.
	thinker bestMoveIn: ChPosition initial.
	self assert: (thinker nodes between: 3000 and: 3200)
]

{ #category : 'tests' }
ChThinkerTest >> testOneLegalMoveNeedsNoThought [

	| thinker position |
	thinker := self thinker.
	position := ChPosition fromFen: 'k7/8/8/8/8/8/6q1/7K w - - 0 1'.
	self assert: (thinker bestMoveIn: position) equals: position legalMoves first.
	self assert: thinker nodes equals: 0
]

{ #category : 'tests - moves' }
ChThinkerTest >> testPerpetualCheckInALostPosition [
	"Black is ahead and threatens mate. White has a check for ever."

	| thinker |
	thinker := self thinker.
	thinker bestMoveIn: (ChPosition fromFen: '6k1/5p2/8/7Q/n7/p7/1rr3PP/7K w - - 0 1').
	self assert: (thinker bestValue between: -20 and: 20)
]

{ #category : 'tests - moves' }
ChThinkerTest >> testPromotes [

	self assert: (self sanIn: '8/P7/1k6/8/8/8/8/K7 w - - 0 1') equals: 'a8=Q'
]

{ #category : 'tests - moves' }
ChThinkerTest >> testPromotesToAKnightForMate [

	self assert: (self sanIn: '6br/5Ppk/6bp/8/8/8/8/K7 w - - 0 1') equals: 'f8=N#'
]

{ #category : 'tests' }
ChThinkerTest >> testSameSeedPlaysTheSame [

	self assert: (self thinker bestMoveIn: ChPosition initial) equals: (self thinker bestMoveIn: ChPosition initial)
]

{ #category : 'tests - moves' }
ChThinkerTest >> testStopsAMate [
	"White threatens mate on the back rank."

	| next |
	next := ChPosition fromFen: '6k1/5ppp/8/8/8/8/r4PPP/3R2K1 b - - 0 1'.
	next := next play: (self thinker bestMoveIn: next).
	next legalMoves do: [ :answer | self deny: (next play: answer) isCheckmate ]
]

{ #category : 'tests' }
ChThinkerTest >> testStopsWhenTheBlockAnswersFalse [

	| thinker move |
	thinker := self thinker: 100000000.
	move := thinker bestMoveIn: ChPosition initial while: [ thinker nodes < 5000 ].
	self assert: (ChPosition initial isLegal: move).
	self assert: thinker nodes < 10000
]

{ #category : 'tests' }
ChThinkerTest >> testTableKeepsAnEntry [

	| thinker move entry |
	thinker := self thinker.
	move := ChMove from: 'h7' to: 'h8' promotion: #queen.
	thinker
		store: 123456789
		value: -29990
		bound: 3
		move: move
		depth: 7
		ply: 4.
	entry := thinker entryAt: 123456789.
	self assert: (thinker valueOf: entry ply: 4) equals: -29990.
	self assert: (thinker valueOf: entry ply: 6) equals: -29988.
	self assert: (thinker boundOf: entry) equals: 3.
	self assert: (thinker depthOf: entry) equals: 7.
	self assert: (thinker moveCodeOf: entry) equals: move hash.
	self assert: (thinker entryAt: 123456789 + 131072) equals: 0
]

{ #category : 'tests - moves' }
ChThinkerTest >> testTakesAPieceThatNobodyProtects [

	self assert: (self sanIn: '4k3/8/8/3q4/8/4N3/8/4K3 w - - 0 1') equals: 'Nxd5'
]

{ #category : 'helpers' }
ChThinkerTest >> thinker [

	^ self thinker: 50000
]

{ #category : 'helpers' }
ChThinkerTest >> thinker: nodes [

	^ ChThinker
		  level: (ChLevel new
				   nodes: nodes;
				   yourself)
		  random: (Random seed: 42)
]
