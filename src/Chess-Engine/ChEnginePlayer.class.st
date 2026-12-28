"
I play with a chess engine that knows UCI, such as Stockfish:

	| player |
	player := ChEnginePlayer new elo: 1800.
	(player search: ChPosition initial) whenOver: [ :search |
		search bestMove traceCr.
		player quit ]

I start the engine at the first search, in the background, so nobody waits for it. The same engine then plays the whole game. Send `quit` at the end, or the program stays.

`elo:` limits the strength, for an engine that has the options UCI_LimitStrength and UCI_Elo. Without it, the engine plays as well as it can in `time`.

`program:` is the path of the engine. `ChEnginePlayer program:` sets it for the players to come. At first it is the path of Stockfish, when it is in one of the usual folders.
"
Class {
	#name : 'ChEnginePlayer',
	#superclass : 'ChPlayer',
	#instVars : [
		'program',
		'elo',
		'engine',
		'search',
		'mutex',
		'hasQuit'
	],
	#classInstVars : [
		'program'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'accessing' }
ChEnginePlayer class >> choiceOrder [

	^ 3
]

{ #category : 'accessing' }
ChEnginePlayer class >> choices [
	"The engine at a few strengths, and as strong as it can."

	^ (#( 1400 1800 2200 2600 ) collect: [ :elo | self new elo: elo ]) copyWith: self new
]

{ #category : 'private' }
ChEnginePlayer class >> findProgram [
	"An image that was started from a desktop does not know the folders of a shell, so look in those where Stockfish usually is."

	^ #( '/opt/homebrew/bin/stockfish' '/usr/local/bin/stockfish' '/usr/games/stockfish' '/usr/bin/stockfish' )
		  detect: [ :path | path asFileReference exists ]
		  ifNone: [ 'stockfish' ]
]

{ #category : 'accessing' }
ChEnginePlayer class >> program [
	"Answer the path of the engine that new players start."

	^ program ifNil: [ self findProgram ]
]

{ #category : 'accessing' }
ChEnginePlayer class >> program: aPath [

	program := aPath
]

{ #category : 'accessing' }
ChEnginePlayer >> elo: anInteger [

	elo := anInteger
]

{ #category : 'accessing' }
ChEnginePlayer >> engine [
	"Answer the engine that plays for me, or nil before the first search."

	^ engine
]

{ #category : 'initialization' }
ChEnginePlayer >> initialize [

	super initialize.
	program := self class program.
	mutex := Mutex new.
	hasQuit := false
]

{ #category : 'accessing' }
ChEnginePlayer >> limit [

	^ ChSearchLimit time: self time
]

{ #category : 'private' }
ChEnginePlayer >> limitStrength [

	elo ifNil: [ ^ self ].
	engine
		optionAt: 'UCI_LimitStrength' put: true;
		optionAt: 'UCI_Elo' put: elo
]

{ #category : 'accessing' }
ChEnginePlayer >> name [

	| engineName |
	engineName := program asFileReference basenameWithoutExtension capitalized.
	^ elo ifNil: [ engineName , ', full strength' ] ifNotNil: [
			  '{1}, Elo {2}' format: {
					  engineName.
					  elo } ]
]

{ #category : 'testing' }
ChEnginePlayer >> needsProgram [

	^ true
]

{ #category : 'private' }
ChEnginePlayer >> newEngine [

	^ ChUciEngine start: program
]

{ #category : 'accessing' }
ChEnginePlayer >> program [

	^ program
]

{ #category : 'accessing' }
ChEnginePlayer >> program: aPath [
	"Set the path of the engine. It has an effect until the first search."

	program := aPath
]

{ #category : 'playing' }
ChEnginePlayer >> quit [
	"The end of a program can take a moment, so wait for it in a process of its own. When the engine is still starting, the mutex makes this process wait for the start."

	hasQuit := true.
	self stop.
	[ mutex critical: [ engine ifNotNil: [ engine quit ] ] ] forkAt: Processor userSchedulingPriority named: 'Chess engine quit'
]

{ #category : 'playing' }
ChEnginePlayer >> search: aPosition [

	self stop.
	search := ChEnginePlayerSearch of: self in: aPosition.
	search start.
	^ search
]

{ #category : 'private' }
ChEnginePlayer >> startEngine [
	"An engine that cannot play as I want does not stay."

	engine := self newEngine.
	[ self limitStrength ]
		on: Error
		do: [ :error |
				engine quit.
				engine := nil.
				error pass ]
]

{ #category : 'private' }
ChEnginePlayer >> startedEngine [
	"Answer the engine, and start it the first time. This waits until the engine is ready."

	^ mutex critical: [
			  hasQuit ifTrue: [ ChEngineError signal: 'the player has left' ].
			  engine ifNil: [ self startEngine ].
			  engine ]
]

{ #category : 'playing' }
ChEnginePlayer >> stop [

	search ifNotNil: [ search stop ]
]

{ #category : 'accessing' }
ChEnginePlayer >> time [
	"How long the engine thinks for a move."

	^ 1 second
]
