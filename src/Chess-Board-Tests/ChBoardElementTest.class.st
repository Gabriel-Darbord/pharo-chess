"
I play on the board with simulated events of the mouse, in a space without a window.
"
Class {
	#name : 'ChBoardElementTest',
	#superclass : 'TestCase',
	#instVars : [
		'space',
		'board'
	],
	#category : 'Chess-Board-Tests',
	#package : 'Chess-Board-Tests'
}

{ #category : 'helpers' }
ChBoardElementTest >> assertLast: aSan [

	self assert: board chessPosition lastMove isNotNil.
	self assert: (board chessPosition previous sanOf: board chessPosition lastMove) equals: aSan
]

{ #category : 'helpers' }
ChBoardElementTest >> assertTargets: names [

	self assertCollection: (board targets collect: [ :square | ChSquares nameOf: square ]) hasSameElements: names substrings
]

{ #category : 'helpers' }
ChBoardElementTest >> click: names [
	"Click these squares, such as 'e2 e4'."

	names substrings do: [ :name | board eventSimulator clickAt: (self pointOf: name) ]
]

{ #category : 'helpers' }
ChBoardElementTest >> drag: from to: to [

	board eventSimulator
		mouseDownAt: (self pointOf: from);
		mouseMoveAt: (self pointOf: from) + (self pointOf: to) / 2;
		mouseMoveAt: (self pointOf: to);
		mouseUpAt: (self pointOf: to)
]

{ #category : 'helpers' }
ChBoardElementTest >> pointOf: aName [

	^ board pointOfSquare: (ChSquares named: aName)
]

{ #category : 'running' }
ChBoardElementTest >> setUp [

	super setUp.
	board := ChBoardElement new.
	space := BlSpace new.
	space host: BlHeadlessHost default.
	space extent: 500 @ 420.
	space root addChild: board.
	space
		show;
		settle
]

{ #category : 'helpers' }
ChBoardElementTest >> show: aFen [

	space deferAndSettle: [ board chessPosition: (ChPosition fromFen: aFen) ]
]

{ #category : 'running' }
ChBoardElementTest >> tearDown [

	space
		close;
		settle.
	super tearDown
]

{ #category : 'tests' }
ChBoardElementTest >> testCastling [

	self show: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1'.
	self click: 'e1'.
	self assertTargets: 'd1 d2 e2 f2 f1 g1 c1'.
	self click: 'g1'.
	self assertLast: 'O-O'.
	self drag: 'e8' to: 'a8'.
	self assertLast: 'O-O-O'
]

{ #category : 'tests' }
ChBoardElementTest >> testChess960Castling [
	"The king on f1 can go to g1, so only the rook tells that White castles."

	self show: '4k3/8/8/8/8/8/8/5K1R w H - 0 1'.
	self click: 'f1 g1'.
	self assertLast: 'Kg1'.
	self show: '4k3/8/8/8/8/8/8/5K1R w H - 0 1'.
	self click: 'f1 h1'.
	self assertLast: 'O-O'
]

{ #category : 'tests' }
ChBoardElementTest >> testDrag [

	self drag: 'e2' to: 'e4'.
	self assertLast: 'e4'.
	self drag: 'c7' to: 'c5'.
	self assertLast: 'c5'
]

{ #category : 'tests' }
ChBoardElementTest >> testDropOnTheSameSquareKeepsThePieceSelected [

	| point |
	point := self pointOf: 'e2'.
	board eventSimulator
		mouseDownAt: point;
		mouseMoveAt: point + 15;
		mouseUpAt: point + 15.
	self assertTargets: 'e3 e4'.
	self click: 'e4'.
	self assertLast: 'e4'
]

{ #category : 'tests' }
ChBoardElementTest >> testDropOutsideTheBoard [

	board eventSimulator
		mouseDownAt: (self pointOf: 'e2');
		mouseMoveAt: 5 @ 5;
		mouseUpAt: 5 @ 5.
	self assert: board chessPosition equals: ChPosition initial.
	self drag: 'e2' to: 'e4'.
	self assertLast: 'e4'
]

{ #category : 'tests' }
ChBoardElementTest >> testEnPassant [

	self show: 'rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3'.
	self click: 'e5'.
	self assertTargets: 'e6 f6'.
	self drag: 'e5' to: 'f6'.
	self assertLast: 'exf6'.
	self assert: (board chessPosition pieceAt: (ChSquares named: 'f5')) isNil
]

{ #category : 'tests' }
ChBoardElementTest >> testIllegalMove [

	self drag: 'e2' to: 'e5'.
	self assert: board chessPosition equals: ChPosition initial.
	self assert: board selectedSquare isNil.
	self click: 'e2 e5'.
	self assert: board chessPosition equals: ChPosition initial.
	self click: 'e7 e5'.
	self assert: board chessPosition equals: ChPosition initial
]

{ #category : 'tests' }
ChBoardElementTest >> testMovableColors [

	space deferAndSettle: [ board movableColors: #( #black ) ].
	self click: 'e2 e4'.
	self assert: board chessPosition equals: ChPosition initial.
	self show: 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'.
	self click: 'e7 e5'.
	self assertLast: 'e5'
]

{ #category : 'tests' }
ChBoardElementTest >> testPositionEndsADrag [

	board eventSimulator
		mouseDownAt: (self pointOf: 'e2');
		mouseMoveAt: (self pointOf: 'e3').
	self show: '4k3/8/8/8/8/8/8/4K3 w - - 0 1'.
	board eventSimulator
		mouseMoveAt: (self pointOf: 'e4');
		mouseUpAt: (self pointOf: 'e4').
	self assert: board chessPosition lastMove isNil.
	self assert: board selectedSquare isNil
]

{ #category : 'tests' }
ChBoardElementTest >> testPromotion [

	self show: '1n2k3/P7/8/8/8/8/8/4K3 w - - 0 1'.
	self drag: 'a7' to: 'b8'.
	self assert: board choices size equals: 4.
	self assert: board chessPosition lastMove isNil.
	self click: 'b7'.
	self assertLast: 'axb8=R+'
]

{ #category : 'tests' }
ChBoardElementTest >> testPromotionIsCancelled [

	self show: '4k3/P7/8/8/8/8/8/4K3 w - - 0 1'.
	self click: 'a7 a8'.
	self assert: board choices size equals: 4.
	self click: 'e4'.
	self assertEmpty: board choices.
	self assert: board chessPosition lastMove isNil
]

{ #category : 'tests' }
ChBoardElementTest >> testPromotionOfBlackOnATurnedBoard [

	space deferAndSettle: [ board turnAround ].
	self show: '4k3/8/8/8/8/8/p7/4K3 b - - 0 1'.
	self click: 'a2 a1 a4'.
	self assertLast: 'a1=N'
]

{ #category : 'tests' }
ChBoardElementTest >> testSecondaryButtonCancels [

	self click: 'e2'.
	board eventSimulator clickButton: BlMouseButton secondary at: (self pointOf: 'e4').
	self assert: board selectedSquare isNil.
	self assert: board chessPosition equals: ChPosition initial
]

{ #category : 'tests' }
ChBoardElementTest >> testSelectAnotherPiece [

	self click: 'e2 d2'.
	self assertTargets: 'd3 d4'.
	self click: 'd2'.
	self assertTargets: ''
]

{ #category : 'tests' }
ChBoardElementTest >> testSizeFollowsTheSpace [

	self assert: (self pointOf: 'b1') x - (self pointOf: 'a1') x equals: 420 // 8.
	space extent: 900 @ 803.
	space settle.
	self assert: (self pointOf: 'b1') x - (self pointOf: 'a1') x equals: 100.
	self click: 'e2 e4'.
	self assertLast: 'e4'
]

{ #category : 'tests' }
ChBoardElementTest >> testTurnAround [

	| before |
	before := self pointOf: 'a1'.
	space deferAndSettle: [ board turnAround ].
	self deny: board isWhiteBelow.
	self assert: (self pointOf: 'h8') equals: before.
	self click: 'e2 e4'.
	self assertLast: 'e4'
]

{ #category : 'tests' }
ChBoardElementTest >> testTwoClicks [

	self click: 'g1'.
	self assertTargets: 'f3 h3'.
	self click: 'f3'.
	self assertLast: 'Nf3'.
	self assert: board selectedSquare isNil.
	self assertTargets: ''
]

{ #category : 'tests' }
ChBoardElementTest >> testWhenMoved [
	"With a block, the board waits for the next position."

	| moves |
	moves := OrderedCollection new.
	board whenMoved: [ :move | moves add: move uci ].
	self click: 'e2 e4'.
	self assert: board chessPosition equals: ChPosition initial.
	self assert: moves asArray equals: #( 'e2e4' )
]
