"
I read a position from its FEN. Use me through the position:

	ChPosition fromFen: '4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'

I take the letters `KQkq` and those of Chess960, which name the file of the rook (`HAha`). The two counters may be missing, as in EPD: they are then 0 and 1.

An error is a `ChNotationError`, and its column is the place in the text. When the text is well written but the position is not possible, the column is the one of the piece at fault.

Internal representation: `fields` holds the parts of the text and `starts` the column of each. `squareColumns` holds the column of each piece on the board.
"
Class {
	#name : 'ChFenParser',
	#superclass : 'Object',
	#instVars : [
		'text',
		'fields',
		'starts',
		'board',
		'squareColumns',
		'isWhiteToMove'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'parsing' }
ChFenParser class >> parse: aString [

	^ self new parse: aString
]

{ #category : 'private' }
ChFenParser >> checkRankIsFull: file column: column [

	file = 9 ifFalse: [ self fail: 'the rank has less than 8 squares' column: column ]
]

{ #category : 'private' }
ChFenParser >> columnOf: square [
	"Answer the column of the piece on the square. A square without a piece can only be the one of en passant."

	square = 0 ifTrue: [ ^ starts first ].
	^ (squareColumns at: square) = 0
		  ifTrue: [ starts fourth ]
		  ifFalse: [ squareColumns at: square ]
]

{ #category : 'private' }
ChFenParser >> fail: aString column: anInteger [

	^ ChNotationError new signal: aString column: anInteger
]

{ #category : 'private' }
ChFenParser >> failOn: aString reason: aReason column: anInteger [

	^ self fail: ('{1} {2}' format: {
			   aString printString.
			   aReason }) column: anInteger
]

{ #category : 'parsing' }
ChFenParser >> parse: aString [

	text := aString.
	self
		splitFields;
		parseBoard;
		parseSideToMove.
	^ [
	  ChPosition
		  board: board
		  isWhiteToMove: isWhiteToMove
		  castlingRooks: self parseCastling
		  enPassantSquare: self parseEnPassant
		  halfmoveClock: (self parseCounter: 5 minimum: 0)
		  fullmoveNumber: (self parseCounter: 6 minimum: 1) ]
		  on: ChInvalidPosition
		  do: [ :error | self fail: error messageText column: (self columnOf: error square) ]
]

{ #category : 'private' }
ChFenParser >> parseBoard [

	| rank file column |
	board := ByteArray new: 64.
	squareColumns := Array new: 64 withAll: 0.
	rank := 8.
	file := 1.
	fields first doWithIndex: [ :character :index |
		column := starts first + index - 1.
		character = $/
			ifTrue: [
				self checkRankIsFull: file column: column.
				rank = 1 ifTrue: [ self fail: 'the board has more than 8 ranks' column: column ].
				rank := rank - 1.
				file := 1 ]
			ifFalse: [ file := self parseRankCharacter: character rank: rank file: file column: column ] ].
	column := starts first + fields first size.
	self checkRankIsFull: file column: column.
	rank = 1 ifFalse: [ self fail: 'the board has less than 8 ranks' column: column ]
]

{ #category : 'private' }
ChFenParser >> parseCastling [

	| rooks |
	rooks := ByteArray new: 4.
	fields third = '-' ifTrue: [ ^ rooks ].
	fields third doWithIndex: [ :letter :offset | self parseCastling: letter column: starts third + offset - 1 into: rooks ].
	^ rooks
]

{ #category : 'private' }
ChFenParser >> parseCastling: letter column: column into: rooks [
	"The class comment of ChPosition describes the four rooks."

	| color king square index |
	color := letter isUppercase
		         ifTrue: [ White ]
		         ifFalse: [ Black ].
	king := board indexOf: color + King.
	square := (self squaresForCastling: letter asLowercase king: king)
		          detect: [ :each | (board at: each) = (color + Rook) ]
		          ifNone: [ self failOn: letter asString reason: 'has no rook to castle with' column: column ].
	index := color = White
		         ifTrue: [ 1 ]
		         ifFalse: [ 3 ].
	square < king ifTrue: [ index := index + 1 ].
	(rooks at: index) = 0 ifFalse: [ self failOn: letter asString reason: 'gives the same castling twice' column: column ].
	rooks at: index put: square
]

{ #category : 'private' }
ChFenParser >> parseCounter: index minimum: minimum [

	| field value |
	fields size < index ifTrue: [ ^ minimum ].
	field := fields at: index.
	value := (field allSatisfy: [ :character | character between: $0 and: $9 ])
		         ifTrue: [ field asInteger ]
		         ifFalse: [ self failOn: field reason: 'is not a number' column: (starts at: index) ].
	^ value max: minimum
]

{ #category : 'private' }
ChFenParser >> parseEnPassant [

	fields fourth = '-' ifTrue: [ ^ 0 ].
	^ ChSquares named: fields fourth ifNone: [ self failOn: fields fourth reason: 'is not a square' column: starts fourth ]
]

{ #category : 'private' }
ChFenParser >> parseRankCharacter: character rank: rank file: file column: column [
	"Answer the file after the character."

	| piece square next |
	(character between: $1 and: $8)
		ifTrue: [ next := file + character digitValue ]
		ifFalse: [
			piece := ChPiece fenLetter: character.
			piece ifNil: [ self failOn: character asString reason: 'is not a piece' column: column ].
			next := file + 1 ].
	next > 9 ifTrue: [ self fail: 'the rank has more than 8 squares' column: column ].
	piece ifNotNil: [
		square := ChSquares atFile: file rank: rank.
		board at: square put: piece code.
		squareColumns at: square put: column ].
	^ next
]

{ #category : 'private' }
ChFenParser >> parseSideToMove [

	| side |
	side := fields second.
	(#( 'w' 'b' ) includes: side) ifFalse: [ self failOn: side reason: 'is not a side to move, w or b' column: starts second ].
	isWhiteToMove := side = 'w'
]

{ #category : 'private' }
ChFenParser >> splitFields [

	| start |
	fields := OrderedCollection new.
	starts := OrderedCollection new.
	start := 0.
	text , ' ' doWithIndex: [ :character :index |
		character isSeparator
			ifTrue: [
				start = 0 ifFalse: [
					fields add: (text copyFrom: start to: index - 1).
					starts add: start ].
				start := 0 ]
			ifFalse: [ start = 0 ifTrue: [ start := index ] ] ].
	fields size < 4 ifTrue: [ self fail: 'a FEN has at least 4 fields' column: text size + 1 ].
	fields size > 6 ifTrue: [ self fail: 'a FEN has at most 6 fields' column: (starts at: 7) ]
]

{ #category : 'private' }
ChFenParser >> squaresForCastling: letter king: king [
	"Answer where to look for the rook that a small letter means, the outermost square first. The rooks of both colours are on the rank of their king."

	| corner |
	king = 0 ifTrue: [ ^ #(  ) ].
	corner := king - (ChSquares fileOf: king).
	letter = $k ifTrue: [ ^ corner + 8 to: king by: -1 ].
	letter = $q ifTrue: [ ^ corner + 1 to: king ].
	^ (letter between: $a and: $h)
		  ifTrue: [ { (corner + letter codePoint - $a codePoint + 1) } ]
		  ifFalse: [ #(  ) ]
]
