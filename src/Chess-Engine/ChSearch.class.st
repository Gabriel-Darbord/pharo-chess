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
	#superclass : 'ChMoveSearch',
	#instVars : [
		'engine',
		'limit',
		'lineCount',
		'lines',
		'changedBlock',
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

{ #category : 'private' }
ChSearch >> errorClass [

	^ ChEngineError
]

{ #category : 'initialization' }
ChSearch >> initialize [

	super initialize.
	lines := #(  ).
	isChangePending := false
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
ChSearch >> whenChanged: aBlock [
	"Evaluate the block with me when the engine finds more. When this happens faster than the block runs, the block sees only the last state."

	changedBlock := aBlock.
	lines ifNotEmpty: [ self noteChange ]
]
