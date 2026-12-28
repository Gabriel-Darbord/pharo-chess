"
I say whether a game is over, why, and who won.

	| position outcome |
	position := ChPosition initial playAllSan: 'f3 e5 g4 Qh4'.
	outcome := position outcome.
	outcome isOver. ""true""
	outcome reason. ""#checkmate""
	outcome winner. ""#black""
	outcome result. ""'0-1'""
	outcome description. ""'Black wins by checkmate'""

`reason` is one of:

- #ongoing: the game is not over.
- #checkmate, #stalemate, #insufficientMaterial, #seventyFiveMoves and #fivefoldRepetition: the game is over by itself.
- #fiftyMoves and #threefoldRepetition: the game is a draw only when a player claims it. See `ChPosition>>outcomeIfClaimed`.
- #resignation: a player gave up. No position tells it, see `ChOutcome class>>resignationOf:`.
"
Class {
	#name : 'ChOutcome',
	#superclass : 'Object',
	#instVars : [
		'reason',
		'winner'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'instance creation' }
ChOutcome class >> checkmateBy: aColor [

	^ self new setReason: #checkmate winner: aColor
]

{ #category : 'accessing' }
ChOutcome class >> descriptions [
	"Answer the words for each reason."

	^ {
		  (#ongoing -> 'The game is not over').
		  (#checkmate -> 'checkmate').
		  (#resignation -> 'resignation').
		  (#stalemate -> 'stalemate').
		  (#insufficientMaterial -> 'not enough pieces for a checkmate').
		  (#fiftyMoves -> '50 moves without a capture or a pawn move').
		  (#seventyFiveMoves -> '75 moves without a capture or a pawn move').
		  (#threefoldRepetition -> 'the same position three times').
		  (#fivefoldRepetition -> 'the same position five times') } asDictionary
]

{ #category : 'instance creation' }
ChOutcome class >> drawBy: aSymbol [

	^ self new setReason: aSymbol winner: nil
]

{ #category : 'instance creation' }
ChOutcome class >> ongoing [

	^ self new setReason: #ongoing winner: nil
]

{ #category : 'instance creation' }
ChOutcome class >> resignationOf: aColor [
	"The other color wins."

	^ self new setReason: #resignation winner: (aColor = #white
			   ifTrue: [ #black ]
			   ifFalse: [ #white ])
]

{ #category : 'accessing' }
ChOutcome >> description [
	"Answer a text for people, such as 'White wins by checkmate'."

	| words |
	words := self class descriptions at: reason.
	self isOver ifFalse: [ ^ words ].
	self isDraw ifTrue: [ ^ 'Draw: ' , words ].
	^ winner capitalized , ' wins by ' , words
]

{ #category : 'testing' }
ChOutcome >> isDraw [

	^ self isOver and: [ winner isNil ]
]

{ #category : 'testing' }
ChOutcome >> isOver [

	^ reason ~= #ongoing
]

{ #category : 'printing' }
ChOutcome >> printOn: aStream [

	aStream << 'a ChOutcome (' << self result << ' ' << reason << ')'
]

{ #category : 'accessing' }
ChOutcome >> reason [

	^ reason
]

{ #category : 'accessing' }
ChOutcome >> result [
	"Answer the text that PGN uses."

	self isOver ifFalse: [ ^ '*' ].
	self isDraw ifTrue: [ ^ '1/2-1/2' ].
	^ winner = #white
		  ifTrue: [ '1-0' ]
		  ifFalse: [ '0-1' ]
]

{ #category : 'initialization' }
ChOutcome >> setReason: aSymbol winner: aColor [

	reason := aSymbol.
	winner := aColor
]

{ #category : 'accessing' }
ChOutcome >> winner [
	"Answer #white, #black, or nil when nobody won."

	^ winner
]
