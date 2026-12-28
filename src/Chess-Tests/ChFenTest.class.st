Class {
	#name : 'ChFenTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChFenTest >> assertFailure: aFen column: column problem: aString [

	[
		self position: aFen.
		self fail: 'No error for ' , aFen ]
		on: ChNotationError
		do: [ :error |
				self assert: error problem equals: aString.
				self assert: error column equals: column.
				self assert: error line isNil ]
]

{ #category : 'tests' }
ChFenTest >> assertFen: aFen [

	self assert: (self position: aFen) fen equals: aFen
]

{ #category : 'tests' }
ChFenTest >> testCastlingOfAKingThatHasMoved [

	self assertFailure: '4k3/8/8/8/8/8/4K2R/8 w K - 0 1' column: 18 problem: 'castling is not possible with this rook'.
	self assertFailure: '4k3/8/8/8/8/8/8/8 w K - 0 1' column: 21 problem: '''K'' has no rook to castle with'
]

{ #category : 'tests' }
ChFenTest >> testChess960Castling [
	"KQkq means the outermost rook. A rook inside is named by its file."

	self
		assert: (self position: 'bqnb1rkr/pppppppp/8/8/8/8/PPPPPPPP/BQNB1RKR w HFhf - 0 1') fen
		equals: 'bqnb1rkr/pppppppp/8/8/8/8/PPPPPPPP/BQNB1RKR w KQkq - 0 1'.
	self assertFen: '1r2k1r1/8/8/8/8/8/8/RR2K1RR w GBkq - 0 1'
]

{ #category : 'tests' }
ChFenTest >> testChess960Numbers [

	| fens |
	self assert: (ChPosition chess960: 518) equals: ChPosition initial.
	self assert: (ChPosition chess960: 0) fen equals: 'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KQkq - 0 1'.
	self assert: (ChPosition chess960: 959) fen equals: 'rkrnnqbb/pppppppp/8/8/8/8/PPPPPPPP/RKRNNQBB w KQkq - 0 1'.
	fens := (0 to: 959) collect: [ :number | (ChPosition chess960: number) fen ] as: Set.
	self assert: fens size equals: 960.
	self should: [ ChPosition chess960: 960 ] raise: SubscriptOutOfBounds
]

{ #category : 'tests' }
ChFenTest >> testEnPassantOnlyWhenLegal [

	| position |
	position := self play: 'e2e4' from: ChPosition initial.
	self assert: position fen equals: 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'.
	self assertFen: 'rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3'.
	"The pawn on e5 is pinned."
	self assert: (self position: '4r1k1/8/8/3pP3/8/8/8/4K3 w - d6 0 1') fen equals: '4r1k1/8/8/3pP3/8/8/8/4K3 w - - 0 1'
]

{ #category : 'tests' }
ChFenTest >> testErrorsInTheBoard [

	self assertFailure: 'rnbqkbnr/ppppxppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1' column: 14 problem: '''x'' is not a piece'.
	self assertFailure: '4k3/8/8/7/8/8/8/4K3 w - - 0 1' column: 10 problem: 'the rank has less than 8 squares'.
	self assertFailure: '4k3/8/8/p8/8/8/8/4K3 w - - 0 1' column: 10 problem: 'the rank has more than 8 squares'.
	self assertFailure: '4k3/8/8/8/8/8/4K3 w - - 0 1' column: 18 problem: 'the board has less than 8 ranks'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K3/8 w - - 0 1' column: 20 problem: 'the board has more than 8 ranks'
]

{ #category : 'tests' }
ChFenTest >> testErrorsInTheOtherFields [

	self assertFailure: '' column: 1 problem: 'a FEN has at least 4 fields'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K3 w - - 0 1 x' column: 31 problem: 'a FEN has at most 6 fields'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K3 x - - 0 1' column: 21 problem: '''x'' is not a side to move, w or b'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K2R w Kz - 0 1' column: 25 problem: '''z'' has no rook to castle with'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K2R w KH - 0 1' column: 25 problem: '''H'' gives the same castling twice'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K2R w Q - 0 1' column: 24 problem: '''Q'' has no rook to castle with'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K3 w - e9 0 1' column: 25 problem: '''e9'' is not a square'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K3 w - - 0 -1' column: 29 problem: '''-1'' is not a number'
]

{ #category : 'tests' }
ChFenTest >> testImpossiblePositions [

	self assertFailure: '8/8/8/8/8/8/8/4K3 w - - 0 1' column: 1 problem: 'Black has no king'.
	self assertFailure: '4k3/8/8/8/8/8/8/4K1K1 w - - 0 1' column: 20 problem: 'White has more than one king'.
	self assertFailure: '4k2P/8/8/8/8/8/8/4K3 w - - 0 1' column: 4 problem: 'a pawn cannot be on this rank'.
	self
		assertFailure: '4k3/8/8/8/8/8/8/4K3 w - e6 0 1'
		column: 25
		problem: 'no pawn has just moved two squares over the square of en passant'.
	self assertFailure: '4k3/8/8/8/8/8/4R3/4K3 w - - 0 1' column: 2 problem: 'the side to move can capture the king'
]

{ #category : 'tests' }
ChFenTest >> testInitial [

	self assert: ChPosition initial fen equals: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'.
	self assert: ChPosition initial equals: (self position: ChPosition initial fen)
]

{ #category : 'tests' }
ChFenTest >> testMessageOfAnError [

	self
		should: [ self position: '8/8/8/8/8/8/8/K6x w - - 0 1' ]
		raise: ChNotationError
		whoseDescriptionIncludes: 'column 17: ''x'' is not a piece'
		description: 'The message gives the place'
]

{ #category : 'tests' }
ChFenTest >> testMissingCounters [

	self assert: (self position: '4k3/8/8/8/8/8/8/4K3 b - -') fen equals: '4k3/8/8/8/8/8/8/4K3 b - - 0 1'
]

{ #category : 'tests' }
ChFenTest >> testReadAndWrite [

	self assertFen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'.
	self assertFen: 'r3k2r/8/8/8/8/8/8/R3K2R b Kq - 12 34'.
	self assertFen: '4k3/8/8/8/8/8/8/4K3 w - - 0 1'
]
