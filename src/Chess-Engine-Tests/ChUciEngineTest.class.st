"
I test the client of engines with a connection that stands for an engine, so I need no program. For example, I check that a new search stops the one before it.
"
Class {
	#name : 'ChUciEngineTest',
	#superclass : 'TestCase',
	#instVars : [
		'connection',
		'engine'
	],
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'running' }
ChUciEngineTest >> setUp [

	super setUp.
	connection := ChFakeConnection new.
	engine := ChUciEngine on: connection
]

{ #category : 'helpers' }
ChUciEngineTest >> stopAnswers: aMove [

	connection at: 'stop' answer: { 'bestmove ' , aMove }
]

{ #category : 'running' }
ChUciEngineTest >> tearDown [

	engine quit.
	super tearDown
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testBestMove [

	connection at: 'go movetime 100' answer: #( 'info depth 1 multipv 1 score cp 20 pv e7e5' 'bestmove e7e5 ponder g1f3' ).
	engine start.
	self
		assert: (engine bestMoveFor: (ChPosition initial playSan: 'e4') limit: (ChSearchLimit time: 100 milliSeconds))
		equals: (ChMove from: #e7 to: #e5).
	self assertCollection: connection orders equals: #( 'uci' 'setoption name MultiPV value 1'
		   'position fen rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1 moves e2e4' 'go movetime 100' ) asOrderedCollection
]

{ #category : 'tests - options' }
ChUciEngineTest >> testChess960IsToldToTheEngine [

	connection at: 'uci' answer: #( 'option name UCI_Chess960 type check default false' 'uciok' ).
	connection at: 'go depth 1' answer: #( 'bestmove e1h1' ).
	engine start.
	engine bestMoveFor: (ChPosition fromFen: '4k3/8/8/8/8/8/8/4K2R w K - 0 1') asChess960 limit: (ChSearchLimit depth: 1).
	self assert: (connection orders includes: 'setoption name UCI_Chess960 value true')
]

{ #category : 'tests - failures' }
ChUciEngineTest >> testEngineThatDoesNotStop [

	| search |
	engine start.
	engine waitUntilReady.
	engine timeout: 50 milliSeconds.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	search stop.
	self
		should: [ search bestMove ]
		raise: ChEngineError
		withExceptionDo: [ :error | self assert: error messageText equals: 'the engine did not answer in time' ]
]

{ #category : 'tests - failures' }
ChUciEngineTest >> testEngineThatEnds [

	| search |
	engine start.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	connection close.
	self should: [ search bestMove ] raise: ChEngineError.
	self should: [ engine bestMoveFor: ChPosition initial limit: ChSearchLimit none ] raise: ChEngineError.
	self deny: engine isRunning
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testListeners [

	| changes ends |
	changes := 0.
	ends := 0.
	connection at: 'go infinite' answer: #( 'info depth 1 score cp 20 pv e2e4' ).
	self stopAnswers: 'e2e4'.
	engine start.
	(engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1)
		whenChanged: [ :search | changes := changes + search lines size ];
		whenOver: [ :search | search bestMove ifNotNil: [ ends := ends + 1 ] ].
	self waitUntil: [ changes > 0 ].
	self assert: ends equals: 0.
	engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	self waitUntil: [ ends = 1 ]
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testMovesStartAfterANullMove [

	connection at: 'go depth 1' answer: #( 'bestmove (none)' ).
	engine start.
	engine bestMoveFor: (ChPosition initial playAllSan: 'e4 -- d4') limit: (ChSearchLimit depth: 1).
	self assert: (connection orders at: 3) equals: 'position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 1 2 moves d2d4'
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testNewSearchStopsTheOthers [

	| first second third |
	self stopAnswers: 'e2e4'.
	connection at: 'go depth 1' answer: #( 'bestmove d2d4' ).
	engine start.
	engine waitUntilReady.
	first := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	second := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	third := engine analyse: ChPosition initial limit: (ChSearchLimit depth: 1) lines: 1.
	self assert: third bestMove equals: (ChMove from: #d2 to: #d4).
	self assert: first bestMove equals: (ChMove from: #e2 to: #e4).
	self assert: second isOver
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testNoMoveWhenTheGameIsOver [

	connection at: 'go depth 1' answer: #( 'info depth 0 score mate 0' 'bestmove (none)' ).
	engine start.
	self assert: (engine bestMoveFor: (ChPosition initial playAllSan: 'f3 e5 g4 Qh4') limit: (ChSearchLimit depth: 1)) isNil
]

{ #category : 'tests - options' }
ChUciEngineTest >> testOptionsAreSentWithTheNextSearch [

	connection at: 'go depth 1' answer: #( 'bestmove e2e4' ).
	engine start.
	engine
		optionAt: 'Hash' put: 64;
		optionAt: 'Clear Hash' put: nil;
		newGame.
	2 timesRepeat: [ engine bestMoveFor: ChPosition initial limit: (ChSearchLimit depth: 1) ].
	self assertCollection: (connection orders reject: [ :order | order beginsWith: 'position' ]) equals: #( 'uci' 'ucinewgame' 'setoption name Hash value 64'
		   'setoption name Clear Hash' 'setoption name MultiPV value 1' 'go depth 1' 'go depth 1' ) asOrderedCollection
]

{ #category : 'tests - failures' }
ChUciEngineTest >> testProgramThatIsNoEngine [

	connection at: 'uci' answer: #( 'command not found: uci' ).
	engine timeout: 50 milliSeconds.
	engine start.
	self should: [ engine name ] raise: ChEngineError.
	self deny: engine isRunning
]

{ #category : 'tests - failures' }
ChUciEngineTest >> testQuitDuringASearch [

	| search |
	engine start.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	engine quit.
	self should: [ search bestMove ] raise: ChEngineError
]

{ #category : 'tests - starting' }
ChUciEngineTest >> testQuitEndsTheConnection [

	engine start.
	engine waitUntilReady.
	engine quit.
	self assert: connection orders last equals: 'quit'.
	self deny: connection isAlive.
	self deny: engine isRunning
]

{ #category : 'tests - searching' }
ChUciEngineTest >> testSeveralLines [

	| search |
	connection at: 'go infinite' answer: #( 'info depth 1 multipv 1 score cp 20 pv e2e4' 'info depth 1 multipv 2 score cp 10 pv d2d4'
		   'info depth 2 currmove e2e4 currmovenumber 1' 'info string pv is not here' 'info depth 2 multipv 1 score cp 25 pv g1f3 g8f6' ).
	self stopAnswers: 'g1f3'.
	engine start.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 2.
	self waitUntil: [ search lines size = 2 and: [ search lines first depth = 2 ] ].
	self deny: search isOver.
	self assert: (search lines collect: [ :line | line sanText ]) equals: #( '1. Nf3 Nf6' '1. d4' ).
	search stop.
	self assert: search bestMove equals: (ChMove from: #g1 to: #f3).
	self assert: (connection orders includes: 'setoption name MultiPV value 2')
]

{ #category : 'tests - starting' }
ChUciEngineTest >> testStart [

	engine start.
	self assert: engine name equals: 'Some engine'.
	self assert: engine author equals: 'Somebody'.
	self assert: engine options keys asArray equals: #( 'MultiPV' 'Hash' 'Clear Hash' ).
	self assert: engine isRunning
]

{ #category : 'tests - starting' }
ChUciEngineTest >> testStartTwiceIsRefused [

	engine start.
	self should: [ engine start ] raise: ChEngineError
]

{ #category : 'tests - starting' }
ChUciEngineTest >> testUseBeforeStartIsRefused [

	self should: [ engine name ] raise: ChEngineError.
	self should: [ engine bestMoveFor: ChPosition initial limit: ChSearchLimit none ] raise: ChEngineError
]

{ #category : 'tests - failures' }
ChUciEngineTest >> testWrongMoveOfTheEngine [

	connection at: 'go depth 1' answer: #( 'bestmove e2e5' ).
	engine start.
	self should: [ engine bestMoveFor: ChPosition initial limit: (ChSearchLimit depth: 1) ] raise: ChEngineError.
	self assert: engine isRunning
]

{ #category : 'tests - options' }
ChUciEngineTest >> testWrongOptionsAreRefused [

	engine start.
	self should: [ engine optionAt: 'Colour' put: 1 ] raise: ChEngineError.
	self should: [ engine optionAt: 'Hash' put: 0 ] raise: ChEngineError.
	self should: [ engine optionAt: 'Hash' put: 'much' ] raise: ChEngineError
]

{ #category : 'helpers' }
ChUciEngineTest >> waitUntil: aBlock [

	| end |
	end := DateAndTime now + 5 seconds.
	[ aBlock value ] whileFalse: [
		self assert: DateAndTime now < end description: 'this took more than 5 seconds'.
		5 milliSeconds wait ]
]
