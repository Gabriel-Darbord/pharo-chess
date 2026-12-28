"
I look at the pixels of the pictures of a board.
"
Class {
	#name : 'ChBoardDrawingTest',
	#superclass : 'TestCase',
	#category : 'Chess-Board-Tests',
	#package : 'Chess-Board-Tests'
}

{ #category : 'helpers' }
ChBoardDrawingTest >> assert: aColor isNear: anotherColor [

	self assert: (aColor diff: anotherColor) < 0.03
]

{ #category : 'helpers' }
ChBoardDrawingTest >> cornerColorOf: aName in: aDrawing [
	"The corner of a square shows its colour, since no piece covers it."

	^ aDrawing asForm colorAt: (aDrawing originOf: (ChSquares named: aName)) + 2
]

{ #category : 'helpers' }
ChBoardDrawingTest >> drawing: aFen [

	^ (ChBoardDrawing on: (ChPosition fromFen: aFen))
		  size: 400;
		  showsCoordinates: false;
		  yourself
]

{ #category : 'tests' }
ChBoardDrawingTest >> testColorsOfTheSquares [

	| drawing |
	drawing := self drawing: '4k3/8/8/8/8/8/8/4K3 w - - 0 1'.
	self assert: drawing asForm extent equals: 400 @ 400.
	self assert: (self cornerColorOf: 'a1' in: drawing) isNear: drawing darkColor.
	self assert: (self cornerColorOf: 'h1' in: drawing) isNear: drawing lightColor.
	self assert: (self cornerColorOf: 'h8' in: drawing) isNear: drawing darkColor
]

{ #category : 'tests' }
ChBoardDrawingTest >> testCoordinates [

	| drawing plain |
	drawing := self drawing: '4k3/8/8/8/8/8/8/4K3 w - - 0 1'.
	plain := drawing asForm.
	drawing showsCoordinates: true.
	self deny: drawing asForm bits equals: plain bits
]

{ #category : 'tests' }
ChBoardDrawingTest >> testEveryPieceHasAPicture [
	"The middle of a drawn piece has the colour of the piece."

	ChPiece all do: [ :piece |
			| canvas form pixels |
			canvas := AeCanvas extent: 90 @ 90.
			(ChPieceDrawing of: piece) drawOn: canvas privateAeCairoContext size: 90.
			form := canvas asForm.
			pixels := OrderedCollection new.
			0 to: 89 do: [ :x | 0 to: 89 do: [ :y | pixels add: (form colorAt: x @ y) ] ].
			self assert: (pixels first: 90) asSet asArray equals: { Color transparent }.
			self assert: (pixels occurrencesOf: (piece isWhite
						  ifTrue: [ Color white ]
						  ifFalse: [ Color black ])) > 800 ]
]

{ #category : 'tests' }
ChBoardDrawingTest >> testMarks [

	| drawing plain |
	drawing := self drawing: '4k3/8/8/8/8/8/8/R3K3 w Q - 0 1'.
	plain := self cornerColorOf: 'e8' in: drawing.
	drawing position: (drawing position playSan: 'Ra8').
	self deny: (self cornerColorOf: 'a1' in: drawing) equals: drawing darkColor.
	self deny: (self cornerColorOf: 'a8' in: drawing) equals: drawing lightColor.
	self deny: (self cornerColorOf: 'e8' in: drawing) equals: plain.
	self assert: (self cornerColorOf: 'e1' in: drawing) isNear: drawing darkColor
]

{ #category : 'tests' }
ChBoardDrawingTest >> testMarksOfCastling [
	"A move that castles is written as the king going to its rook. The marks show where the king went."

	| drawing |
	drawing := self drawing: '4k3/8/8/8/8/8/8/4K2R w K - 0 1'.
	drawing position: (drawing position playSan: 'O-O').
	self assert: drawing squaresOfLastMove equals: {
			(ChSquares named: 'e1').
			(ChSquares named: 'g1') }
]

{ #category : 'tests' }
ChBoardDrawingTest >> testSquareAtPoint [

	| drawing |
	drawing := ChBoardDrawing new size: 400.
	self assert: (drawing squareAt: 10 @ 390) equals: (ChSquares named: 'a1').
	self assert: (drawing squareAt: 390 @ 10) equals: (ChSquares named: 'h8').
	self assert: (drawing squareAt: -1 @ 10) equals: 0.
	self assert: (drawing squareAt: 10 @ 400) equals: 0.
	drawing isWhiteBelow: false.
	self assert: (drawing squareAt: 10 @ 390) equals: (ChSquares named: 'h8').
	1 to: 64 do: [ :square | self assert: (drawing squareAt: (drawing centerOf: square)) equals: square ]
]

{ #category : 'tests' }
ChBoardDrawingTest >> testTargets [

	| drawing center |
	drawing := self drawing: '4k3/8/8/8/8/8/8/R3K3 w Q - 0 1'.
	center := drawing centerOf: (ChSquares named: 'a4').
	self assert: (drawing asForm colorAt: center) isNear: drawing lightColor.
	drawing selectSquare: (ChSquares named: 'a1') targets: { (ChSquares named: 'a4') }.
	self deny: ((drawing asForm colorAt: center) diff: drawing lightColor) < 0.1
]
