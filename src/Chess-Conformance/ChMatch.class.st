"
I play games between two players and count the results, to compare how strong they are. A player is a block that gets a position and answers a move:

	| match |
	match := ChMatch
		of: [ :position | opponent bestMoveFor: position ]
		against: [ :position | position legalMoves atRandom ].
	match play: 100.
	match summary. ""'97 won, 2 drawn, 1 lost'""
	match score. ""between 0 and 1, for the first player""

The players change sides after each game, and a draw is claimed as soon as the rules allow it. A move that is not legal signals ChIllegalMove and ends the match, so a match that ends had none. `games` keeps the games, each a `ChGame`.
"
Class {
	#name : 'ChMatch',
	#superclass : 'Object',
	#instVars : [
		'first',
		'second',
		'games',
		'wins',
		'draws',
		'losses'
	],
	#category : 'Chess-Conformance',
	#package : 'Chess-Conformance'
}

{ #category : 'instance creation' }
ChMatch class >> of: aBlock against: anotherBlock [

	^ self new setFirst: aBlock second: anotherBlock
]

{ #category : 'accessing' }
ChMatch >> draws [

	^ draws
]

{ #category : 'accessing' }
ChMatch >> games [

	^ games
]

{ #category : 'initialization' }
ChMatch >> initialize [

	super initialize.
	games := OrderedCollection new.
	wins := draws := losses := 0
]

{ #category : 'accessing' }
ChMatch >> losses [

	^ losses
]

{ #category : 'playing' }
ChMatch >> play: anInteger [
	"Play this number of games more."

	anInteger timesRepeat: [ self playGame ]
]

{ #category : 'playing' }
ChMatch >> playGame [

	| isFirstWhite game outcome |
	isFirstWhite := games size even.
	game := ChGame new.
	[ (outcome := game position outcomeIfClaimed) isOver ] whileFalse: [
			| player |
			player := game position isWhiteToMove = isFirstWhite
				          ifTrue: [ first ]
				          ifFalse: [ second ].
			game play: (player value: game position) ].
	game result: outcome result.
	games add: game.
	outcome isDraw ifTrue: [ ^ draws := draws + 1 ].
	outcome winner = #white = isFirstWhite
		ifTrue: [ wins := wins + 1 ]
		ifFalse: [ losses := losses + 1 ]
]

{ #category : 'printing' }
ChMatch >> printOn: aStream [

	aStream << 'a ChMatch (' << self summary << ')'
]

{ #category : 'accessing' }
ChMatch >> score [
	"Answer the part of the points that the first player got. A draw is half a point."

	^ wins + (draws / 2) / games size
]

{ #category : 'initialization' }
ChMatch >> setFirst: aBlock second: anotherBlock [

	first := aBlock.
	second := anotherBlock
]

{ #category : 'accessing' }
ChMatch >> summary [

	^ '{1} won, {2} drawn, {3} lost' format: {
			  wins.
			  draws.
			  losses }
]

{ #category : 'accessing' }
ChMatch >> wins [
	"Answer how many games the first player won."

	^ wins
]
