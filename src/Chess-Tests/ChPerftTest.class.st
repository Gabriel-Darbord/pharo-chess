Class {
	#name : 'ChPerftTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChPerftTest >> assertPerftOf: aFen equals: counts [

	| position |
	position := self position: aFen.
	self assert: ((1 to: counts size) collect: [ :depth | position perft: depth ]) equals: counts
]

{ #category : 'tests' }
ChPerftTest >> testChess960 [
	"The first positions of the published counts for Chess960, see docs/conformance.md for all of them."

	self assertPerftOf: 'bqnb1rkr/pp3ppp/3ppn2/2p5/5P2/P2P4/NPP1P1PP/BQ1BNRKR w HFhf - 2 9' equals: #( 21 528 12189 326672 ).
	self assertPerftOf: '2nnrbkr/p1qppppp/8/1ppb4/6PP/3PP3/PPP2P2/BQNNRBKR w HEhe - 1 9' equals: #( 21 807 18002 667366 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition1 [
	"The starting position."

	self assertPerftOf: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1' equals: #( 20 400 8902 197281 4865609 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition2 [

	self assertPerftOf: 'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1' equals: #( 48 2039 97862 4085603 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition3 [

	self assertPerftOf: '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1' equals: #( 14 191 2812 43238 674624 11030083 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition4 [

	self assertPerftOf: 'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1' equals: #( 6 264 9467 422333 15833292 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition4Mirrored [

	self assertPerftOf: 'r2q1rk1/pP1p2pp/Q4n2/bbp1p3/Np6/1B3NBn/pPPP1PPP/R3K2R b KQ - 0 1' equals: #( 6 264 9467 422333 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition5 [

	self assertPerftOf: 'rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8' equals: #( 44 1486 62379 2103487 )
]

{ #category : 'tests' }
ChPerftTest >> testPosition6 [

	self assertPerftOf: 'r4rk1/1pp1qppp/p1np1n2/2b1p1B1/2B1P1b1/P1NP1N2/1PP1QPPP/R4RK1 w - - 0 10' equals: #( 46 2079 89890 3894594 )
]
