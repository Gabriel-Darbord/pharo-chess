"
I test the player that uses an engine, with a connection that stands for the engine. For example, I check that a player that has left starts no program.
"
Class {
	#name : 'ChEnginePlayerTest',
	#superclass : 'TestCase',
	#instVars : [
		'player'
	],
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'helpers' }
ChEnginePlayerTest >> letTheEngineLimitItsStrength [

	player connection
		at: 'uci'
		answer:
			#( 'option name UCI_LimitStrength type check default false' 'option name UCI_Elo type spin default 1320 min 1320 max 3190'
			   'uciok' )
]

{ #category : 'running' }
ChEnginePlayerTest >> setUp [

	super setUp.
	player := ChFakeEnginePlayer new.
	player connection at: 'go movetime 1000' answer: #( 'bestmove e2e4' )
]

{ #category : 'running' }
ChEnginePlayerTest >> tearDown [

	player quit.
	super tearDown
]

{ #category : 'tests' }
ChEnginePlayerTest >> testChoices [

	self
		assertCollection: (ChEnginePlayer choices collect: [ :each | each name ])
		hasSameElements:
			(#( '1400' '1800' '2200' '2600' ) collect: [ :elo | ChEnginePlayer new name copyReplaceAll: 'full strength' with: 'Elo ' , elo ])
			, { ChEnginePlayer new name }
]

{ #category : 'tests' }
ChEnginePlayerTest >> testElo [

	self letTheEngineLimitItsStrength.
	player elo: 1800.
	(player search: ChPosition initial) wait.
	self
		assertCollection: player connection orders
		includesAll: #( 'setoption name UCI_LimitStrength value true' 'setoption name UCI_Elo value 1800' )
]

{ #category : 'tests' }
ChEnginePlayerTest >> testEngineWithoutElo [
	"It would play with its full strength, so it does not play."

	player elo: 1800.
	self should: [ (player search: ChPosition initial) bestMove ] raise: ChEngineError.
	self assert: player engine isNil.
	self deny: player connection isAlive
]

{ #category : 'tests' }
ChEnginePlayerTest >> testOneEngineForTheGame [

	| engine |
	(player search: ChPosition initial) wait.
	engine := player engine.
	(player search: ChPosition initial) wait.
	self assert: player engine identicalTo: engine
]

{ #category : 'tests' }
ChEnginePlayerTest >> testProgramThatDoesNotExist [

	| search |
	search := (ChEnginePlayer new
		           program: '/no/such/program';
		           yourself) search: ChPosition initial.
	self should: [ search bestMove ] raise: ChEngineError
]

{ #category : 'tests' }
ChEnginePlayerTest >> testQuit [

	| limit |
	(player search: ChPosition initial) wait.
	player quit.
	limit := DateAndTime now + 5 seconds.
	[ player connection isAlive ] whileTrue: [
			self assert: DateAndTime now < limit.
			5 milliSeconds wait ].
	self should: [ (player search: ChPosition initial) bestMove ] raise: ChEngineError
]

{ #category : 'tests' }
ChEnginePlayerTest >> testSearch [

	self assert: player engine isNil.
	self assert: (player search: ChPosition initial) bestMove equals: (ChMove from: 'e2' to: 'e4').
	self assert: player engine isRunning
]

{ #category : 'tests' }
ChEnginePlayerTest >> testStop [

	| search |
	player connection
		at: 'go movetime 1000' answer: #(  );
		at: 'stop' answer: #( 'bestmove d2d4' ).
	search := player search: ChPosition initial.
	[ player connection orders includes: 'go movetime 1000' ] whileFalse: [ 5 milliSeconds wait ].
	player stop.
	self assert: search bestMove equals: (ChMove from: 'd2' to: 'd4')
]
