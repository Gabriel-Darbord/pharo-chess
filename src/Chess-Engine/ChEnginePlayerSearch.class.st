"
I am a search of `ChEnginePlayer`. My process starts the engine when needed, gives it the position and waits for its move. All this can take a moment, and the sender of `search:` does not wait for it.
"
Class {
	#name : 'ChEnginePlayerSearch',
	#superclass : 'ChMoveSearch',
	#instVars : [
		'player',
		'inner',
		'isStopped'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChEnginePlayerSearch class >> of: aPlayer in: aPosition [

	^ self new
		  setPlayer: aPlayer position: aPosition;
		  yourself
]

{ #category : 'private' }
ChEnginePlayerSearch >> askEngine [

	| engine |
	engine := player startedEngine.
	isStopped ifTrue: [ ^ nil ].
	inner := engine analyse: position limit: player limit lines: 1.
	isStopped ifTrue: [ inner stop ].
	^ inner bestMove
]

{ #category : 'private' }
ChEnginePlayerSearch >> errorClass [

	^ ChEngineError
]

{ #category : 'initialization' }
ChEnginePlayerSearch >> initialize [

	super initialize.
	isStopped := false
]

{ #category : 'private' }
ChEnginePlayerSearch >> run [

	[ self endWithMove: self askEngine ]
		on: Error
		do: [ :error | self endWithError: error messageText ]
]

{ #category : 'initialization' }
ChEnginePlayerSearch >> setPlayer: aPlayer position: aPosition [

	player := aPlayer.
	position := aPosition
]

{ #category : 'operations' }
ChEnginePlayerSearch >> start [

	[ self run ] forkAt: Processor userSchedulingPriority named: 'Chess engine player'
]

{ #category : 'running' }
ChEnginePlayerSearch >> stop [
	"The order matters: `run` looks at the flag after it has set the inner search."

	isStopped := true.
	inner ifNotNil: [ inner stop ]
]
