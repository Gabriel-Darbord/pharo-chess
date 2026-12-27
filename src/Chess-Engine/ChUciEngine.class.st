"
I am a chess engine that speaks UCI, such as Stockfish. I find a move to play, or analyse a position with several lines.

	ChUciEngine start: 'stockfish' during: [ :engine |
		engine bestMoveFor: ChPosition initial limit: (ChSearchLimit time: 100 milliSeconds) ]

`during:` ends the program after the block, whatever happens. Without it, send `quit`:

	| engine search |
	engine := ChUciEngine start: 'stockfish'.
	engine optionAt: 'Threads' put: 2.
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 3.
	search stop.
	search lines.
	engine quit

I never block the image. `start:` and `analyse:limit:lines:` answer at once. What must wait for the engine makes only its own process wait.

I do one search at a time: a new search stops the one before it. I tell the engine all the moves that led to the position, so it knows about repetitions.

When the program ends or does not answer in time, I kill it, and my searches end with a `ChEngineError`.

Internal representation:

- `state` is #new, #starting, #ready or #over.
- `searches` holds the search that the engine does, then those that wait for its end.
- A process of mine reads what the engine writes. It sleeps while there is nothing to wait for.
- `deadline` is the time at which the engine must have answered, or nil.
- `changes` holds the options to send before the next search, and `sent` the values that the engine has.
"
Class {
	#name : 'ChUciEngine',
	#superclass : 'Object',
	#instVars : [
		'connection',
		'timeout',
		'mutex',
		'state',
		'errorText',
		'ready',
		'wakeUp',
		'closed',
		'deadline',
		'name',
		'author',
		'options',
		'changes',
		'sent',
		'searches'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChUciEngine class >> on: aConnection [
	"Answer an engine that is not started yet."

	^ self new setConnection: aConnection
]

{ #category : 'instance creation' }
ChUciEngine class >> start: aCommand [
	"Start the program of an engine and answer it at once. Signal ChEngineError when the program does not start. The command is a path, or the name of a program that the shell would find. Send `quit` at the end."

	^ self start: aCommand arguments: #(  )
]

{ #category : 'instance creation' }
ChUciEngine class >> start: aCommand arguments: aCollection [

	^ (self on: (ChEngineProcess command: aCommand arguments: aCollection)) start
]

{ #category : 'instance creation' }
ChUciEngine class >> start: aCommand during: aBlock [
	"Answer the value of the block, and end the program in any case."

	| engine |
	engine := self start: aCommand.
	^ [ aBlock value: engine ] ensure: [ engine quit ]
]

{ #category : 'searching' }
ChUciEngine >> analyse: aPosition limit: aLimit lines: anInteger [
	"Answer at once a search that finds this number of lines of play. It stops the searches before it."

	| search |
	search := ChSearch of: self in: aPosition limit: aLimit lines: anInteger.
	mutex critical: [
		self isRunning ifFalse: [ ChEngineError signal: (errorText ifNil: [ 'the engine is not started' ]) ].
		searches copy do: [ :each | self stopSearch: each ].
		searches addLast: search.
		(state = #ready and: [ searches size = 1 ]) ifTrue: [ self beginSearch ] ].
	wakeUp signal.
	^ search
]

{ #category : 'accessing' }
ChUciEngine >> author [

	self waitUntilReady.
	^ author
]

{ #category : 'private - searching' }
ChUciEngine >> beginSearch [
	"Begin the first search that waits."

	| search |
	search := searches first.
	self
		sendNewGame;
		sendOptionsFor: search.
	connection
		send: (self orderFor: search position);
		send: search limit uci
]

{ #category : 'searching' }
ChUciEngine >> bestMoveFor: aPosition limit: aLimit [
	"Make the active process wait, and answer the move that the engine would play, or nil when there is none."

	^ (self analyse: aPosition limit: aLimit lines: 1) bestMove
]

{ #category : 'accessing' }
ChUciEngine >> connection [

	^ connection
]

{ #category : 'private - ending' }
ChUciEngine >> endWith: aString [
	"The process that reads closes the connection."

	self isRunning ifFalse: [ ^ self ].
	state := #over.
	errorText := aString.
	ready signal.
	searches do: [ :search | search endWithError: aString ].
	searches removeAll.
	wakeUp signal
]

{ #category : 'private - reading' }
ChUciEngine >> handleBestMove: aString [

	| search |
	(state = #ready and: [ searches isNotEmpty ]) ifFalse: [ ^ self ].
	deadline := nil.
	search := searches removeFirst.
	(#( '' '(none)' '0000' 'NULL' ) includes: aString)
		ifTrue: [ search endWithMove: nil ]
		ifFalse: [
			[ search endWithMove: (search position moveFromUci: aString) ]
				on: ChNotationError
				do: [ :error | search endWithError: 'the engine played a wrong move: ' , error problem ] ].
	searches ifNotEmpty: [ self beginSearch ]
]

{ #category : 'private - reading' }
ChUciEngine >> handleId: words [

	| text |
	words ifEmpty: [ ^ self ].
	text := ' ' join: words allButFirst.
	words first = 'name' ifTrue: [ name := text ].
	words first = 'author' ifTrue: [ author := text ]
]

{ #category : 'private - reading' }
ChUciEngine >> handleInfo: words [

	searches ifEmpty: [ ^ self ].
	(ChEngineLine fromInfo: words in: searches first position) ifNotNil: [ :line | searches first addLine: line ]
]

{ #category : 'private - reading' }
ChUciEngine >> handleLine: aLine [

	| words |
	words := aLine substrings.
	words ifEmpty: [ ^ self ].
	words first = 'info' ifTrue: [ ^ self handleInfo: words allButFirst ].
	words first = 'bestmove' ifTrue: [ ^ self handleBestMove: (words at: 2 ifAbsent: [ '' ]) ].
	words first = 'option' ifTrue: [ ^ self handleOption: (aLine trimLeft allButFirst: 6) ].
	words first = 'id' ifTrue: [ ^ self handleId: words allButFirst ].
	words first = 'uciok' ifTrue: [ self handleReady ]
]

{ #category : 'private - reading' }
ChUciEngine >> handleOption: aString [

	| option |
	option := ChUciOption fromText: aString.
	options at: option name put: option
]

{ #category : 'private - reading' }
ChUciEngine >> handleReady [

	state = #starting ifFalse: [ ^ self ].
	state := #ready.
	deadline := nil.
	ready signal.
	searches ifNotEmpty: [ self beginSearch ]
]

{ #category : 'initialization' }
ChUciEngine >> initialize [

	super initialize.
	state := #new.
	timeout := 10 seconds.
	name := author := ''.
	mutex := Mutex new.
	ready := Semaphore new.
	wakeUp := Semaphore new.
	closed := Semaphore new.
	options := OrderedDictionary new.
	changes := OrderedDictionary new.
	sent := Dictionary new.
	searches := OrderedCollection new
]

{ #category : 'private - reading' }
ChUciEngine >> isIdle [

	^ mutex critical: [ state = #ready and: [ searches isEmpty ] ]
]

{ #category : 'private - ending' }
ChUciEngine >> isLate [

	^ deadline isNotNil and: [ DateAndTime now > deadline ]
]

{ #category : 'testing' }
ChUciEngine >> isRunning [

	^ #( #starting #ready ) includes: state
]

{ #category : 'accessing' }
ChUciEngine >> name [
	"Wait until the engine has started, and answer its name."

	self waitUntilReady.
	^ name
]

{ #category : 'searching' }
ChUciEngine >> newGame [
	"Tell the engine that the next search is about another game, so it forgets what it learnt."

	mutex critical: [ changes at: #newGame put: true ]
]

{ #category : 'accessing' }
ChUciEngine >> optionAt: aName put: aValue [
	"Set an option of the engine from the next search on. Give nil to a button. Signal ChEngineError when the engine has no such option or cannot give it this value."

	| option |
	option := self options at: aName ifAbsent: [
		          ChEngineError signal: ('{1} has no option {2}' format: {
				           name.
				           aName printString }) ].
	mutex critical: [ changes at: aName put: (option textOf: aValue) ]
]

{ #category : 'accessing' }
ChUciEngine >> options [
	"Wait until the engine has started, and answer its options by name."

	self waitUntilReady.
	^ options
]

{ #category : 'private - searching' }
ChUciEngine >> orderFor: aPosition [
	"UCI has no move that passes the turn, so the moves start after the last one."

	| first texts |
	texts := OrderedCollection new.
	first := aPosition.
	[ first previous isNil or: [ first lastMove isNull ] ] whileFalse: [
		texts addFirst: (first previous uciOf: first lastMove).
		first := first previous ].
	^ String streamContents: [ :stream |
		  stream << 'position fen ' << first fen.
		  texts ifNotEmpty: [ stream << ' moves' ].
		  texts do: [ :text | stream << ' ' << text ] ]
]

{ #category : 'printing' }
ChUciEngine >> printOn: aStream [

	aStream << 'a ChUciEngine (' << name << ' ' << state << ')'
]

{ #category : 'running' }
ChUciEngine >> quit [
	"End the program, and answer when it has ended. A search that is not over ends with an error."

	state = #new ifTrue: [ ^ self ].
	mutex critical: [
		self isRunning ifTrue: [
			connection send: 'quit'.
			self endWith: 'the engine has quit' ] ].
	closed
		wait;
		signal
]

{ #category : 'private - reading' }
ChUciEngine >> readLines [
	"Answer whether there was something to read. Ask first whether the engine lives, so its last words are not lost."

	| isAlive lines |
	self isRunning ifFalse: [ ^ false ].
	isAlive := connection isAlive.
	lines := connection nextLines.
	lines do: [ :line | self handleLine: line ].
	lines ifNotEmpty: [ ^ true ].
	isAlive ifFalse: [ self endWith: 'the engine has ended by itself' ].
	self isLate ifTrue: [ self endWith: 'the engine did not answer in time' ].
	^ false
]

{ #category : 'private - reading' }
ChUciEngine >> run [
	"Read until the end. Whatever ends this process, the program ends too."

	[ [ self isRunning ] whileTrue: [ self step ] ] ensure: [
		mutex critical: [ self endWith: 'the reader of the engine was ended' ].
		connection close.
		closed signal ]
]

{ #category : 'private - searching' }
ChUciEngine >> sendNewGame [

	changes removeKey: #newGame ifAbsent: [ ^ self ].
	connection send: 'ucinewgame'
]

{ #category : 'private - searching' }
ChUciEngine >> sendOption: aName value: aString [
	"A button has no value, and is pressed each time."

	| isButton |
	isButton := (options at: aName) type = 'button'.
	(isButton not and: [ (sent at: aName ifAbsent: [ nil ]) = aString ]) ifTrue: [ ^ self ].
	sent at: aName put: aString.
	connection send: (String streamContents: [ :stream |
			 stream << 'setoption name ' << aName.
			 isButton ifFalse: [ stream << ' value ' << aString ] ])
]

{ #category : 'private - searching' }
ChUciEngine >> sendOptionsFor: aSearch [

	(options includesKey: 'MultiPV') ifTrue: [ changes at: 'MultiPV' put: aSearch lineCount asString ].
	(options includesKey: 'UCI_Chess960') ifTrue: [ changes at: 'UCI_Chess960' put: aSearch position isChess960 asString ].
	changes keysAndValuesDo: [ :optionName :text | self sendOption: optionName value: text ].
	changes removeAll
]

{ #category : 'initialization' }
ChUciEngine >> setConnection: aConnection [

	connection := aConnection
]

{ #category : 'private - ending' }
ChUciEngine >> setDeadline [

	deadline := DateAndTime now + timeout
]

{ #category : 'running' }
ChUciEngine >> start [
	"Answer at once. The first search begins when the engine is ready."

	state = #new ifFalse: [ ChEngineError signal: 'the engine was started already' ].
	connection open.
	state := #starting.
	self setDeadline.
	connection send: 'uci'.
	[ self run ] forkAt: Processor userInterruptPriority named: 'Chess engine reader'
]

{ #category : 'private - reading' }
ChUciEngine >> step [
	"Sleep while the engine has nothing to say. Else, handle what it wrote, or look again a moment later."

	| hasRead |
	self isIdle ifTrue: [ wakeUp wait ].
	hasRead := mutex critical: [ self readLines ].
	hasRead ifFalse: [ 5 milliSeconds wait ]
]

{ #category : 'searching' }
ChUciEngine >> stopSearch: aSearch [
	"A search that waits for its turn ends without a move."

	mutex critical: [
		(searches includes: aSearch) ifFalse: [ ^ self ].
		(state = #ready and: [ searches first == aSearch ])
			ifTrue: [
				deadline ifNil: [
					self setDeadline.
					connection send: 'stop' ] ]
			ifFalse: [
				searches remove: aSearch.
				aSearch endWithMove: nil ] ]
]

{ #category : 'accessing' }
ChUciEngine >> timeout: aDuration [
	"Set how long the engine may take to start and to stop a search. It is 10 seconds at first."

	timeout := aDuration
]

{ #category : 'running' }
ChUciEngine >> waitUntilReady [
	"Make the active process wait. Signal ChEngineError when the engine failed."

	state = #new ifTrue: [ ChEngineError signal: 'the engine is not started' ].
	ready
		wait;
		signal.
	errorText ifNotNil: [ ChEngineError signal: errorText ]
]
