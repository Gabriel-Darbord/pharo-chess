"
I test the choices for a new game: the players, the first position, and what the dialog says about a wrong FEN.
"
Class {
	#name : 'ChNewGameDialogTest',
	#superclass : 'TestCase',
	#instVars : [
		'dialog',
		'window',
		'accepted'
	],
	#category : 'Chess-Window-Tests',
	#package : 'Chess-Window-Tests'
}

{ #category : 'running' }
ChNewGameDialogTest >> setUp [

	super setUp.
	dialog := ChNewGameDialog new.
	dialog whenAccepted: [ :position :white :black |
			accepted := {
				            position.
				            white.
				            black } ].
	window := dialog openDialog
]

{ #category : 'running' }
ChNewGameDialogTest >> tearDown [

	window close.
	super tearDown
]

{ #category : 'tests' }
ChNewGameDialogTest >> testDefaults [

	window executeDefaultAction.
	self assert: accepted first equals: ChPosition initial.
	self assert: accepted second isPerson.
	self deny: accepted third isPerson.
	self assert: window isClosed
]

{ #category : 'tests' }
ChNewGameDialogTest >> testFen [

	| fen |
	fen := '4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'.
	self deny: dialog fen isEnabled.
	dialog start selectIndex: 3.
	self assert: dialog fen isEnabled.
	dialog fen text: fen , ' '.
	window executeDefaultAction.
	self assert: accepted first fen equals: fen
]

{ #category : 'tests' }
ChNewGameDialogTest >> testPlayersOfTheSession [
	"The dialog proposes the same players and the shown position again."

	| session |
	session := ChGameSession new.
	session start: (ChPosition initial playSan: 'e4') white: (ChOpponent level: ChLevel club) black: ChPerson new.
	dialog session: session.
	dialog start selectIndex: 2.
	window executeDefaultAction.
	session close.
	self assert: accepted first equals: (ChPosition initial playSan: 'e4').
	self assert: accepted second level name equals: ChLevel club name.
	self assert: accepted third isPerson
]

{ #category : 'tests' }
ChNewGameDialogTest >> testProgramOfAnEngine [

	| engine |
	self deny: dialog program isEnabled.
	engine := dialog black listItems detect: [ :player | player needsProgram ].
	dialog black selectItem: engine.
	self assert: dialog program isEnabled.
	self assert: dialog program text equals: engine program.
	dialog program text: '/some/engine'.
	window executeDefaultAction.
	self assert: accepted third program equals: '/some/engine'
]

{ #category : 'tests' }
ChNewGameDialogTest >> testWrongFenKeepsTheDialogOpen [

	dialog start selectIndex: 3.
	dialog fen text: 'no position'.
	window executeDefaultAction.
	self assert: accepted isNil.
	self deny: window isClosed.
	self denyEmpty: dialog problem label.
	dialog start selectIndex: 1.
	self assertEmpty: dialog problem label
]
