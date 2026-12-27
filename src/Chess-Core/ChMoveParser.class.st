"
I read the text of a move in a position, and answer a legal move. Use me through the position:

	ChPosition initial moveFromSan: 'Nf3'.
	ChPosition initial moveFromUci: 'g1f3'

In standard algebraic notation (SAN) I also take what is common in old files: zeros in castling (`0-0`), a promotion without the equal sign (`e8Q`), more of the first square than is needed (`Ng1f3`, `e2-e4`), and a missing or wrong `+` or `#`. `--` and `Z0` pass the turn.

In the notation of UCI, `e1g1` and `e1h1` both castle. `0000` passes the turn.

An error is a `ChNotationError`.
"
Class {
	#name : 'ChMoveParser',
	#superclass : 'Object',
	#instVars : [
		'text',
		'position'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChMoveParser class >> on: aString in: aPosition [

	^ self new setText: aString position: aPosition
]

{ #category : 'private - san' }
ChMoveParser >> castlingOnKingSide: aBoolean [

	^ position generateMoves
		  detect: [ :move | (position isCastling: move) and: [ move to > move from = aBoolean ] ]
		  ifNone: [ self failIllegal ]
]

{ #category : 'private - errors' }
ChMoveParser >> fail: aString [

	^ ChNotationError new signal: aString column: 1
]

{ #category : 'private - errors' }
ChMoveParser >> failIllegal [

	^ self fail: text printString , ' is not a legal move here'
]

{ #category : 'private - errors' }
ChMoveParser >> failUnknown [

	^ self fail: text printString , ' is not the text of a move'
]

{ #category : 'private - san' }
ChMoveParser >> is: square from: origin [

	^ (origin x = 0 or: [ (ChSquares fileOf: square) = origin x ]) and: [
		  origin y = 0 or: [ (ChSquares rankOf: square) = origin y ] ]
]

{ #category : 'private - uci' }
ChMoveParser >> legalMove: aMove [
	"Castling is a move of the king to its rook for me. UCI writes the square where the king ends."

	(position isLegal: aMove) ifTrue: [ ^ aMove ].
	^ position generateMoves detect: [ :move |
		  aMove isPromotion not and: [
			  move from = aMove from and: [ (position isCastling: move) and: [ (position kingTargetOf: move) = aMove to ] ] ] ] ifNone: [
		  self failIllegal ]
]

{ #category : 'private - san' }
ChMoveParser >> moveOf: kind to: to promotion: promotion origin: origin [

	| moves |
	moves := self movesOf: kind to: to origin: origin.
	moves ifEmpty: [ ^ self failIllegal ].
	(promotion = 0 and: [ moves first isPromotion ]) ifTrue: [
		^ self fail: text printString , ' does not say which piece the pawn becomes' ].
	moves := moves select: [ :move | move promotionCode = promotion ].
	moves size > 1 ifTrue: [ ^ self fail: text printString , ' can be the move of several pieces' ].
	^ moves ifEmpty: [ self failIllegal ] ifNotEmpty: [ moves first ]
]

{ #category : 'private - san' }
ChMoveParser >> movesOf: kind to: to origin: origin [
	"Answer the legal moves of such a piece to the square, castling left out. A 0 in the origin stands for any file or any rank."

	| piece |
	piece := kind + (position isWhiteToMove
		          ifTrue: [ White ]
		          ifFalse: [ Black ]).
	^ position generateMoves select: [ :move |
		  move to = to and: [
			  (position board at: move from) = piece and: [ (self is: move from from: origin) and: [ (position isCastling: move) not ] ] ] ]
]

{ #category : 'private - san' }
ChMoveParser >> nullMove [

	position isCheck ifTrue: [ ^ self fail: 'the king is in check, so the turn cannot pass' ].
	^ ChMove null
]

{ #category : 'private - san' }
ChMoveParser >> parseOrigin: aString [
	"Answer the file and the rank that the move gives, or 0 for the one that it does not give."

	| origin file rank |
	origin := (aString isNotEmpty and: [ 'x-' includes: aString last ])
		          ifTrue: [ aString allButLast ]
		          ifFalse: [ aString ].
	file := 0.
	rank := 0.
	origin ifNotEmpty: [
		file := 'abcdefgh' indexOf: origin first.
		rank := '12345678' indexOf: origin last.
		origin size = ((file min: 1) + (rank min: 1)) ifFalse: [ self failUnknown ] ].
	^ file @ rank
]

{ #category : 'private - san' }
ChMoveParser >> parsePieceMove: san [
	"Read from both ends: the piece first, then the promotion and the square at the end. What is left between them tells where the piece comes from."

	| kind start end promotion to |
	san ifEmpty: [ ^ self failUnknown ].
	kind := 'PNBRQK' indexOf: san first.
	start := 1 + (kind min: 1).
	promotion := self promotionAtEndOf: san.
	end := san size - (promotion min: 1).
	(promotion > 0 and: [ (san at: end) = $= ]) ifTrue: [ end := end - 1 ].
	end > start ifFalse: [ ^ self failUnknown ].
	to := ChSquares named: (san copyFrom: end - 1 to: end) ifNone: [ ^ self failUnknown ].
	^ self moveOf: (kind max: Pawn) to: to promotion: promotion origin: (self parseOrigin: (san copyFrom: start to: end - 2))
]

{ #category : 'parsing' }
ChMoveParser >> parseSan [

	| san |
	san := self textWithoutSuffix.
	(#( 'O-O' '0-0' ) includes: san) ifTrue: [ ^ self castlingOnKingSide: true ].
	(#( 'O-O-O' '0-0-0' ) includes: san) ifTrue: [ ^ self castlingOnKingSide: false ].
	(#( '--' 'Z0' ) includes: san) ifTrue: [ ^ self nullMove ].
	^ self parsePieceMove: san
]

{ #category : 'parsing' }
ChMoveParser >> parseUci [

	| from to promotion |
	text = '0000' ifTrue: [ ^ self nullMove ].
	(text size between: 4 and: 5) ifFalse: [ ^ self failUnknown ].
	from := ChSquares named: (text first: 2) ifNone: [ ^ self failUnknown ].
	to := ChSquares named: (text copyFrom: 3 to: 4) ifNone: [ ^ self failUnknown ].
	promotion := 0.
	text size = 5 ifTrue: [
		promotion := 'pnbrq' indexOf: text last.
		promotion < Knight ifTrue: [ ^ self failUnknown ] ].
	^ self legalMove: (ChMove fromSquare: from toSquare: to promotionCode: promotion)
]

{ #category : 'private - san' }
ChMoveParser >> promotionAtEndOf: san [
	"Answer the piece that ends the text, or 0."

	^ san size > 2
		  ifTrue: [ 'PNBRQ' indexOf: san last asUppercase ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
ChMoveParser >> setText: aString position: aPosition [

	text := aString.
	position := aPosition
]

{ #category : 'private - san' }
ChMoveParser >> textWithoutSuffix [

	| end |
	end := text size.
	[ end > 0 and: [ '+#!?' includes: (text at: end) ] ] whileTrue: [ end := end - 1 ].
	^ text first: end
]
