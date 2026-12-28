"
I am the search of a move to play in a position. The one who thinks, an engine or the opponent in Pharo, makes one of my subclasses and answers it at once. The thinking goes on in the background:

	search := opponent search: ChPosition initial.
	search whenOver: [ :each | self showMove: each bestMove ].
	search stop. ""do not think longer""
	search bestMove. ""wait for the end, then answer a ChMove""

`wait` and `bestMove` make only the process that sends them wait. The process of the user interface should not wait: it gives a block to `whenOver:`. The block runs in a process of its own, with the priority of user code.

My subclasses say how to `stop`, and send `endWithMove:` or `endWithError:` once, at the end.
"
Class {
	#name : 'ChMoveSearch',
	#superclass : 'Object',
	#instVars : [
		'position',
		'bestMove',
		'errorText',
		'isOver',
		'over',
		'overBlock'
	],
	#category : 'Chess-Core-Players',
	#package : 'Chess-Core',
	#tag : 'Players'
}

{ #category : 'accessing' }
ChMoveSearch >> bestMove [
	"Wait for the end and answer the move to play. Answer nil when there is no legal move, or when the search was stopped before it began."

	self wait.
	^ bestMove
]

{ #category : 'private' }
ChMoveSearch >> end [

	isOver := true.
	over signal.
	self noteOver
]

{ #category : 'private' }
ChMoveSearch >> endWithError: aString [

	errorText := aString.
	self end
]

{ #category : 'private' }
ChMoveSearch >> endWithMove: aMove [

	bestMove := aMove.
	self end
]

{ #category : 'private' }
ChMoveSearch >> errorClass [

	^ ChError
]

{ #category : 'private' }
ChMoveSearch >> fork: aBlock [

	aBlock forkAt: Processor userSchedulingPriority named: 'Chess search listener'
]

{ #category : 'initialization' }
ChMoveSearch >> initialize [

	super initialize.
	isOver := false.
	over := Semaphore new
]

{ #category : 'testing' }
ChMoveSearch >> isOver [

	^ isOver
]

{ #category : 'private' }
ChMoveSearch >> noteOver [
	"The block can be given at the moment of the end. Take it away first, so it runs once."

	| block |
	block := overBlock.
	overBlock := nil.
	block ifNotNil: [ self fork: [ block value: self ] ]
]

{ #category : 'accessing' }
ChMoveSearch >> position [

	^ position
]

{ #category : 'printing' }
ChMoveSearch >> printOn: aStream [

	super printOn: aStream.
	aStream << ' (' << position fen << ')'
]

{ #category : 'running' }
ChMoveSearch >> stop [
	"Ask for the end of the search, and answer at once. The best move comes a moment later."

	^ self subclassResponsibility
]

{ #category : 'running' }
ChMoveSearch >> wait [
	"Make the active process wait for the end. Signal an error when the search failed."

	over
		wait;
		signal.
	errorText ifNotNil: [ self errorClass signal: errorText ]
]

{ #category : 'running' }
ChMoveSearch >> whenOver: aBlock [
	"Evaluate the block with me at the end, or now when I am over. After a failure, `bestMove` signals the error in the block."

	overBlock := aBlock.
	isOver ifTrue: [ self noteOver ]
]
