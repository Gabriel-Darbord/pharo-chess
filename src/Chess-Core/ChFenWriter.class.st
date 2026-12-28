"
I write the FEN of a position. Use me through the position:

	ChPosition initial fen. ""'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'""

A rook to castle with is written as one of `KQkq` when it is the outermost rook on its side of the king, and as the letter of its file when another rook is farther out. This only happens in Chess960.
"
Class {
	#name : 'ChFenWriter',
	#superclass : 'Object',
	#instVars : [
		'position',
		'stream'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'writing' }
ChFenWriter class >> fenOf: aPosition [

	^ String streamContents: [ :stream | (self new setPosition: aPosition stream: stream) write ]
]

{ #category : 'private' }
ChFenWriter >> fileLetterOf: rook [

	| letter |
	letter := ChSquares fileLetterOf: rook.
	^ (position pieceAt: rook) isWhite
		  ifTrue: [ letter asUppercase ]
		  ifFalse: [ letter ]
]

{ #category : 'private' }
ChFenWriter >> isOutermost: rook onKingSide: aBoolean [
	"Answer whether no rook of the same colour is between this one and the edge."

	| corner |
	corner := rook - (ChSquares fileOf: rook).
	^ (aBoolean
		   ifTrue: [ rook + 1 to: corner + 8 ]
		   ifFalse: [ corner + 1 to: rook - 1 ]) noneSatisfy: [ :square |
		  (position pieceAt: square) = (position pieceAt: rook) ]
]

{ #category : 'initialization' }
ChFenWriter >> setPosition: aPosition stream: aStream [

	position := aPosition.
	stream := aStream
]

{ #category : 'writing' }
ChFenWriter >> write [

	self writeBoard.
	stream << (position isWhiteToMove
		 ifTrue: [ ' w ' ]
		 ifFalse: [ ' b ' ]).
	self writeCastling.
	stream space.
	stream << (position hasLegalEnPassant
		 ifTrue: [ ChSquares nameOf: position enPassantSquare ]
		 ifFalse: [ '-' ]).
	stream
		space;
		print: position halfmoveClock;
		space;
		print: position fullmoveNumber
]

{ #category : 'private' }
ChFenWriter >> writeBoard [

	8 to: 1 by: -1 do: [ :rank |
		self writeRank: rank.
		rank > 1 ifTrue: [ stream nextPut: $/ ] ]
]

{ #category : 'private' }
ChFenWriter >> writeCastling [

	| rooks |
	rooks := position castlingRooks.
	(rooks allSatisfy: [ :rook | rook = 0 ]) ifTrue: [ ^ stream nextPut: $- ].
	rooks doWithIndex: [ :rook :index |
		rook = 0 ifFalse: [
			stream nextPut: ((self isOutermost: rook onKingSide: index odd)
				 ifTrue: [ 'KQkq' at: index ]
				 ifFalse: [ self fileLetterOf: rook ]) ] ]
]

{ #category : 'private' }
ChFenWriter >> writeFree: anInteger [

	anInteger > 0 ifTrue: [ stream print: anInteger ]
]

{ #category : 'private' }
ChFenWriter >> writeRank: rank [

	| free |
	free := 0.
	1 to: 8 do: [ :file |
		(position pieceAt: (ChSquares atFile: file rank: rank))
			ifNil: [ free := free + 1 ]
			ifNotNil: [ :piece |
				self writeFree: free.
				free := 0.
				stream nextPut: piece fenLetter ] ].
	self writeFree: free
]
