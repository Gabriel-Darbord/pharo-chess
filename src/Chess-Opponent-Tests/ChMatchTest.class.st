"
I test the match between two players, with players that follow a fixed list of moves.
"
Class {
	#name : 'ChMatchTest',
	#superclass : 'TestCase',
	#category : 'Chess-Opponent-Tests',
	#package : 'Chess-Opponent-Tests'
}

{ #category : 'helpers' }
ChMatchTest >> playerWithWhite: whiteMoves black: blackMoves [
	"Answer a player that plays these moves, one for each turn."

	^ [ :position |
		  position moveFromSan: ((position isWhiteToMove
				    ifTrue: [ whiteMoves ]
				    ifFalse: [ blackMoves ]) substrings at: position fullmoveNumber) ]
]

{ #category : 'tests' }
ChMatchTest >> testDrawIsHalfAPoint [

	| shuffle match |
	shuffle := self playerWithWhite: 'Nf3 Ng1 Nf3 Ng1 Nf3' black: 'Nf6 Ng8 Nf6 Ng8'.
	match := ChMatch of: shuffle against: shuffle.
	match playGame.
	self assert: match draws equals: 1.
	self assert: match score equals: 1 / 2
]

{ #category : 'tests' }
ChMatchTest >> testIllegalMoveEndsTheMatch [

	| match |
	match := ChMatch of: [ :position | ChMove from: 'e2' to: 'e5' ] against: [ :position | position legalMoves first ].
	self should: [ match playGame ] raise: ChIllegalMove
]

{ #category : 'tests' }
ChMatchTest >> testPlayersChangeSides [
	"The first player mates with both colours."

	| match |
	match := ChMatch
		         of: (self playerWithWhite: 'e4 Qh5 Bc4 Qxf7' black: 'e5 Qh4')
		         against: (self playerWithWhite: 'f3 g4' black: 'e5 Nc6 Nf6').
	match play: 2.
	self assert: match summary equals: '2 won, 0 drawn, 0 lost'.
	self assert: match score equals: 1.
	self assert: (match games collect: [ :game | game result ]) asArray equals: #( '1-0' '0-1' )
]
