"
I am a search of an engine in a position. `ChUciEngine` makes me and answers me at once, while the engine thinks:

	| search |
	search := engine analyse: ChPosition initial limit: ChSearchLimit none lines: 3.
	search lines. ""what the engine found up to now, best line first""
	search stop.
	search bestMove. ""waits for the end, then answers a ChMove""

`wait` and `bestMove` make only the process that sends them wait. The process of the user interface should not wait at all. It gives blocks instead:

	search whenChanged: [ :each | self showLines: each lines ].
	search whenOver: [ :each | self showMove: each bestMove ]

The blocks run in a process of their own, with the priority of user code.
"
Class {
	#name : 'ChSearch',
	#superclass : 'Object',
	#instVars : [
		'engine',
		'position',
		'limit',
		'lineCount',
		'lines',
		'bestMove',
		'errorText',
		'isOver',
		'over',
		'changedBlock',
		'overBlock',
		'isChangePending'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChSearch class >> of: anEngine in: aPosition limit: aLimit lines: anInteger [

	^ self new
		  setEngine: anEngine
		  position: aPosition
		  limit: aLimit
		  lineCount: anInteger
]

{ #category : 'private - engine' }
ChSearch >> addLine: aLine [
	"A line takes the place of the former one of its rank."

	lines := (lines reject: [ :each | each rank = aLine rank ]) copyWith: aLine.
	lines := lines sorted: [ :a :b | a rank <= b rank ].
	self noteChange
]

{ #category : 'accessing' }
ChSearch >> bestMove [
	"Wait for the end and answer the move that the engine would play. Answer nil when there is no legal move, or when the search was stopped before it began."

	self wait.
	^ bestMove
]

{ #category : 'private' }
ChSearch >> end [

	isOver := true.
	over signal.
	self noteOver
]

{ #category : 'private - engine' }
ChSearch >> endWithError: aString [

	errorText := aString.
	self end
]

{ #category : 'private - engine' }
ChSearch >> endWithMove: aMove [

	bestMove := aMove.
	self end
]

{ #category : 'private' }
ChSearch >> fork: aBlock [

	aBlock forkAt: Processor userSchedulingPriority named: 'Chess search listener'
]

{ #category : 'initialization' }
ChSearch >> initialize [

	super initialize.
	lines := #(  ).
	isOver := false.
	isChangePending := false.
	over := Semaphore new
]

{ #category : 'testing' }
ChSearch >> isOver [

	^ isOver
]

{ #category : 'accessing' }
ChSearch >> limit [

	^ limit
]

{ #category : 'accessing' }
ChSearch >> lineCount [
	"Answer how many lines the engine was asked for."

	^ lineCount
]

{ #category : 'accessing' }
ChSearch >> lines [
	"Answer the last line of each rank that the engine found, best one first. Do not wait."

	^ lines
]

{ #category : 'private' }
ChSearch >> noteChange [

	(changedBlock isNil or: [ isChangePending ]) ifTrue: [ ^ self ].
	isChangePending := true.
	self fork: [
		isChangePending := false.
		changedBlock value: self ]
]

{ #category : 'private' }
ChSearch >> noteOver [
	"The block can be given at the moment of the end. Take it away first, so it runs once."

	| block |
	block := overBlock.
	overBlock := nil.
	block ifNotNil: [ self fork: [ block value: self ] ]
]

{ #category : 'accessing' }
ChSearch >> position [

	^ position
]

{ #category : 'printing' }
ChSearch >> printOn: aStream [

	aStream << 'a ChSearch (' << position fen << ')'
]

{ #category : 'initialization' }
ChSearch >> setEngine: anEngine position: aPosition limit: aLimit lineCount: anInteger [

	engine := anEngine.
	position := aPosition.
	limit := aLimit.
	lineCount := anInteger
]

{ #category : 'running' }
ChSearch >> stop [
	"Ask the engine to end the search now, and answer at once. Its best move comes a moment later."

	engine stopSearch: self
]

{ #category : 'running' }
ChSearch >> wait [
	"Make the active process wait for the end. Signal ChEngineError when the engine failed."

	over
		wait;
		signal.
	errorText ifNotNil: [ ChEngineError signal: errorText ]
]

{ #category : 'running' }
ChSearch >> whenChanged: aBlock [
	"Evaluate the block with me when the engine finds more. When this happens faster than the block runs, the block sees only the last state."

	changedBlock := aBlock.
	lines ifNotEmpty: [ self noteChange ]
]

{ #category : 'running' }
ChSearch >> whenOver: aBlock [
	"Evaluate the block with me at the end, or now when I am over. After a failure, `bestMove` signals the error in the block."

	overBlock := aBlock.
	isOver ifTrue: [ self noteOver ]
]
