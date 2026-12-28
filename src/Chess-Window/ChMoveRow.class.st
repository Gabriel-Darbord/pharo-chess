"
I am one line in the list of moves of a game: a number, the move of White and the move of Black.

	(ChMoveRow rowsOf: (ChGame fromPgn: '1. e4 e5 2. Nf3 *')) collect: [ :row | row number ]

`white` and `black` answer the `ChGameNode` of the move. One of them is nil when the game starts with Black, or ends with White.
"
Class {
	#name : 'ChMoveRow',
	#superclass : 'Object',
	#instVars : [
		'number',
		'white',
		'black'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'instance creation' }
ChMoveRow class >> rowsOf: aGame [
	"Answer the rows for the main line of the game."

	| rows |
	rows := OrderedCollection new.
	aGame root mainLine do: [ :node |
			| before |
			before := node parent position.
			(before isWhiteToMove or: [ rows isEmpty ]) ifTrue: [ rows add: (self new number: before fullmoveNumber) ].
			rows last add: node ].
	^ rows
]

{ #category : 'private' }
ChMoveRow >> add: aNode [

	aNode parent position isWhiteToMove
		ifTrue: [ white := aNode ]
		ifFalse: [ black := aNode ]
]

{ #category : 'accessing' }
ChMoveRow >> black [

	^ black
]

{ #category : 'testing' }
ChMoveRow >> includes: aNode [

	^ aNode == white or: [ aNode == black ]
]

{ #category : 'accessing' }
ChMoveRow >> number [

	^ number
]

{ #category : 'accessing' }
ChMoveRow >> number: anInteger [

	number := anInteger
]

{ #category : 'printing' }
ChMoveRow >> printOn: aStream [

	aStream << 'a ChMoveRow ('.
	aStream print: number.
	aStream << ')'
]

{ #category : 'accessing' }
ChMoveRow >> white [

	^ white
]
