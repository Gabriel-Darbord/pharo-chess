"
I write a legal move in standard algebraic notation (SAN). Use me through the position:

	ChPosition initial sanOf: (ChMove from: 'g1' to: 'f3') ""'Nf3'""

When two pieces of the same kind can go to the square, I write the file of the one that moves. When this is not enough I write its rank, and when neither is, both.
"
Class {
	#name : 'ChSanWriter',
	#superclass : 'Object',
	#instVars : [
		'position',
		'move',
		'stream'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'writing' }
ChSanWriter class >> sanOf: aMove in: aPosition [

	^ String streamContents: [ :stream | (self new setMove: aMove position: aPosition stream: stream) write ]
]

{ #category : 'initialization' }
ChSanWriter >> setMove: aMove position: aPosition stream: aStream [

	move := aMove.
	position := aPosition.
	stream := aStream
]

{ #category : 'writing' }
ChSanWriter >> write [

	move isNull ifTrue: [ ^ stream << '--' ].
	(position isCastling: move)
		ifTrue: [ self writeCastling ]
		ifFalse: [ self writePieceMove ].
	self writeCheck
]

{ #category : 'private' }
ChSanWriter >> writeCastling [

	stream << (move to > move from
		 ifTrue: [ 'O-O' ]
		 ifFalse: [ 'O-O-O' ])
]

{ #category : 'private' }
ChSanWriter >> writeCheck [

	| next |
	next := position playUnchecked: move.
	next isCheck ifFalse: [ ^ self ].
	stream nextPut: (next legalMoves isEmpty
		 ifTrue: [ $# ]
		 ifFalse: [ $+ ])
]

{ #category : 'private' }
ChSanWriter >> writeOriginOf: piece [

	| others isSameFile isSameRank |
	others := position legalMoves select: [ :other |
		          other to = move to and: [ other from ~= move from and: [ (position pieceAt: other from) = piece ] ] ].
	others ifEmpty: [ ^ self ].
	isSameFile := others anySatisfy: [ :other | (ChSquares fileOf: other from) = (ChSquares fileOf: move from) ].
	isSameRank := others anySatisfy: [ :other | (ChSquares rankOf: other from) = (ChSquares rankOf: move from) ].
	(isSameFile not or: [ isSameRank ]) ifTrue: [ stream nextPut: (ChSquares fileLetterOf: move from) ].
	isSameFile ifTrue: [ stream nextPut: (ChSquares rankDigitOf: move from) ]
]

{ #category : 'private' }
ChSanWriter >> writePieceMove [

	| piece isCapture |
	piece := position pieceAt: move from.
	isCapture := position isCapture: move.
	piece kind = #pawn
		ifTrue: [ isCapture ifTrue: [ stream nextPut: (ChSquares fileLetterOf: move from) ] ]
		ifFalse: [
			stream nextPut: piece letter.
			self writeOriginOf: piece ].
	isCapture ifTrue: [ stream nextPut: $x ].
	stream << (ChSquares nameOf: move to).
	move isPromotion ifTrue: [
		stream
			nextPut: $=;
			nextPut: (ChPiece white: move promotion) letter ]
]
