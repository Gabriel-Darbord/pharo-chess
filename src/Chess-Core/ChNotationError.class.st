"
I say what is wrong in a text of chess, and where: a FEN, a move or a PGN file. `line` and `column` count from 1. `line` is nil for a text that has only one line, such as a FEN or a move.

	[ ChPosition fromFen: '8/8/8/8/8/8/8/K6x w - - 0 1' ]
		on: ChNotationError
		do: [ :error | error messageText ] ""'column 17: ''x'' is not a piece'""

A move that is well written but not legal is my case too, because the text is wrong for its position.
"
Class {
	#name : 'ChNotationError',
	#superclass : 'ChError',
	#instVars : [
		'line',
		'column',
		'problem'
	],
	#category : 'Chess-Core-Errors',
	#package : 'Chess-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
ChNotationError >> column [

	^ column
]

{ #category : 'accessing' }
ChNotationError >> line [
	"Answer the number of the line, or nil when the text has only one."

	^ line
]

{ #category : 'accessing' }
ChNotationError >> problem [
	"Answer what is wrong, without the place."

	^ problem
]

{ #category : 'signaling' }
ChNotationError >> signal: aString column: anInteger [

	^ self signal: aString line: nil column: anInteger
]

{ #category : 'signaling' }
ChNotationError >> signal: aString line: aLineNumber column: anInteger [

	problem := aString.
	line := aLineNumber.
	column := anInteger.
	^ self signal: (String streamContents: [ :stream |
				   line ifNotNil: [ stream << 'line ' << line asString << ', ' ].
				   stream << 'column ' << column asString << ': ' << problem ])
]
