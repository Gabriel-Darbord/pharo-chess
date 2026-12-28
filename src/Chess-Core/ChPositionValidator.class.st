"
I check that the rules have an answer for a position. `ChPosition` calls me when it is made from a board, and I signal `ChInvalidPosition` for the first fault:

- a side has no king, or more than one;
- a pawn is on the first or the last rank;
- castling is allowed with a rook that is not there, or a king that is not on its first rank;
- en passant is possible where no pawn has just moved two squares;
- the side to move can capture the king.

I do not check that a game can reach the position: nine queens and a pawn too many are fine.
"
Class {
	#name : 'ChPositionValidator',
	#superclass : 'Object',
	#instVars : [
		'position',
		'board'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'validating' }
ChPositionValidator class >> validate: aPosition [

	(self new setPosition: aPosition) validate
]

{ #category : 'private' }
ChPositionValidator >> fail: aString square: square [

	^ ChInvalidPosition new signal: aString square: square
]

{ #category : 'initialization' }
ChPositionValidator >> setPosition: aPosition [

	position := aPosition.
	board := position board
]

{ #category : 'validating' }
ChPositionValidator >> validate [

	self
		validateKing: position whiteKing name: 'White';
		validateKing: position blackKing name: 'Black';
		validatePawns;
		validateCastling;
		validateEnPassant;
		validateSideToMove
]

{ #category : 'private' }
ChPositionValidator >> validateCastling [

	| rooks |
	rooks := position castlingRooks.
	self
		validateCastlingOf: position whiteKing with: White + Rook rank: 1 kingSide: rooks first queenSide: rooks second;
		validateCastlingOf: position blackKing with: Black + Rook rank: 8 kingSide: rooks third queenSide: rooks fourth
]

{ #category : 'private' }
ChPositionValidator >> validateCastlingOf: king with: rook rank: rank kingSide: kingSideSquare queenSide: queenSideSquare [

	| corner |
	corner := ChSquares atFile: 1 rank: rank.
	self
		validateRook: rook at: kingSideSquare in: ((king max: corner) to: corner + 7);
		validateRook: rook at: queenSideSquare in: (corner to: (king min: corner + 7)).
	((king between: corner and: corner + 7) or: [ kingSideSquare + queenSideSquare = 0 ]) ifFalse: [
		self fail: 'a king that is not on its first rank cannot castle' square: king ]
]

{ #category : 'private' }
ChPositionValidator >> validateEnPassant [

	| square step pawn |
	square := position enPassantSquare.
	square = 0 ifTrue: [ ^ self ].
	position isWhiteToMove
		ifTrue: [
			step := 8.
			pawn := Black + Pawn ]
		ifFalse: [
			step := -8.
			pawn := White + Pawn ].
	((ChSquares rankOf: square + step + step) = (position isWhiteToMove
		  ifTrue: [ 8 ]
		  ifFalse: [ 1 ]) and: [
		 ({
			  square.
			  (square + step) } allSatisfy: [ :each | (board at: each) = 0 ]) and: [ (board at: square - step) = pawn ] ])
		ifFalse: [ self fail: 'no pawn has just moved two squares over the square of en passant' square: square ]
]

{ #category : 'private' }
ChPositionValidator >> validateKing: king name: aString [

	| second |
	king = 0 ifTrue: [ self fail: aString , ' has no king' square: 0 ].
	second := board indexOf: (board at: king) startingAt: king + 1.
	second = 0 ifFalse: [ self fail: aString , ' has more than one king' square: second ]
]

{ #category : 'private' }
ChPositionValidator >> validatePawns [

	position piecesDo: [ :piece :square |
		(piece kind = #pawn and: [ #( 1 8 ) includes: (ChSquares rankOf: square) ]) ifTrue: [
			self fail: 'a pawn cannot be on this rank' square: square ] ]
]

{ #category : 'private' }
ChPositionValidator >> validateRook: rook at: square in: squares [

	square = 0 ifTrue: [ ^ self ].
	((squares includes: square) and: [ (board at: square) = rook ]) ifFalse: [
		self fail: 'castling is not possible with this rook' square: square ]
]

{ #category : 'private' }
ChPositionValidator >> validateSideToMove [

	(ChMoveGenerator on: position forWhite: position isWhiteToMove not) isCheck ifTrue: [
		self
			fail: 'the side to move can capture the king'
			square: (position isWhiteToMove
				 ifTrue: [ position blackKing ]
				 ifFalse: [ position whiteKing ]) ]
]
