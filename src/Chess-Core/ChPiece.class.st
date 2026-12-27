"
I am a piece: a kind and a colour. There are twelve of me, one for each kind and colour, so two pieces are equal when they are the same object.

	(ChPosition initial at: 'g8') name. ""'black knight'""
	(ChPiece white: #queen) fenLetter. ""$Q""
	(ChPiece fenLetter: $n) figurine. ""the character U+265E, which draws a black knight""

I do not know my square: a position tells which piece is on a square.
"
Class {
	#name : 'ChPiece',
	#superclass : 'Object',
	#instVars : [
		'code'
	],
	#classVars : [
		'Pieces'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'accessing' }
ChPiece class >> all [
	"Answer the white pieces, from the pawn to the king, then the black ones."

	^ Pieces ifNil: [
			  Pieces := (1 to: 12) collect: [ :index |
					            self basicNew setCode: (index <= 6
							             ifTrue: [ index ]
							             ifFalse: [ index - 6 + 8 ]) ] ]
]

{ #category : 'instance creation' }
ChPiece class >> black: kind [

	^ self all at: (self codeOfKind: kind) + 6
]

{ #category : 'instance creation' }
ChPiece class >> code: anInteger [
	"Answer the piece for an integer of `ChPieceCodes`."

	^ self all at: (anInteger > Black
			   ifTrue: [ anInteger - 2 ]
			   ifFalse: [ anInteger ])
]

{ #category : 'accessing' }
ChPiece class >> codeOfKind: kind [
	"Answer the integer of `ChPieceCodes` for a kind, such as #queen."

	^ self kinds indexOf: kind ifAbsent: [ NotFound signalFor: kind ]
]

{ #category : 'instance creation' }
ChPiece class >> fenLetter: aCharacter [
	"Answer the piece for a letter of FEN, or nil when no piece has it."

	^ self all detect: [ :piece | piece fenLetter = aCharacter ] ifNone: [ nil ]
]

{ #category : 'accessing' }
ChPiece class >> kinds [

	^ #( pawn knight bishop rook queen king )
]

{ #category : 'instance creation' }
ChPiece class >> new [

	^ self shouldNotImplement
]

{ #category : 'instance creation' }
ChPiece class >> white: kind [

	^ self all at: (self codeOfKind: kind)
]

{ #category : 'accessing' }
ChPiece >> code [
	"Answer the integer of `ChPieceCodes` that stands for me on a board."

	^ code
]

{ #category : 'accessing' }
ChPiece >> color [

	^ self isWhite
		  ifTrue: [ #white ]
		  ifFalse: [ #black ]
]

{ #category : 'accessing' }
ChPiece >> fenLetter [
	"Answer my letter in FEN: a capital for White, a small letter for Black."

	^ self isWhite
		  ifTrue: [ self letter ]
		  ifFalse: [ self letter asLowercase ]
]

{ #category : 'accessing' }
ChPiece >> figurine [
	"Answer the character of Unicode that draws me."

	^ Character value: (self isWhite
			   ifTrue: [ 16r265A ]
			   ifFalse: [ 16r2660 ]) - self kindCode
]

{ #category : 'testing' }
ChPiece >> isBlack [

	^ self isWhite not
]

{ #category : 'testing' }
ChPiece >> isWhite [

	^ code < Black
]

{ #category : 'accessing' }
ChPiece >> kind [
	"Answer #pawn, #knight, #bishop, #rook, #queen or #king."

	^ self class kinds at: self kindCode
]

{ #category : 'private' }
ChPiece >> kindCode [

	^ code bitAnd: 7
]

{ #category : 'accessing' }
ChPiece >> letter [
	"Answer the capital letter of my kind, as in `Nf3`."

	^ 'PNBRQK' at: self kindCode
]

{ #category : 'accessing' }
ChPiece >> name [

	^ ' ' join: {
			  self color.
			  self kind }
]

{ #category : 'printing' }
ChPiece >> printOn: aStream [

	aStream << 'a ChPiece (' << self name << ')'
]

{ #category : 'initialization' }
ChPiece >> setCode: anInteger [

	code := anInteger
]
