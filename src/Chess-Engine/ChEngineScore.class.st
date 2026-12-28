"
I am what an engine thinks of a position, seen from one side. I am either a number of hundredths of a pawn or a number of moves before mate.

	(ChEngineScore centipawns: 35) printString. ""'+0.35'""
	(ChEngineScore mateIn: 3) printString. ""'#3', this side mates in three moves""
	(ChEngineScore mateIn: -2) printString. ""'#-2', this side is mated in two moves""
	(ChEngineScore centipawns: 35) negated. ""the same, seen from the other side""
"
Class {
	#name : 'ChEngineScore',
	#superclass : 'Object',
	#instVars : [
		'centipawns',
		'mateIn'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChEngineScore class >> centipawns: anInteger [

	^ self new setCentipawns: anInteger mateIn: nil
]

{ #category : 'instance creation' }
ChEngineScore class >> mateIn: anInteger [

	^ self new setCentipawns: nil mateIn: anInteger
]

{ #category : 'comparing' }
ChEngineScore >> = anObject [

	^ self class = anObject class and: [ centipawns = anObject centipawns and: [ mateIn = anObject mateIn ] ]
]

{ #category : 'accessing' }
ChEngineScore >> centipawns [
	"Answer hundredths of a pawn, or nil when a mate was found."

	^ centipawns
]

{ #category : 'comparing' }
ChEngineScore >> hash [

	^ centipawns hash bitXor: mateIn hash
]

{ #category : 'testing' }
ChEngineScore >> isMate [

	^ mateIn isNotNil
]

{ #category : 'accessing' }
ChEngineScore >> mateIn [
	"Answer a positive number when this side mates, a negative one when it is mated, or nil when no mate was found."

	^ mateIn
]

{ #category : 'converting' }
ChEngineScore >> negated [

	^ self isMate
		  ifTrue: [ self class mateIn: mateIn negated ]
		  ifFalse: [ self class centipawns: centipawns negated ]
]

{ #category : 'printing' }
ChEngineScore >> printOn: aStream [

	| hundredths |
	self isMate ifTrue: [ ^ aStream << '#' << mateIn asString ].
	hundredths := centipawns abs.
	centipawns = 0 ifFalse: [
		aStream nextPut: (centipawns > 0
				 ifTrue: [ $+ ]
				 ifFalse: [ $- ]) ].
	aStream << (hundredths // 100) asString << '.' << (hundredths \\ 100 printPaddedWith: $0 to: 2)
]

{ #category : 'initialization' }
ChEngineScore >> setCentipawns: anInteger mateIn: aCount [

	centipawns := anInteger.
	mateIn := aCount
]
