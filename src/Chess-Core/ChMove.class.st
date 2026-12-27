"
I am a move: the square a piece leaves, the square it goes to, and the kind of piece a pawn becomes. Squares are integers, see `ChSquares`. I do not change, and moves with the same squares and promotion are equal.

	ChMove from: 'e2' to: 'e4'.
	ChMove from: 'e7' to: 'e8' promotion: #queen.

I do not know the position, so I do not tell a capture from another move. Ask the position for that, and for my text:

	| position move |
	position := ChPosition initial.
	move := ChMove from: 'g1' to: 'f3'.
	position isLegal: move. ""true""
	position sanOf: move. ""'Nf3'""

Castling is the king going to the square of its own rook, in standard chess too: White castles on the king's side with e1 to h1. This is the only way to write every castling of Chess960. The usual text, `e1g1`, is what a position reads and writes.

`ChMove null` passes the turn. It is never legal, but annotated games use it.
"
Class {
	#name : 'ChMove',
	#superclass : 'Object',
	#instVars : [
		'from',
		'to',
		'promotion'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
ChMove class >> from: aSquareName to: anotherSquareName [

	^ self fromSquare: (ChSquares named: aSquareName) toSquare: (ChSquares named: anotherSquareName)
]

{ #category : 'instance creation' }
ChMove class >> from: aSquareName to: anotherSquareName promotion: kind [

	^ self
		  fromSquare: (ChSquares named: aSquareName)
		  toSquare: (ChSquares named: anotherSquareName)
		  promotionCode: (ChPiece codeOfKind: kind)
]

{ #category : 'instance creation' }
ChMove class >> fromSquare: square toSquare: anotherSquare [

	^ self basicNew setFrom: square to: anotherSquare promotion: 0
]

{ #category : 'instance creation' }
ChMove class >> fromSquare: square toSquare: anotherSquare promotionCode: anInteger [
	"The integer is one of `ChPieceCodes`, or 0 for no promotion."

	^ self basicNew setFrom: square to: anotherSquare promotion: anInteger
]

{ #category : 'instance creation' }
ChMove class >> null [
	"Answer the move that passes the turn."

	^ self fromSquare: 0 toSquare: 0
]

{ #category : 'comparing' }
ChMove >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ from = anObject from and: [ to = anObject to and: [ promotion = anObject promotionCode ] ] ]
]

{ #category : 'accessing' }
ChMove >> from [

	^ from
]

{ #category : 'comparing' }
ChMove >> hash [

	^ promotion * 64 + from * 64 + to
]

{ #category : 'testing' }
ChMove >> isNull [

	^ from = 0
]

{ #category : 'testing' }
ChMove >> isPromotion [

	^ promotion > 0
]

{ #category : 'printing' }
ChMove >> printOn: aStream [

	aStream << 'a ChMove (' << self uci << ')'
]

{ #category : 'accessing' }
ChMove >> promotion [
	"Answer the kind of piece the pawn becomes, such as #queen, or nil."

	^ self isPromotion ifTrue: [ ChPiece kinds at: promotion ]
]

{ #category : 'accessing' }
ChMove >> promotionCode [
	"Answer the integer of `ChPieceCodes` for the piece the pawn becomes, or 0."

	^ promotion
]

{ #category : 'initialization' }
ChMove >> setFrom: square to: anotherSquare promotion: anInteger [

	from := square.
	to := anotherSquare.
	promotion := anInteger
]

{ #category : 'accessing' }
ChMove >> to [

	^ to
]

{ #category : 'accessing' }
ChMove >> uci [
	"Answer my squares and promotion as text. Castling is written as the king going to its rook: use `ChPosition>>uciOf:` for the usual text."

	self isNull ifTrue: [ ^ '0000' ].
	^ String streamContents: [ :stream |
			  stream
				  << (ChSquares nameOf: from);
				  << (ChSquares nameOf: to).
			  self isPromotion ifTrue: [ stream << ('pnbrqk' at: promotion) ] ]
]
