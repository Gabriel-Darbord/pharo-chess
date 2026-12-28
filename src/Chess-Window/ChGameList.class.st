"
I show the games of a file, to choose one:

	ChGameList new
		games: games;
		whenChosen: [ :game | window openGame: game ];
		openDialog
"
Class {
	#name : 'ChGameList',
	#superclass : 'SpPresenter',
	#instVars : [
		'games',
		'chosenBlock'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'actions' }
ChGameList >> choose [

	self withWindowDo: [ :window | window close ].
	chosenBlock value: games selectedItem
]

{ #category : 'initialization' }
ChGameList >> connectPresenters [

	games whenActivatedDo: [ self choose ]
]

{ #category : 'layout' }
ChGameList >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  add: games;
		  yourself
]

{ #category : 'accessing' }
ChGameList >> games: someGames [

	games items: someGames.
	games selectIndex: 1
]

{ #category : 'initialization' }
ChGameList >> initialize [

	chosenBlock := [ :game |  ].
	super initialize
]

{ #category : 'initialization' }
ChGameList >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		title: 'Choose a game';
		initialExtent: 700 @ 400;
		addButton: 'Cancel' do: [ :window | window close ];
		addDefaultButton: 'Open' do: [ :window | self choose ]
]

{ #category : 'initialization' }
ChGameList >> initializePresenters [

	games := self newTable.
	games
		addColumn: (self newColumn: 'White' tag: 'White');
		addColumn: (self newColumn: 'Black' tag: 'Black');
		addColumn: ((self newColumn: 'Result' tag: 'Result')
				 width: 60;
				 yourself);
		addColumn: ((self newColumn: 'Date' tag: 'Date')
				 width: 90;
				 yourself);
		addColumn: (self newColumn: 'Event' tag: 'Event')
]

{ #category : 'accessing' }
ChGameList >> list [

	^ games
]

{ #category : 'initialization' }
ChGameList >> newColumn: aTitle tag: aTag [

	^ SpStringTableColumn title: aTitle evaluated: [ :game | game tagAt: aTag ]
]

{ #category : 'accessing' }
ChGameList >> whenChosen: aBlock [

	chosenBlock := aBlock
]
