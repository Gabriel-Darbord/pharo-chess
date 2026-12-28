Class {
	#name : 'ChRulesTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChRulesTest >> movesFrom: aSquareName in: aPosition [

	| square |
	square := ChSquares named: aSquareName.
	^ (aPosition legalMoves select: [ :move | move from = square ] thenCollect: [ :move | move uci allButFirst: 2 ]) sorted asArray
]

{ #category : 'tests' }
ChRulesTest >> testAttackedSquares [

	| position |
	position := ChPosition initial.
	self assert: (position is: 'f3' attackedBy: #white).
	self deny: (position is: 'f3' attackedBy: #black).
	self assert: (position is: 'f6' attackedBy: #black)
]

{ #category : 'tests' }
ChRulesTest >> testBoardMustBePossible [

	self should: [ ChPosition board: (ByteArray new: 64) isWhiteToMove: true ] raise: ChInvalidPosition.
	self
		should: [
				ChPosition
					board: ChPosition initial board
					isWhiteToMove: true
					castlingRooks: #[ 1 0 0 0 ]
					enPassantSquare: 0
					halfmoveClock: 0
					fullmoveNumber: 1 ]
		raise: ChInvalidPosition
]

{ #category : 'tests' }
ChRulesTest >> testCaptures [
	"The generator can answer the captures alone, which is faster. They must be those among all the moves."

	#( 'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1'
	   'rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3'
	   'r2q1rk1/pP1p2pp/Q4n2/bbp1p3/Np6/1B3NBn/pPPP1PPP/R3K2R b KQ - 0 1'
	   '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1' ) do: [ :fen |
			(ChPosition fromFen: fen) legalMoves do: [ :move |
					| position |
					position := (ChPosition fromFen: fen) play: move.
					self
						assertCollection: (ChMoveGenerator on: position) captures
						hasSameElements: (position legalMoves select: [ :each | position isCapture: each ]) ] ]
]

{ #category : 'tests' }
ChRulesTest >> testCastling [

	| position |
	position := self position: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 5 1'.
	self assert: (self play: 'e1h1' from: position) fen equals: 'r3k2r/8/8/8/8/8/8/R4RK1 b kq - 6 1'.
	self assert: (self play: 'e1a1' from: position) fen equals: 'r3k2r/8/8/8/8/8/8/2KR3R b kq - 6 1'.
	self assert: (self play: 'e1h1 e8a8' from: position) fen equals: '2kr3r/8/8/8/8/8/8/R4RK1 w - - 7 2'.
	self assert: (position isCastling: (ChMove from: 'e1' to: 'h1')).
	self deny: (position isCapture: (ChMove from: 'e1' to: 'h1')).
	self deny: (position isCastling: (ChMove from: 'h1' to: 'h8'))
]

{ #category : 'tests' }
ChRulesTest >> testCastlingIsLost [

	| position |
	position := self position: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1'.
	self assert: (self play: 'e1e2 e8e7 e2e1' from: position) fen equals: 'r6r/4k3/8/8/8/8/8/R3K2R b - - 3 2'.
	self assert: (self play: 'a1a2 a8b8' from: position) fen equals: '1r2k2r/8/8/8/8/8/R7/4K2R w Kk - 2 2'.
	self assert: (self play: 'h1h8' from: position) fen equals: 'r3k2R/8/8/8/8/8/8/R3K3 b Qq - 0 1'
]

{ #category : 'tests' }
ChRulesTest >> testCastlingThroughAnAttack [

	self assert: (self movesFrom: 'e1' in: (self position: '4kr2/8/8/8/8/8/8/R3K2R w KQ - 0 1')) equals: #( 'a1' 'd1' 'd2' 'e2' ).
	self
		assert: (self movesFrom: 'e1' in: (self position: '1r2k3/8/8/8/8/8/8/R3K3 w Q - 0 1'))
		equals: #( 'a1' 'd1' 'd2' 'e2' 'f1' 'f2' ).
	self assert: (self movesFrom: 'e1' in: (self position: '4r1k1/8/8/8/8/8/8/R3K2R w KQ - 0 1')) equals: #( 'd1' 'd2' 'f1' 'f2' )
]

{ #category : 'tests' }
ChRulesTest >> testChess960Castling [

	| position |
	position := self position: '4k3/8/8/8/8/8/8/5KRR w G - 0 1'.
	self assert: position isChess960.
	self assert: (self play: 'f1g1' from: position) fen equals: '4k3/8/8/8/8/8/8/5RKR b - - 1 1'.
	self deny: ChPosition initial isChess960.
	self assert: (ChPosition chess960: 518) isChess960.
	self assert: (self play: 'e2e4' from: (ChPosition chess960: 518)) isChess960
]

{ #category : 'tests' }
ChRulesTest >> testChess960CastlingUncoversTheKing [
	"The rook that castles leaves the king open to the queen on a1."

	self assert: (self movesFrom: 'c1' in: (self position: '4k3/8/8/8/8/8/2PP4/qRK5 w B - 0 1')) equals: #( 'd1' )
]

{ #category : 'tests' }
ChRulesTest >> testCounters [

	| position |
	position := self play: 'g1f3 g8f6 f3g1' from: ChPosition initial.
	self assert: position halfmoveClock equals: 3.
	self assert: position fullmoveNumber equals: 2.
	self assert: position sideToMove equals: #black.
	position := self play: 'e7e5' from: position.
	self assert: position halfmoveClock equals: 0.
	self assert: position fullmoveNumber equals: 3.
	self assert: position isWhiteToMove
]

{ #category : 'tests - ends of the game' }
ChRulesTest >> testDescriptionOfAnOutcome [

	self assert: (ChPosition initial playAllSan: 'f3 e5 g4 Qh4') outcome description equals: 'Black wins by checkmate'.
	self assert: (ChOutcome resignationOf: #black) description equals: 'White wins by resignation'.
	self assert: (ChOutcome resignationOf: #white) result equals: '0-1'.
	self assert: (ChOutcome drawBy: #stalemate) description equals: 'Draw: stalemate'.
	self assert: ChPosition initial outcome description equals: 'The game is not over'
]

{ #category : 'tests' }
ChRulesTest >> testDoubleCheck [

	| position |
	position := self position: '4r1k1/8/8/8/8/3n4/3P1P2/3QK3 w - - 0 1'.
	self assert: position isCheck.
	self assert: (position legalMoves collect: [ :move | move uci ]) equals: #( 'e1f1' )
]

{ #category : 'tests' }
ChRulesTest >> testEnPassant [

	| position capture |
	position := self play: 'e2e4 a7a6 e4e5 d7d5' from: ChPosition initial.
	capture := ChMove from: 'e5' to: 'd6'.
	self assert: (position isEnPassant: capture).
	self assert: (position isCapture: capture).
	self assert: (position play: capture) fen equals: 'rnbqkbnr/1pp1pppp/p2P4/8/8/8/PPPP1PPP/RNBQKBNR b KQkq - 0 3'.
	self deny: ((self play: 'h2h3 h7h6' from: position) isLegal: capture)
]

{ #category : 'tests' }
ChRulesTest >> testEnPassantStopsCheck [

	self assert: (self movesFrom: 'e4' in: (self position: '8/8/8/2k5/3Pp3/8/8/4K3 b - d3 0 1')) equals: #( 'd3' )
]

{ #category : 'tests' }
ChRulesTest >> testEnPassantUncoversTheKing [

	self assert: (self movesFrom: 'b5' in: (self position: '8/8/8/KPp4r/8/8/8/6k1 w - c6 0 1')) equals: #( 'b6' )
]

{ #category : 'tests' }
ChRulesTest >> testIllegalMove [

	| position move |
	position := ChPosition initial.
	move := ChMove from: 'e2' to: 'e5'.
	self deny: (position isLegal: move).
	[
		position play: move.
		self fail ]
		on: ChIllegalMove
		do: [ :error |
				self assert: error move equals: move.
				self assert: error position identicalTo: position.
				self assert: error messageText equals: 'e2e5 is not legal' ]
]

{ #category : 'tests' }
ChRulesTest >> testNullMove [

	| position |
	position := ChPosition initial.
	self deny: (position isLegal: ChMove null).
	self deny: (position isCapture: ChMove null).
	self assert: (position playUnchecked: ChMove null) fen equals: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 1 1'
]

{ #category : 'tests' }
ChRulesTest >> testPinnedPieces [

	| position |
	position := self position: '4r1k1/8/8/8/7b/4R3/5P2/4K3 w - - 0 1'.
	self assert: (self movesFrom: 'e3' in: position) equals: #( 'e2' 'e4' 'e5' 'e6' 'e7' 'e8' ).
	self assertEmpty: (self movesFrom: 'f2' in: position).
	position := self position: '4r1k1/8/8/8/8/6b1/5P2/4K3 w - - 0 1'.
	self assertEmpty: (self movesFrom: 'f2' in: position)
]

{ #category : 'tests' }
ChRulesTest >> testPlayingDoesNotChangeThePosition [

	| position next |
	position := ChPosition initial.
	next := self play: 'e2e4 e7e5' from: position.
	self assert: position equals: ChPosition initial.
	self assert: next previous previous identicalTo: position.
	self assert: next first identicalTo: position.
	self assert: next lastMove equals: (ChMove from: 'e7' to: 'e5').
	self assert: (next moves collect: [ :move | move uci ]) asArray equals: #( 'e2e4' 'e7e5' ).
	self assertEmpty: position moves
]

{ #category : 'tests' }
ChRulesTest >> testPromotion [

	| position |
	position := self position: '1n2k3/P7/8/8/8/8/8/4K3 w - - 0 1'.
	self assert: (self movesFrom: 'a7' in: position) equals: #( 'a8b' 'a8n' 'a8q' 'a8r' 'b8b' 'b8n' 'b8q' 'b8r' ).
	self assert: (position play: (ChMove from: 'a7' to: 'b8' promotion: #knight)) fen equals: '1N2k3/8/8/8/8/8/8/4K3 b - - 0 1'
]
