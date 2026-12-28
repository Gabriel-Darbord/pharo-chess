"
I am a search of `ChScriptedPlayer`. I end at once, with a move or an error, or only when somebody stops me.
"
Class {
	#name : 'ChScriptedSearch',
	#superclass : 'ChMoveSearch',
	#instVars : [
		'isStopped'
	],
	#category : 'Chess-Window-Tests',
	#package : 'Chess-Window-Tests'
}

{ #category : 'running' }
ChScriptedSearch >> answer: aSan [
	"A text that is no move is an error of the player."

	[ self endWithMove: (position moveFromSan: aSan) ]
		on: ChError
		do: [ :error | self endWithError: 'no idea' ]
]

{ #category : 'initialization' }
ChScriptedSearch >> initialize [

	super initialize.
	isStopped := false
]

{ #category : 'testing' }
ChScriptedSearch >> isStopped [

	^ isStopped
]

{ #category : 'accessing' }
ChScriptedSearch >> position: aPosition [

	position := aPosition
]

{ #category : 'running' }
ChScriptedSearch >> stop [

	isStopped := true.
	isOver ifFalse: [ self endWithMove: position legalMoves first ]
]
