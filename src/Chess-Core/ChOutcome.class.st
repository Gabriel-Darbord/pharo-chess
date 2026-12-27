"
I say whether a game is over, why, and who won.

	| position outcome |
	position := ChPosition initial playAllSan: 'f3 e5 g4 Qh4'.
	outcome := position outcome.
	outcome isOver. ""true""
	outcome reason. ""#checkmate""
	outcome winner. ""#black""
	outcome result. ""'0-1'""

`reason` is one of:

- #ongoing: the game is not over.
- #checkmate, #stalemate, #insufficientMaterial, #seventyFiveMoves and #fivefoldRepetition: the game is over by itself.
- #fiftyMoves and #threefoldRepetition: the game is a draw only when a player claims it. See `ChPosition>>outcomeIfClaimed`.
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

{ #category : 'instance creation' }
ChOutcome class >> drawBy: aSymbol [

	^ self new setReason: aSymbol winner: nil
]

{ #category : 'instance creation' }
ChOutcome class >> ongoing [

	^ self new setReason: #ongoing winner: nil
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
