"
I ask for what a new game needs: who plays White and Black, and the first position. The players to choose from are those of `ChPlayer class>>choices`, so there is an engine only when the package Chess-Engine is in the image.

	ChNewGameDialog new
		whenAccepted: [ :position :white :black | session start: position white: white black: black ];
		openDialog

I stay open, and say why, as long as the position is not a legal one.
"
Class {
	#name : 'ChNewGameDialog',
	#superclass : 'SpPresenter',
	#instVars : [
		'white',
		'black',
		'start',
		'fen',
		'program',
		'acceptedBlock',
		'shownPosition',
		'problem'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'actions' }
ChNewGameDialog >> accept [
	"Answer whether the game can start."

	| position |
	position := [ self position ]
		            on: ChError
		            do: [ :error |
				            problem label: error messageText.
				            ^ false ].
	self programPlayers do: [ :player | player program: program text trimBoth ].
	acceptedBlock value: position value: white selectedItem value: black selectedItem.
	^ true
]

{ #category : 'accessing' }
ChNewGameDialog >> black [

	^ black
]

{ #category : 'initialization' }
ChNewGameDialog >> connectPresenters [

	{
		white.
		black.
		start } do: [ :each | each whenSelectedItemChangedDo: [ self refresh ] ].
	self refresh
]

{ #category : 'layout' }
ChNewGameDialog >> defaultLayout [

	^ SpGridLayout build: [ :builder |
			  builder
				  borderWidth: 10;
				  columnSpacing: 10;
				  rowSpacing: 8;
				  beColumnNotHomogeneous;
				  column: 2 expand: true;
				  add: 'White';
				  add: white;
				  nextRow;
				  add: 'Black';
				  add: black;
				  nextRow;
				  add: 'Start from';
				  add: start;
				  nextRow;
				  add: 'FEN';
				  add: fen;
				  nextRow;
				  add: 'Program';
				  add: program;
				  nextRow;
				  add: problem span: 2 @ 1 ]
]

{ #category : 'accessing' }
ChNewGameDialog >> fen [

	^ fen
]

{ #category : 'initialization' }
ChNewGameDialog >> initialize [

	shownPosition := ChPosition initial.
	acceptedBlock := [ :position :aPlayer :anotherPlayer |  ].
	super initialize
]

{ #category : 'initialization' }
ChNewGameDialog >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		title: 'New game';
		initialExtent: 480 @ 320;
		addButton: 'Cancel' do: [ :window | window close ];
		addDefaultButton: 'Play' do: [ :window | self accept ifTrue: [ window close ] ]
]

{ #category : 'initialization' }
ChNewGameDialog >> initializePresenters [

	white := self newPlayerList: 1.
	black := self newPlayerList: 2.
	start := self newDropList.
	start items: { 'The usual position'. 'The position on the board'. 'A position in FEN' }.
	fen := self newTextInput.
	fen placeholder: 'Such as 4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'.
	program := self newTextInput.
	problem := self newLabel
]

{ #category : 'private' }
ChNewGameDialog >> newPlayerList: anIndex [
	"Each list has its own players, so that White and Black are never the same one."

	^ self newDropList
		  items: ChPlayer choices;
		  display: [ :player | player name ];
		  selectIndex: anIndex;
		  yourself
]

{ #category : 'private' }
ChNewGameDialog >> players [

	^ {
		  white selectedItem.
		  black selectedItem }
]

{ #category : 'private' }
ChNewGameDialog >> position [

	start selectedIndex = 1 ifTrue: [ ^ ChPosition initial ].
	start selectedIndex = 2 ifTrue: [ ^ shownPosition ].
	^ ChPosition fromFen: fen text trimBoth
]

{ #category : 'accessing' }
ChNewGameDialog >> problem [
	"Answer the label that says why the game cannot start."

	^ problem
]

{ #category : 'accessing' }
ChNewGameDialog >> program [

	^ program
]

{ #category : 'private' }
ChNewGameDialog >> programPlayers [

	^ self players select: [ :player | player needsProgram ]
]

{ #category : 'updating' }
ChNewGameDialog >> refresh [
	"Ask only for what the choices need."

	problem label: ''.
	fen enabled: start selectedIndex = 3.
	program enabled: self programPlayers isNotEmpty.
	(program text isEmpty and: [ self programPlayers isNotEmpty ]) ifTrue: [ program text: self programPlayers first program ]
]

{ #category : 'private' }
ChNewGameDialog >> select: aPlayer in: aList [

	aList listItems doWithIndex: [ :each :index | each name = aPlayer name ifTrue: [ aList selectIndex: index ] ]
]

{ #category : 'accessing' }
ChNewGameDialog >> session: aSession [
	"Propose the same players again."

	shownPosition := aSession position.
	self select: aSession white in: white.
	self select: aSession black in: black
]

{ #category : 'accessing' }
ChNewGameDialog >> start [

	^ start
]

{ #category : 'accessing' }
ChNewGameDialog >> whenAccepted: aBlock [
	"Give the first position, White and Black to the block."

	acceptedBlock := aBlock
]

{ #category : 'accessing' }
ChNewGameDialog >> white [

	^ white
]
