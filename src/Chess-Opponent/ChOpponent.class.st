"
I play chess, in Pharo alone. My level says how well:

	(ChOpponent level: ChLevel club) bestMoveFor: ChPosition initial

`bestMoveFor:` makes the process that sends it wait. `search:` answers at once a `ChMoveSearch`, and I think in the background, below the priority of user code:

	| search |
	search := (ChOpponent level: ChLevel expert) search: ChPosition initial.
	search whenOver: [ :each | each bestMove traceCr ]

I do one search at a time: a new one stops the one before it. I know the moves that led to a position, so I see repetitions.
"
Class {
	#name : 'ChOpponent',
	#superclass : 'ChPlayer',
	#instVars : [
		'level',
		'thinker',
		'mutex',
		'search'
	],
	#category : 'Chess-Opponent',
	#package : 'Chess-Opponent'
}

{ #category : 'accessing' }
ChOpponent class >> choiceOrder [

	^ 2
]

{ #category : 'accessing' }
ChOpponent class >> choices [

	^ ChLevel all collect: [ :level | self level: level ]
]

{ #category : 'instance creation' }
ChOpponent class >> level: aLevel [

	^ self level: aLevel random: Random new
]

{ #category : 'instance creation' }
ChOpponent class >> level: aLevel random: aRandom [
	"With the same seed, I play the same moves again."

	^ self new setLevel: aLevel random: aRandom
]

{ #category : 'playing' }
ChOpponent >> bestMoveFor: aPosition [
	"Make the active process wait, and answer the move that I play, or nil when there is none."

	^ (self search: aPosition) bestMove
]

{ #category : 'initialization' }
ChOpponent >> initialize [

	super initialize.
	mutex := Mutex new
]

{ #category : 'accessing' }
ChOpponent >> level [

	^ level
]

{ #category : 'private' }
ChOpponent >> moveFor: aSearch [
	"The process of the search sends me this. The search before it can still need a moment to stop."

	^ mutex critical: [ aSearch isStopped ifFalse: [ thinker bestMoveIn: aSearch position while: [ aSearch isStopped not ] ] ]
]

{ #category : 'accessing' }
ChOpponent >> name [

	^ 'Pharo, ' , level name asLowercase
]

{ #category : 'printing' }
ChOpponent >> printOn: aStream [

	aStream << 'a ChOpponent (' << level name << ')'
]

{ #category : 'playing' }
ChOpponent >> search: aPosition [
	"Answer at once a search that goes on in the background."

	self stop.
	search := ChOpponentSearch of: self in: aPosition.
	search start.
	^ search
]

{ #category : 'initialization' }
ChOpponent >> setLevel: aLevel random: aRandom [

	level := aLevel.
	thinker := ChThinker level: aLevel random: aRandom
]

{ #category : 'playing' }
ChOpponent >> stop [
	"Stop thinking."

	search ifNotNil: [ search stop ]
]
