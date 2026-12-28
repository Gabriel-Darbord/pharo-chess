"
I am a chess board to play on, for any window that shows Bloc elements:

	| board |
	board := ChBoardElement new.
	board chessPosition: (ChPosition fromFen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1').
	board openInSpace

A piece moves with the mouse: drag it, or click it and then click its new square. I show where it can go, and I let only legal moves happen. When a pawn reaches the last rank, I ask for the new piece; a click beside the choices cancels the move. To castle, move the king to its new square, or on its own rook.

I play the move myself, unless somebody wants to decide:

	board whenMoved: [ :move | game play: move. board chessPosition: game position ].

`movableColors:` says whose pieces the person may move, such as `#( #white )` when the opponent plays Black, or `#(  )` to only look at the board. `turnAround` shows the board from the other side.

I fill the place that my parent gives me, and the board is the biggest square in it. Send my messages from the process of my space, as for any element of Bloc; from another process, use `defer:` of the space.
"
Class {
	#name : 'ChBoardElement',
	#superclass : 'BlElement',
	#instVars : [
		'drawing',
		'movableColors',
		'moveBlock'
	],
	#category : 'Chess-Board',
	#package : 'Chess-Board'
}

{ #category : 'drawing' }
ChBoardElement >> aeDrawGeometryOn: aCanvas [

	super aeDrawGeometryOn: aCanvas.
	self updateSize.
	aCanvas restoreContextAfter: [
			aCanvas pathTranslate: self boardOrigin.
			drawing drawOn: aCanvas privateAeCairoContext ]
]

{ #category : 'geometry' }
ChBoardElement >> boardOrigin [
	"The board is in the middle of the place I have."

	^ (self extent - (drawing squareSize * 8) / 2) floor
]

{ #category : 'private' }
ChBoardElement >> canMoveFrom: aSquare [

	| piece |
	aSquare = 0 ifTrue: [ ^ false ].
	piece := (self chessPosition pieceAt: aSquare) ifNil: [ ^ false ].
	^ piece color = self chessPosition sideToMove and: [ movableColors includes: piece color ]
]

{ #category : 'playing' }
ChBoardElement >> cancelMove [

	drawing clearMarks.
	self invalidate
]

{ #category : 'accessing' }
ChBoardElement >> chessPosition [

	^ drawing position
]

{ #category : 'accessing' }
ChBoardElement >> chessPosition: aPosition [
	"Show this position, with the last move that led to it. A piece that the person holds goes back."

	drawing position: aPosition.
	self invalidate
]

{ #category : 'accessing' }
ChBoardElement >> choices [
	"Answer the promotions that the person can choose from now."

	^ drawing choices
]

{ #category : 'private' }
ChBoardElement >> choose: someMoves [

	drawing choices: someMoves.
	self invalidate
]

{ #category : 'private' }
ChBoardElement >> chooseAt: aSquare [

	(drawing choiceAt: aSquare) ifNil: [ self cancelMove ] ifNotNil: [ :move | self play: move ]
]

{ #category : 'event handling' }
ChBoardElement >> clickAt: anEvent [

	| square |
	anEvent consume.
	anEvent secondaryButtonPressed ifTrue: [ ^ self cancelMove ].
	square := self squareAtPoint: anEvent localPosition.
	self choices ifNotEmpty: [ ^ self chooseAt: square ].
	self selectedSquare = square ifTrue: [ ^ self cancelMove ].
	(self moveTo: square) ifTrue: [ ^ self ].
	(self canMoveFrom: square)
		ifTrue: [ self selectSquare: square ]
		ifFalse: [ self cancelMove ]
]

{ #category : 'event handling' }
ChBoardElement >> dragAt: anEvent [

	anEvent consume.
	drawing heldSquare ifNotNil: [ self holdPieceAt: anEvent ]
]

{ #category : 'event handling' }
ChBoardElement >> endDragAt: anEvent [

	| square |
	anEvent consume.
	drawing heldSquare ifNil: [ ^ self ].
	drawing releasePiece.
	self invalidate.
	square := self squareAtPoint: anEvent localPosition.
	square = self selectedSquare ifTrue: [ ^ self ].
	(self moveTo: square) ifFalse: [ self cancelMove ]
]

{ #category : 'private' }
ChBoardElement >> holdPieceAt: anEvent [

	drawing holdPieceOf: self selectedSquare at: anEvent localPosition - self boardOrigin.
	self invalidate
]

{ #category : 'initialization' }
ChBoardElement >> initialize [

	super initialize.
	drawing := ChBoardDrawing on: ChPosition initial.
	movableColors := #( #white #black ).
	moveBlock := [ :move | self chessPosition: (self chessPosition play: move) ].
	self constraintsDo: [ :each |
			each horizontal matchParent.
			each vertical matchParent ].
	self installEventHandlers
]

{ #category : 'initialization' }
ChBoardElement >> installEventHandlers [
	"Two fast clicks on two squares are one double click for Bloc, and it comes in place of the second click."

	self
		addEventHandlerOn: BlClickEvent do: [ :event | self clickAt: event ];
		addEventHandlerOn: BlDoubleClickEvent do: [ :event | self clickAt: event ];
		addEventHandlerOn: BlDragStartEvent do: [ :event | self startDragAt: event ];
		addEventHandlerOn: BlDragEvent do: [ :event | self dragAt: event ];
		addEventHandlerOn: BlDragEndEvent do: [ :event | self endDragAt: event ]
]

{ #category : 'accessing' }
ChBoardElement >> isWhiteBelow [

	^ drawing isWhiteBelow
]

{ #category : 'accessing' }
ChBoardElement >> isWhiteBelow: aBoolean [

	drawing isWhiteBelow: aBoolean.
	self invalidate
]

{ #category : 'accessing' }
ChBoardElement >> movableColors [

	^ movableColors
]

{ #category : 'accessing' }
ChBoardElement >> movableColors: someSymbols [
	"Say whose pieces the person may move: #white, #black, both or none."

	movableColors := someSymbols.
	self cancelMove
]

{ #category : 'private' }
ChBoardElement >> moveTo: aSquare [
	"Move the selected piece, or ask for the piece of a promotion. Answer whether the move is legal."

	| moves |
	self selectedSquare ifNil: [ ^ false ].
	moves := (self movesFrom: self selectedSquare) select: [ :move | move to = aSquare or: [ (self targetOf: move) = aSquare ] ].
	moves ifEmpty: [ ^ false ].
	moves size > 1
		ifTrue: [ self choose: moves ]
		ifFalse: [ self play: moves first ].
	^ true
]

{ #category : 'private' }
ChBoardElement >> movesFrom: aSquare [

	^ self chessPosition legalMoves select: [ :move | move from = aSquare ]
]

{ #category : 'hooks - scene graph' }
ChBoardElement >> onAddedToSceneGraph [
	"The root of a space gives its elements the size they ask for, and I ask for none. So a space that holds only me gets a layout that gives me all its place."

	super onAddedToSceneGraph.
	(self parent == self space root and: [ self parent children size = 1 ]) ifTrue: [ self parent layout: BlFrameLayout new ]
]

{ #category : 'private' }
ChBoardElement >> play: aMove [

	self cancelMove.
	moveBlock value: aMove
]

{ #category : 'geometry' }
ChBoardElement >> pointOfSquare: aSquare [
	"Answer the middle of a square, in my own coordinates."

	self updateSize.
	^ self boardOrigin + (drawing centerOf: aSquare)
]

{ #category : 'private' }
ChBoardElement >> selectSquare: aSquare [

	drawing selectSquare: aSquare targets: ((self movesFrom: aSquare) collect: [ :move | self targetOf: move ]) asSet asArray.
	self invalidate
]

{ #category : 'accessing' }
ChBoardElement >> selectedSquare [
	"Answer the square of the piece that the person selected, or nil."

	^ drawing selectedSquare
]

{ #category : 'geometry' }
ChBoardElement >> squareAtPoint: aPoint [
	"Answer the square at a point in my own coordinates, or 0 beside the board."

	self updateSize.
	^ drawing squareAt: aPoint - self boardOrigin
]

{ #category : 'event handling' }
ChBoardElement >> startDragAt: anEvent [
	"When I do not consume the event, there is no drag and the mouse still makes a click."

	| square |
	self choices ifNotEmpty: [ ^ self ].
	square := self squareAtPoint: anEvent localPosition.
	(self canMoveFrom: square) ifFalse: [ ^ self ].
	anEvent consume.
	self selectSquare: square.
	self holdPieceAt: anEvent
]

{ #category : 'private' }
ChBoardElement >> targetOf: aMove [
	"A person moves the king to its new square to castle. In Chess960 this square can be the one of the king, of the rook, or of a move without castling; then only the rook tells that it is castling."

	| target |
	(self chessPosition isCastling: aMove) ifFalse: [ ^ aMove to ].
	target := self chessPosition kingTargetOf: aMove.
	^ (target = aMove from or: [ (self movesFrom: aMove from) anySatisfy: [ :other | other to = target ] ])
		  ifTrue: [ aMove to ]
		  ifFalse: [ target ]
]

{ #category : 'accessing' }
ChBoardElement >> targets [
	"Answer the squares where the selected piece can go."

	^ drawing targets
]

{ #category : 'playing' }
ChBoardElement >> turnAround [

	self isWhiteBelow: self isWhiteBelow not
]

{ #category : 'geometry' }
ChBoardElement >> updateSize [

	drawing size: ((self width min: self height) max: 8)
]

{ #category : 'playing' }
ChBoardElement >> whenMoved: aBlock [
	"Give each move of the person to this block. I then wait for a new position, and show nothing by myself."

	moveBlock := aBlock
]
