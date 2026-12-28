"
I test the client with real programs, and check that none is left at the end. For example, I play a game against Stockfish until it is over.

The tests with an engine use the program that the environment variable `CHESS_ENGINE` names. They are skipped when it is not set.
"
Class {
	#name : 'ChEngineProcessTest',
	#superclass : 'TestCase',
	#instVars : [
		'engine'
	],
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'asserting' }
ChEngineProcessTest >> assertEnded: aConnection [
	"Signal 0 reaches a process only while the system still knows it."

	self deny: aConnection isAlive.
	self
		should: [ OSSVMProcess vmProcess systemAccessor kill: aConnection pid signal: 0 ]
		raise: Error
		whoseDescriptionIncludes: 'kill()'
		description: 'the system still knows the program'
]

{ #category : 'helpers' }
ChEngineProcessTest >> startEngine [

	| command |
	command := OSEnvironment current at: 'CHESS_ENGINE' ifAbsent: [ self skip: 'CHESS_ENGINE does not name an engine' ].
	engine := ChUciEngine start: command
]

{ #category : 'running' }
ChEngineProcessTest >> tearDown [

	engine ifNotNil: [ engine quit ].
	super tearDown
]

{ #category : 'tests - engine' }
ChEngineProcessTest >> testChess960GameOfTheEngine [

	| position limit |
	self startEngine.
	position := ChPosition chess960: 0.
	limit := ChSearchLimit nodes: 200.
	60 timesRepeat: [
		position outcome isOver ifFalse: [ position := position play: (engine bestMoveFor: position limit: limit) ] ].
	self assert: position moves size > 4
]

{ #category : 'tests - engine' }
ChEngineProcessTest >> testGameUntilItsEnd [
	"The engine plays White against somebody who plays the first legal move each time."

	| game limit |
	self startEngine.
	game := ChGame new.
	limit := ChSearchLimit nodes: 2000.
	[ game position outcome isOver ] whileFalse: [
		game play: (game position isWhiteToMove
				 ifTrue: [ engine bestMoveFor: game position limit: limit ]
				 ifFalse: [ game position legalMoves first ]) ].
	self assert: game position outcome result equals: '1-0'.
	engine quit.
	self assertEnded: engine connection
]

{ #category : 'tests - engine' }
ChEngineProcessTest >> testImageGoesOnDuringAnAnalysis [

	| search count |
	self startEngine.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 3.
	count := 0.
	[ search lines size = 3 or: [ count > 1000 ] ] whileFalse: [
		count := count + 1.
		10 milliSeconds wait ].
	self assert: count > 0.
	self assert: (search lines collect: [ :line | line rank ]) equals: #( 1 2 3 ).
	self deny: search isOver.
	search stop.
	self assert: (ChPosition initial isLegal: search bestMove)
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testLinesInPieces [
	"A line can come in several parts, and Windows ends it with two characters."

	| connection lines |
	connection := ChEngineProcess command: 'sh' arguments: #( '-c' 'printf "one\r\ntw"; sleep 0.2; printf "o\nthree"' ).
	connection open.
	lines := OrderedCollection new.
	[ connection isAlive ] whileTrue: [
		lines addAll: connection nextLines.
		10 milliSeconds wait ].
	lines addAll: connection nextLines.
	connection close.
	self assertCollection: lines equals: #( 'one' 'two' ) asOrderedCollection
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testLinesWithAccents [
	"The two bytes of a character can come apart. The last line is Latin-1, not UTF-8."

	| connection lines name |
	name := 'J*r' copyReplaceAll: '*' with: (Character value: 233) asString.
	connection := ChEngineProcess command: 'sh' arguments: #( '-c' 'printf "J\303"; sleep 0.2; printf "\251r\nJ\351r\n"' ).
	connection open.
	lines := OrderedCollection new.
	[ connection isAlive ] whileTrue: [
			lines addAll: connection nextLines.
			10 milliSeconds wait ].
	lines addAll: connection nextLines.
	connection close.
	self assert: lines asArray equals: {
			name.
			name }
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testOptionWithAnAccentIsSentBack [
	"The program plays e2e4 when it receives the bytes that it wrote."

	| accent style |
	accent := (Character value: 233) asString.
	engine := ChUciEngine on: (ChEngineProcess command: 'sh' arguments: {
				           '-c'.
				           (' ' join:
					            #( 'style=$(printf "\303\251l"); move=d2d4;' 'while read -r line; do case "$line" in'
					               'uci) echo "id name $style"; echo "option name Style type combo default $style var $style var b"; echo uciok;;'
					               'isready) echo readyok;;' '"setoption name Style value $style") move=e2e4;;'
					               'go*) echo "bestmove $move";;' 'quit) exit;;' 'esac; done' )) }).
	engine start.
	self assert: engine name equals: (accent copyWith: $l).
	style := engine options at: 'Style'.
	self assert: style choices asArray equals: {
			(accent copyWith: $l).
			'b' }.
	engine optionAt: 'Style' put: style default.
	self assert: (engine bestMoveFor: ChPosition initial limit: (ChSearchLimit depth: 1)) uci equals: 'e2e4'
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testProgramThatDoesNotEndIsKilled [

	engine := ChUciEngine on: (ChEngineProcess command: 'sleep' arguments: #( '60' )).
	engine timeout: 100 milliSeconds.
	engine start.
	self should: [ engine waitUntilReady ] raise: ChEngineError.
	engine quit.
	self assertEnded: engine connection
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testProgramThatDoesNotExist [

	self should: [ ChUciEngine start: '/no/such/program' ] raise: ChEngineError
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testProgramThatEnds [

	engine := ChUciEngine start: 'true'.
	self
		should: [ engine waitUntilReady ]
		raise: ChEngineError
		withExceptionDo: [ :error | self assert: error messageText equals: 'the engine has ended by itself' ].
	engine quit.
	self assertEnded: engine connection
]

{ #category : 'tests - engine' }
ChEngineProcessTest >> testQuitDuringASearch [

	self startEngine.
	engine analyse: ChPosition initial limit: ChSearchLimit none lines: 1.
	engine quit.
	self assertEnded: engine connection
]

{ #category : 'tests - programs' }
ChEngineProcessTest >> testVmDoesNotHandleTheSignalOfAnEnd [
	"The handler of the VM can block the whole image. The index 0 means that no semaphore waits for the signal."

	| accessor |
	engine := ChUciEngine start: 'true'.
	accessor := OSSVMProcess vmProcess systemAccessor.
	self assert: (accessor primSemaIndexFor: accessor primSigChldNumber) equals: 0
]
