"
I draw a chess board, seen from the side of White or of Black. I need no window:

	(ChBoardDrawing on: ChPosition initial) size: 480; asForm

I also mark what helps the player: the last move, the king in check, the selected square and where its piece can go, and the pieces to choose from at a promotion. `ChBoardElement` uses me to show a board that a person can play on, and `ChGifWriter` to make the pictures of a game.

- `size` is the length of a side in pixels. Each square takes a whole number of pixels, so a few may be left over at the right and at the bottom.
- `heldSquare` is the square whose piece the mouse holds, and `heldCenter` is where I draw that piece.
- `choices` are the promotions to choose from, each a `ChMove`. They cover the squares below the square of the promotion.
"
Class {
	#name : 'ChBoardDrawing',
	#superclass : 'Object',
	#instVars : [
		'position',
		'size',
		'isWhiteBelow',
		'showsCoordinates',
		'selectedSquare',
		'targets',
		'heldSquare',
		'heldCenter',
		'choices',
		'lastSquares'
	],
	#category : 'Chess-Board',
	#package : 'Chess-Board'
}

{ #category : 'instance creation' }
ChBoardDrawing class >> on: aPosition [

	^ self new
		  position: aPosition;
		  yourself
]

{ #category : 'private' }
ChBoardDrawing >> addSquare: aSquare to: aContext [

	| origin |
	origin := self originOf: aSquare.
	aContext
		rectangleX: origin x
		y: origin y
		width: self squareSize
		height: self squareSize
]

{ #category : 'drawing' }
ChBoardDrawing >> asForm [

	| canvas |
	canvas := AeCanvas extent: self squareSize * 8 @ (self squareSize * 8).
	self drawOn: canvas privateAeCairoContext.
	^ canvas asForm
]

{ #category : 'geometry' }
ChBoardDrawing >> centerOf: aSquare [

	^ (self originOf: aSquare) + (self squareSize / 2.0)
]

{ #category : 'colors' }
ChBoardDrawing >> checkColor [

	^ Color
		  r: 0.90
		  g: 0.15
		  b: 0.12
		  alpha: 0.70
]

{ #category : 'geometry' }
ChBoardDrawing >> choiceAt: aSquare [
	"Answer the promotion that is shown on a square, or nil."

	^ choices detect: [ :move | (self squareOfChoice: move) = aSquare ] ifNone: [ nil ]
]

{ #category : 'colors' }
ChBoardDrawing >> choiceColor [

	^ Color r: 0.97 g: 0.97 b: 0.95
]

{ #category : 'accessing' }
ChBoardDrawing >> choices [

	^ choices
]

{ #category : 'accessing' }
ChBoardDrawing >> choices: someMoves [

	choices := someMoves
]

{ #category : 'marking' }
ChBoardDrawing >> clearMarks [

	selectedSquare := nil.
	targets := #(  ).
	heldSquare := nil.
	heldCenter := nil.
	choices := #(  )
]

{ #category : 'colors' }
ChBoardDrawing >> darkColor [

	^ Color r: 0.69 g: 0.52 b: 0.38
]

{ #category : 'drawing' }
ChBoardDrawing >> drawChoicesOn: aContext [

	choices ifEmpty: [ ^ self ].
	aContext
		sourceColor: (Color black alpha: 0.45);
		rectangleTo: self squareSize * 8 @ (self squareSize * 8);
		fill.
	choices do: [ :move |
			| square |
			square := self squareOfChoice: move.
			self fillSquares: { square } color: self choiceColor on: aContext.
			self
				drawPieceAt: (position isWhiteToMove
						 ifTrue: [ ChPiece white: move promotion ]
						 ifFalse: [ ChPiece black: move promotion ]) code
				origin: (self originOf: square)
				on: aContext ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawCoordinatesOn: aContext [
	"The letters are in the lower right corner of the squares, the digits in the upper left one."

	| below left |
	aContext
		fontFace: AeFontManager globalInstance defaultFace newCairoFontFace;
		fontSize: self squareSize * 0.2.
	below := isWhiteBelow
		         ifTrue: [ 1 ]
		         ifFalse: [ 8 ].
	left := 9 - below.
	1 to: 8 do: [ :index |
			self
				drawText: (ChSquares fileLetterOf: (ChSquares atFile: index rank: below)) asString
				in: (ChSquares atFile: index rank: below)
				at: 0.84 @ 0.94
				on: aContext.
			self
				drawText: index asString
				in: (ChSquares atFile: 9 - left rank: index)
				at: 0.04 @ 0.19
				on: aContext ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawHeldPieceOn: aContext [

	heldSquare ifNil: [ ^ self ].
	self drawPieceAt: (position board at: heldSquare) origin: heldCenter - (self squareSize / 2.0) on: aContext
]

{ #category : 'drawing' }
ChBoardDrawing >> drawMarksOn: aContext [

	self fillSquares: lastSquares color: self lastMoveColor on: aContext.
	selectedSquare ifNotNil: [ self fillSquares: { selectedSquare } color: self selectionColor on: aContext ].
	position isCheck ifTrue: [ self fillSquares: { self kingInCheck } color: self checkColor on: aContext ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawOn: aContext [
	"The point 0@0 of the Cairo context is the top left corner of the board."

	aContext restoreStateAfter: [
			self drawSquaresOn: aContext.
			self drawMarksOn: aContext.
			showsCoordinates ifTrue: [ self drawCoordinatesOn: aContext ].
			self drawPiecesOn: aContext.
			self drawTargetsOn: aContext.
			self drawHeldPieceOn: aContext.
			self drawChoicesOn: aContext ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawPieceAt: aCode origin: aPoint on: aContext [

	aContext restoreStateAfter: [
			aContext translateBy: aPoint.
			(ChPieceDrawing atCode: aCode) drawOn: aContext size: self squareSize ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawPiecesOn: aContext [

	| board |
	board := position board.
	1 to: 64 do: [ :square |
			((board at: square) > 0 and: [ square ~= heldSquare ]) ifTrue: [
				self drawPieceAt: (board at: square) origin: (self originOf: square) on: aContext ] ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawSquaresOn: aContext [

	aContext
		sourceColor: self lightColor;
		rectangleTo: self squareSize * 8 @ (self squareSize * 8);
		fill;
		sourceColor: self darkColor.
	1 to: 64 do: [ :square | (ChSquares isLight: square) ifFalse: [ self addSquare: square to: aContext ] ].
	aContext fill
]

{ #category : 'drawing' }
ChBoardDrawing >> drawTargetsOn: aContext [
	"A free square gets a dot. A piece that can be taken gets a circle around it."

	aContext sourceColor: self targetColor.
	targets do: [ :square |
			(position board at: square) = 0
				ifTrue: [
						aContext
							circleCenter: (self centerOf: square) radius: self squareSize * 0.16;
							fill ]
				ifFalse: [
						aContext
							strokeSize: self squareSize * 0.08;
							circleCenter: (self centerOf: square) radius: self squareSize * 0.45;
							stroke ] ]
]

{ #category : 'drawing' }
ChBoardDrawing >> drawText: aString in: aSquare at: aPoint on: aContext [

	aContext
		sourceColor: ((ChSquares isLight: aSquare)
				 ifTrue: [ self darkColor ]
				 ifFalse: [ self lightColor ]);
		moveTo: (self originOf: aSquare) + (aPoint * self squareSize);
		showText: aString
]

{ #category : 'private' }
ChBoardDrawing >> fillSquares: someSquares color: aColor on: aContext [

	aContext sourceColor: aColor.
	someSquares do: [ :square | self addSquare: square to: aContext ].
	aContext fill
]

{ #category : 'accessing' }
ChBoardDrawing >> heldSquare [
	"Answer the square whose piece the mouse holds, or nil."

	^ heldSquare
]

{ #category : 'marking' }
ChBoardDrawing >> holdPieceOf: aSquare at: aPoint [

	heldSquare := aSquare.
	heldCenter := aPoint
]

{ #category : 'initialization' }
ChBoardDrawing >> initialize [

	super initialize.
	position := ChPosition initial.
	lastSquares := #(  ).
	size := 480.
	isWhiteBelow := true.
	showsCoordinates := true.
	self clearMarks
]

{ #category : 'accessing' }
ChBoardDrawing >> isWhiteBelow [

	^ isWhiteBelow
]

{ #category : 'accessing' }
ChBoardDrawing >> isWhiteBelow: aBoolean [

	isWhiteBelow := aBoolean
]

{ #category : 'private' }
ChBoardDrawing >> kingInCheck [

	^ position isWhiteToMove
		  ifTrue: [ position whiteKing ]
		  ifFalse: [ position blackKing ]
]

{ #category : 'colors' }
ChBoardDrawing >> lastMoveColor [

	^ Color
		  r: 0.80
		  g: 0.82
		  b: 0.20
		  alpha: 0.55
]

{ #category : 'colors' }
ChBoardDrawing >> lightColor [

	^ Color r: 0.94 g: 0.87 b: 0.75
]

{ #category : 'geometry' }
ChBoardDrawing >> originOf: aSquare [
	"Answer the top left corner of a square."

	| column line |
	column := (ChSquares fileOf: aSquare) - 1.
	line := 8 - (ChSquares rankOf: aSquare).
	isWhiteBelow ifFalse: [
			column := 7 - column.
			line := 7 - line ].
	^ column * self squareSize @ (line * self squareSize)
]

{ #category : 'accessing' }
ChBoardDrawing >> position [

	^ position
]

{ #category : 'accessing' }
ChBoardDrawing >> position: aPosition [
	"Show this position and mark the move that led to it. What the player had selected is over."

	position := aPosition.
	lastSquares := self squaresOfLastMove.
	self clearMarks
]

{ #category : 'marking' }
ChBoardDrawing >> releasePiece [

	heldSquare := nil.
	heldCenter := nil
]

{ #category : 'marking' }
ChBoardDrawing >> selectSquare: aSquare targets: someSquares [

	selectedSquare := aSquare.
	targets := someSquares
]

{ #category : 'accessing' }
ChBoardDrawing >> selectedSquare [
	"Answer the square of the piece that the player selected, or nil."

	^ selectedSquare
]

{ #category : 'colors' }
ChBoardDrawing >> selectionColor [

	^ Color
		  r: 0.30
		  g: 0.58
		  b: 0.36
		  alpha: 0.65
]

{ #category : 'accessing' }
ChBoardDrawing >> showsCoordinates: aBoolean [

	showsCoordinates := aBoolean
]

{ #category : 'accessing' }
ChBoardDrawing >> size [

	^ size
]

{ #category : 'accessing' }
ChBoardDrawing >> size: anInteger [

	size := anInteger
]

{ #category : 'geometry' }
ChBoardDrawing >> squareAt: aPoint [
	"Answer the square at a point, or 0 when the point is outside the board."

	| column line |
	column := (aPoint x / self squareSize) floor.
	line := (aPoint y / self squareSize) floor.
	^ isWhiteBelow
		  ifTrue: [ ChSquares atFile: column + 1 rank: 8 - line ]
		  ifFalse: [ ChSquares atFile: 8 - column rank: line + 1 ]
]

{ #category : 'geometry' }
ChBoardDrawing >> squareOfChoice: aMove [
	"The first choice is on the square of the promotion, the others follow towards the middle of the board."

	| step |
	step := (ChSquares rankOf: aMove to) = 8
		        ifTrue: [ -8 ]
		        ifFalse: [ 8 ].
	^ aMove to + (((choices indexOf: aMove) - 1) * step)
]

{ #category : 'geometry' }
ChBoardDrawing >> squareSize [

	^ (size // 8) asInteger
]

{ #category : 'accessing' }
ChBoardDrawing >> squaresOfLastMove [
	"Answer the square that the piece left and the one it reached. After castling, these are the squares of the king."

	| move before |
	move := position lastMove ifNil: [ ^ #(  ) ].
	before := position previous.
	^ {
		  move from.
		  ((before isCastling: move)
			   ifTrue: [ before kingTargetOf: move ]
			   ifFalse: [ move to ]) }
]

{ #category : 'colors' }
ChBoardDrawing >> targetColor [

	^ Color
		  r: 0.12
		  g: 0.38
		  b: 0.20
		  alpha: 0.55
]

{ #category : 'accessing' }
ChBoardDrawing >> targets [
	"Answer the squares where the selected piece can go."

	^ targets
]
