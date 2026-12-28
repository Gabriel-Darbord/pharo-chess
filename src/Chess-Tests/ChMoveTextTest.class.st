"
I test the two texts of a move: the one that people write, such as `Nf3`, and the one that engines write, such as `g1f3`. For example, I check that a text tells two knights apart with as few characters as it can.
"
Class {
	#name : 'ChMoveTextTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'asserting' }
ChMoveTextTest >> assert: aFen writes: aUciText as: aSanText [
	"Check the text that is written, and that both texts are read as the same move."

	| position move |
	position := self position: aFen.
	move := position moveFromUci: aUciText.
	self assert: (position sanOf: move) equals: aSanText.
	self assert: (position uciOf: move) equals: aUciText.
	self assert: (position moveFromSan: aSanText) equals: move
]

{ #category : 'asserting' }
ChMoveTextTest >> assertSan: aString in: aPosition fails: aProblem column: anInteger [

	self
		should: [ aPosition playAllSan: aString ]
		raise: ChNotationError
		withExceptionDo: [ :error |
			self assert: error problem equals: aProblem.
			self assert: error column equals: anInteger ]
]

{ #category : 'tests - san' }
ChMoveTextTest >> testCapture [

	self assert: '4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1' writes: 'e4d5' as: 'exd5'.
	self assert: '4k3/8/8/3p4/8/4N3/8/4K3 w - - 0 1' writes: 'e3d5' as: 'Nxd5'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testCastling [

	self assert: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1' writes: 'e1g1' as: 'O-O'.
	self assert: 'r3k2r/8/8/8/8/8/8/R3K2R b KQkq - 0 1' writes: 'e8c8' as: 'O-O-O'.
	self assert: '5k2/8/8/8/8/8/8/4K2R w K - 0 1' writes: 'e1g1' as: 'O-O+'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testCheckAndMate [

	self assert: '4k3/8/8/8/8/8/8/3RK3 w - - 0 1' writes: 'd1d8' as: 'Rd8+'.
	self assert: '4k3/8/4K3/8/8/8/8/7R w - - 0 1' writes: 'h1h8' as: 'Rh8#'.
	self assert: '6k1/5ppp/8/8/8/8/8/3RK3 w - - 0 1' writes: 'd1d8' as: 'Rd8#'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testEnPassant [

	self assert: '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1' writes: 'e5d6' as: 'exd6'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testLooseTextIsRead [
	"People leave out or add characters that change nothing."

	| position |
	position := self position: 'r3k2r/1P6/8/3p4/4P3/8/8/R3K2R w KQkq - 0 1'.
	self assert: (position moveFromSan: '0-0') equals: (position moveFromSan: 'O-O').
	self assert: (position moveFromSan: 'e4xd5!?') equals: (position moveFromSan: 'exd5').
	self assert: (position moveFromSan: 'Ra1-b1') equals: (position moveFromSan: 'Rb1').
	self assert: (position moveFromSan: 'b8Q') equals: (position moveFromSan: 'b8=Q+')
]

{ #category : 'tests - san' }
ChMoveTextTest >> testNullMove [

	| position |
	position := ChPosition initial playSan: '--'.
	self deny: position isWhiteToMove.
	self assert: (ChPosition initial sanOf: ChMove null) equals: '--'.
	self assert: (ChPosition initial moveFromUci: '0000') equals: ChMove null.
	self
		assertSan: '--'
		in: (self position: '4k3/8/8/8/8/8/8/4RK2 b - - 0 1')
		fails: 'the king is in check, so the turn cannot pass'
		column: 1
]

{ #category : 'tests - san' }
ChMoveTextTest >> testPiecesAreToldApart [

	self assert: '4k3/8/8/8/8/8/8/N3K1N1 w - - 0 1' writes: 'g1f3' as: 'Nf3'.
	self assert: '4k3/8/8/8/8/2N5/8/4K1N1 w - - 0 1' writes: 'g1e2' as: 'Nge2'.
	self assert: '4k3/8/8/6N1/8/8/8/4K1N1 w - - 0 1' writes: 'g1f3' as: 'N1f3'.
	self assert: '6k1/8/8/8/4Q2Q/8/8/K6Q w - - 0 1' writes: 'h4e1' as: 'Qh4e1'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testPinnedPieceNeedsNoDifference [
	"The knight on c3 cannot move, so Ne2 has one meaning only."

	self assert: '4k3/8/8/8/1b6/2N5/8/4K1N1 w - - 0 1' writes: 'g1e2' as: 'Ne2'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testPromotion [

	self assert: '3r3k/4P3/8/8/8/8/8/4K3 w - - 0 1' writes: 'e7d8q' as: 'exd8=Q+'.
	self assert: '7k/4P3/8/8/8/8/8/4K3 w - - 0 1' writes: 'e7e8n' as: 'e8=N'
]

{ #category : 'tests - uci' }
ChMoveTextTest >> testUciCastlingInChess960 [
	"The king goes to its rook in the text of Chess960, and to its last square in the text of standard chess."

	| position |
	position := self position: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1'.
	self assert: (position uciOf: (position moveFromSan: 'O-O')) equals: 'e1g1'.
	self assert: (position moveFromUci: 'e1h1') equals: (position moveFromSan: 'O-O').
	self assert: (position asChess960 uciOf: (position moveFromSan: 'O-O')) equals: 'e1h1'
]

{ #category : 'tests - uci' }
ChMoveTextTest >> testUciPlaysAGame [

	self assert: (ChPosition initial playAllUci: 'f2f3 e7e5 g2g4 d8h4') outcome result equals: '0-1'
]

{ #category : 'tests - san' }
ChMoveTextTest >> testWrongTextSaysWhere [

	self assertSan: 'e4 e5 Nf6' in: ChPosition initial fails: '''Nf6'' is not a legal move here' column: 7.
	self assertSan: 'e4  hello' in: ChPosition initial fails: '''hello'' is not the text of a move' column: 5.
	self assertSan: 'O-O' in: ChPosition initial fails: '''O-O'' is not a legal move here' column: 1.
	self
		assertSan: 'Ne2'
		in: (self position: '4k3/8/8/8/8/2N5/8/4K1N1 w - - 0 1')
		fails: '''Ne2'' can be the move of several pieces'
		column: 1.
	self
		assertSan: 'e8'
		in: (self position: '7k/4P3/8/8/8/8/8/4K3 w - - 0 1')
		fails: '''e8'' does not say which piece the pawn becomes'
		column: 1
]

{ #category : 'tests - uci' }
ChMoveTextTest >> testWrongUciSaysWhere [

	#( 'e2e4 e7e5 e2e5' 'e2e4 e7e5 e9e4' 'e2e4 e7e5 e2' 'e2e4 e7e5 e7e8x' 'e2e4 e7e5 Nf3' ) do: [ :text |
		self
			should: [ ChPosition initial playAllUci: text ]
			raise: ChNotationError
			withExceptionDo: [ :error | self assert: error column equals: 11 ] ]
]
