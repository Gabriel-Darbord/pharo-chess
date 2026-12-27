Class {
	#name : 'ChBoardTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChBoardTest >> testMoves [

	| move |
	move := ChMove from: 'e7' to: 'e8' promotion: #queen.
	self assert: move uci equals: 'e7e8q'.
	self assert: move promotion equals: #queen.
	self assert: move equals: (ChMove fromSquare: 53 toSquare: 61 promotionCode: 5).
	self assert: move hash equals: (ChMove from: 'e7' to: 'e8' promotion: #queen) hash.
	self deny: move equals: (ChMove from: 'e7' to: 'e8' promotion: #rook).
	self deny: move equals: (ChMove from: 'e7' to: 'e8').
	self deny: move equals: 'e7e8q'.
	self assert: (ChMove from: 'e7' to: 'e8') promotion isNil.
	self should: [ ChMove from: 'e7' to: 'e9' ] raise: NotFound
]

{ #category : 'tests' }
ChBoardTest >> testPiece [

	| piece |
	piece := ChPiece black: #knight.
	self assert: piece kind equals: #knight.
	self assert: piece color equals: #black.
	self assert: piece isBlack.
	self assert: piece letter equals: $N.
	self assert: piece name equals: 'black knight'.
	self assert: (ChPiece white: #knight) isWhite.
	self assert: (ChPiece fenLetter: $x) isNil.
	self should: [ ChPiece white: #joker ] raise: NotFound
]

{ #category : 'tests' }
ChBoardTest >> testPieces [

	| pieces |
	pieces := ChPiece all.
	self assert: (pieces collect: [ :piece | piece fenLetter ] as: String) equals: 'PNBRQKpnbrqk'.
	self
		assert: (pieces collect: [ :piece | piece figurine codePoint ]) asArray
		equals: #( 16r2659 16r2658 16r2657 16r2656 16r2655 16r2654 16r265F 16r265E 16r265D 16r265C 16r265B 16r265A ).
	pieces do: [ :piece |
			self assert: (ChPiece code: piece code) identicalTo: piece.
			self assert: (ChPiece fenLetter: piece fenLetter) identicalTo: piece ]
]

{ #category : 'tests' }
ChBoardTest >> testPiecesOfAPosition [

	| position names |
	position := ChPosition initial.
	self assert: (position at: 'e8') equals: (ChPiece black: #king).
	self assert: (position at: 'e4') isNil.
	names := OrderedCollection new.
	position piecesDo: [ :piece :square | names add: piece letter -> (ChSquares nameOf: square) ].
	self assert: names size equals: 32.
	self assert: names first equals: $R -> 'a1'
]

{ #category : 'tests' }
ChBoardTest >> testSquareColors [

	self deny: (ChSquares isLight: (ChSquares named: 'a1')).
	self assert: (ChSquares isLight: (ChSquares named: 'h1')).
	self assert: (ChSquares isLight: (ChSquares named: 'd5'))
]

{ #category : 'tests' }
ChBoardTest >> testSquareWithoutName [

	#( 'i1' 'a9' 'a0' 'a' '' 'a10' 'A1' ) do: [ :name |
			self should: [ ChSquares named: name ] raise: NotFound.
			self assert: (ChSquares named: name ifNone: [ 0 ]) equals: 0 ]
]

{ #category : 'tests' }
ChBoardTest >> testSquares [

	self assert: (ChSquares named: 'a1') equals: 1.
	self assert: (ChSquares named: 'h8') equals: 64.
	self assert: (ChSquares nameOf: 29) equals: 'e4'.
	self assert: (ChSquares fileOf: 29) equals: 5.
	self assert: (ChSquares rankOf: 29) equals: 4.
	1 to: 64 do: [ :square | self assert: (ChSquares named: (ChSquares nameOf: square)) equals: square ]
]
