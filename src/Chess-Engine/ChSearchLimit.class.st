"
I tell an engine when to end a search by itself.

	ChSearchLimit time: 500 milliSeconds.
	ChSearchLimit depth: 12.
	ChSearchLimit nodes: 100000.
	ChSearchLimit whiteTime: 5 minutes blackTime: 4 minutes.
	ChSearchLimit none. ""search until it is stopped""

Limits can be put together, and the first one that is reached ends the search:

	(ChSearchLimit time: 10 seconds) depth: 30

With the time of both clocks, the engine decides itself how long it thinks.
"
Class {
	#name : 'ChSearchLimit',
	#superclass : 'Object',
	#instVars : [
		'words'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChSearchLimit class >> depth: anInteger [

	^ self new depth: anInteger
]

{ #category : 'instance creation' }
ChSearchLimit class >> mate: anInteger [
	"Search for a mate in this number of moves."

	^ self new mate: anInteger
]

{ #category : 'instance creation' }
ChSearchLimit class >> nodes: anInteger [

	^ self new nodes: anInteger
]

{ #category : 'instance creation' }
ChSearchLimit class >> none [
	"The search goes on until it is stopped."

	^ self new
]

{ #category : 'instance creation' }
ChSearchLimit class >> time: aDuration [

	^ self new time: aDuration
]

{ #category : 'instance creation' }
ChSearchLimit class >> whiteTime: aDuration blackTime: anotherDuration [
	"Give the time that is left on both clocks."

	^ self new whiteTime: aDuration blackTime: anotherDuration
]

{ #category : 'accessing' }
ChSearchLimit >> depth: anInteger [

	words at: 'depth' put: anInteger
]

{ #category : 'initialization' }
ChSearchLimit >> initialize [

	super initialize.
	words := OrderedDictionary new
]

{ #category : 'accessing' }
ChSearchLimit >> mate: anInteger [

	words at: 'mate' put: anInteger
]

{ #category : 'private' }
ChSearchLimit >> milliSecondsOf: aDuration [
	"An engine could take a time of 0 for no limit."

	^ aDuration asMilliSeconds max: 1
]

{ #category : 'accessing' }
ChSearchLimit >> movesToGo: anInteger [
	"Give the number of moves before the clocks get more time."

	words at: 'movestogo' put: anInteger
]

{ #category : 'accessing' }
ChSearchLimit >> nodes: anInteger [

	words at: 'nodes' put: anInteger
]

{ #category : 'printing' }
ChSearchLimit >> printOn: aStream [

	aStream << 'a ChSearchLimit (' << self uci << ')'
]

{ #category : 'accessing' }
ChSearchLimit >> time: aDuration [
	"Use this time for the search."

	words at: 'movetime' put: (self milliSecondsOf: aDuration)
]

{ #category : 'converting' }
ChSearchLimit >> uci [
	"Answer the order that starts a search."

	words ifEmpty: [ ^ 'go infinite' ].
	^ String streamContents: [ :stream |
		  stream << 'go'.
		  words keysAndValuesDo: [ :word :value | stream << ' ' << word << ' ' << value asString ] ]
]

{ #category : 'accessing' }
ChSearchLimit >> whiteIncrement: aDuration blackIncrement: anotherDuration [
	"Give the time that each side wins with a move."

	words
		at: 'winc' put: (self milliSecondsOf: aDuration);
		at: 'binc' put: (self milliSecondsOf: anotherDuration)
]

{ #category : 'accessing' }
ChSearchLimit >> whiteTime: aDuration blackTime: anotherDuration [

	words
		at: 'wtime' put: (self milliSecondsOf: aDuration);
		at: 'btime' put: (self milliSecondsOf: anotherDuration)
]
