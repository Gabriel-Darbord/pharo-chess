"
I am a column of a table whose cells are moves to click on. The columns of Spec react to a click on a whole row, but a row of a list of moves has two moves.

	(ChMoveColumn title: 'White' evaluated: [ :row | row white ])
		whenClicked: [ :node | session show: node ];
		current: [ session node ]

I evaluate a row to a `ChGameNode`, or to nil for an empty cell. The cell of the current node stands out.
"
Class {
	#name : 'ChMoveColumn',
	#superclass : 'SpTableColumn',
	#instVars : [
		'currentBlock',
		'clickBlock'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'visiting' }
ChMoveColumn >> acceptColumnVisitor: aBuilder [

	| node |
	node := self readObject: aBuilder item.
	aBuilder addCellMorph: (self presenterFor: node) build column: self.
	(self isCurrent: node) ifTrue: [ aBuilder cell color: Smalltalk ui theme selectionColor ]
]

{ #category : 'api' }
ChMoveColumn >> current: aBlock [
	"The block answers the node whose cell stands out."

	currentBlock := aBlock
]

{ #category : 'initialization' }
ChMoveColumn >> initialize [

	super initialize.
	currentBlock := [ nil ].
	clickBlock := [ :node |  ]
]

{ #category : 'testing' }
ChMoveColumn >> isCurrent: aNode [

	^ aNode isNotNil and: [ aNode == currentBlock value ]
]

{ #category : 'private' }
ChMoveColumn >> presenterFor: aNode [

	| presenter |
	presenter := SpLabelPresenter new.
	aNode ifNil: [ ^ presenter ].
	presenter
		displayBold: [ :label | self isCurrent: aNode ];
		label: (self textOf: aNode).
	presenter eventHandler whenMouseDownDo: [ :event | clickBlock value: aNode ].
	^ presenter
]

{ #category : 'private' }
ChMoveColumn >> textOf: aNode [
	"Answer the move with the signs of the annotator, such as 'Nf3!?'."

	^ String streamContents: [ :stream |
			  stream << aNode san.
			  aNode marks do: [ :mark | (mark between: 1 and: 6) ifTrue: [ stream << (#( '!' '?' '!!' '??' '!?' '?!' ) at: mark) ] ] ]
]

{ #category : 'api' }
ChMoveColumn >> whenClicked: aBlock [
	"Give the node of the cell to the block after a click."

	clickBlock := aBlock
]
