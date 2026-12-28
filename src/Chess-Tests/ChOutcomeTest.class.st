Class {
	#name : 'ChOutcomeTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChOutcomeTest >> assertReason: aSymbol of: aPosition [

	self assert: aPosition outcome reason equals: aSymbol
]

{ #category : 'tests' }
ChOutcomeTest >> testCheckmate [

	| position outcome |
	position := self play: 'f2f3 e7e5 g2g4 d8h4' from: ChPosition initial.
	self assert: position isCheckmate.
	self deny: position isStalemate.
	outcome := position outcome.
	self assert: outcome isOver.
	self deny: outcome isDraw.
	self assert: outcome reason equals: #checkmate.
	self assert: outcome winner equals: #black.
	self assert: outcome result equals: '0-1'
]

{ #category : 'tests' }
ChOutcomeTest >> testFiftyMoves [

	| position |
	position := self position: '4k3/8/8/8/8/8/8/R3K3 w - - 98 80'.
	self deny: position canClaimFiftyMoves.
	position := self play: 'a1a2' from: position.
	self assert: position canClaimFiftyMoves.
	self assertReason: #ongoing of: position.
	position := self play: 'e8e7' from: position.
	self assert: position outcomeIfClaimed reason equals: #fiftyMoves.
	self assert: position outcomeIfClaimed isDraw
]

{ #category : 'tests' }
ChOutcomeTest >> testFiftyMovesNeedsAMoveWithoutCaptureOrPawn [
	"White has only one move, a capture."

	| position |
	position := self position: '7k/8/8/8/8/8/1q6/K7 w - - 99 80'.
	self assert: (position legalMoves collect: [ :move | move uci ]) equals: #( 'a1b2' ).
	self deny: position canClaimFiftyMoves
]

{ #category : 'tests' }
ChOutcomeTest >> testFivefoldRepetition [

	| position |
	position := ChPosition initial.
	4 timesRepeat: [ position := self play: 'g1f3 g8f6 f3g1 f6g8' from: position ].
	self assertReason: #fivefoldRepetition of: position.
	self assert: position isOver.
	self deny: position previous isOver
]

{ #category : 'tests' }
ChOutcomeTest >> testInsufficientMaterial [

	#( '4k3/8/8/8/8/8/8/4K3 w - - 0 1' '4k3/8/8/8/8/8/8/4KN2 w - - 0 1' '4kb2/8/8/8/8/8/8/4K3 w - - 0 1'
	   '4kb2/8/8/8/8/8/8/2B1K3 w - - 0 1' '1b2kb2/b7/8/8/8/8/8/2B1K3 w - - 0 1' ) do: [ :fen |
		self assertReason: #insufficientMaterial of: (self position: fen) ]
]

{ #category : 'tests' }
ChOutcomeTest >> testMateGoesBeforeTheMoveCounters [

	| position |
	position := self position: 'R5k1/5ppp/8/8/8/8/8/4K3 b - - 150 90'.
	self assertReason: #checkmate of: position.
	self assert: position outcome result equals: '1-0'.
	self deny: position canClaimDraw
]

{ #category : 'tests' }
ChOutcomeTest >> testOngoing [

	| outcome |
	outcome := ChPosition initial outcome.
	self deny: outcome isOver.
	self deny: outcome isDraw.
	self assert: outcome winner isNil.
	self assert: outcome result equals: '*'.
	self assert: ChPosition initial outcomeIfClaimed reason equals: #ongoing
]

{ #category : 'tests' }
ChOutcomeTest >> testRepetition [

	| position |
	position := self play: 'g1f3 g8f6 f3g1 f6g8' from: ChPosition initial.
	self assert: position repetitions equals: 2.
	self deny: position canClaimThreefoldRepetition.
	position := self play: 'g1f3 g8f6 f3g1' from: position.
	self assert: position repetitions equals: 2.
	self assert: position canClaimThreefoldRepetition.
	position := self play: 'f6g8' from: position.
	self assert: position repetitions equals: 3.
	self assertReason: #ongoing of: position.
	self assert: position outcomeIfClaimed reason equals: #threefoldRepetition
]

{ #category : 'tests' }
ChOutcomeTest >> testRepetitionNeedsTheSameCastling [

	| position |
	position := self play: 'e1e2 e8e7 e2e1 e7e8' from: (self position: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1').
	self assert: position repetitions equals: 1.
	position := self play: 'e1e2 e8e7 e2e1 e7e8' from: position.
	self assert: position repetitions equals: 2
]

{ #category : 'tests' }
ChOutcomeTest >> testRepetitionNeedsTheSameEnPassant [

	| position |
	"Black can capture on d3 the first time only."
	position := self play: 'd2d4 g8f6 g1f3 f6g8 f3g1' from: (self position: '4k1n1/8/8/8/4p3/8/3P4/4K1N1 w - - 0 1').
	self assert: position repetitions equals: 1.
	"No pawn can capture on d3, so nothing is lost."
	position := self play: 'd2d4 g8f6 g1f3 f6g8 f3g1' from: (self position: '4k1n1/8/8/8/8/8/3P4/4K1N1 w - - 0 1').
	self assert: position repetitions equals: 2
]

{ #category : 'tests' }
ChOutcomeTest >> testSeventyFiveMoves [

	| position |
	position := self position: '4k3/8/8/8/8/8/8/R3K3 w - - 149 90'.
	self assertReason: #ongoing of: position.
	self assertReason: #seventyFiveMoves of: (self play: 'a1a2' from: position)
]

{ #category : 'tests' }
ChOutcomeTest >> testStalemate [

	| position |
	position := self position: '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'.
	self assert: position isStalemate.
	self deny: position isCheckmate.
	self assert: position outcome isDraw.
	self assertReason: #stalemate of: position.
	self assert: position outcome result equals: '1/2-1/2'
]

{ #category : 'tests' }
ChOutcomeTest >> testSufficientMaterial [

	#( '4k3/8/8/8/8/8/8/4KNN1 w - - 0 1' '4kn2/8/8/8/8/8/8/4KN2 w - - 0 1' '4kb2/8/8/8/8/8/8/4KB2 w - - 0 1'
	   '4kb2/8/8/8/8/8/8/4KN2 w - - 0 1' '4k3/8/8/8/8/8/4P3/4K3 w - - 0 1' '4k3/8/8/8/8/8/8/R3K3 w - - 0 1' ) do: [ :fen |
		self assertReason: #ongoing of: (self position: fen) ]
]
