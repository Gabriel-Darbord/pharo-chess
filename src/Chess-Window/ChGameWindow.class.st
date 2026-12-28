"
I am the window to play a game of chess, and to look at games:

	ChGameWindow open.
	ChGameWindow openGame: (ChGame fromPgn: '1. e4 e5 2. Nf3 Nc6 *')

I show a `ChGameSession`, which holds the game and makes the computer play. The board is a `ChBoardElement`. Each button sends one message to the session, or opens a dialog, and the session tells me to `refresh`.

A click on a move of the list shows its position, and so do the arrow keys. A move on the board from there starts a new line of the game.

A GIF takes a few seconds to make, so `saveGif:` works in a process of its own.

When I close, my dialogs close with me, the session stops the thinking and the programs, and I stop the process of the GIF.
"
Class {
	#name : 'ChGameWindow',
	#superclass : 'SpPresenter',
	#instVars : [
		'session',
		'board',
		'boardPresenter',
		'toolbar',
		'upperPlayer',
		'lowerPlayer',
		'status',
		'moves',
		'annotation',
		'firstButton',
		'previousButton',
		'nextButton',
		'lastButton',
		'takeBackButton',
		'claimDrawButton',
		'resignButton',
		'note',
		'gifProcess',
		'dialogs'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'world menu' }
ChGameWindow class >> menuCommandOn: aBuilder [

	<worldMenu>
	(aBuilder item: #Chess)
		order: 60;
		parent: #Tools;
		help: 'Play chess or look at a game';
		action: [ self open ]
]

{ #category : 'instance creation' }
ChGameWindow class >> open [
	"Open a game to play now, against the easiest opponent."

	<script>
	| window |
	window := self new.
	window open.
	window session start: ChPosition initial white: ChPerson new black: (ChOpponent level: ChLevel beginner).
	^ window
]

{ #category : 'instance creation' }
ChGameWindow class >> openGame: aGame [
	"Open a game to look at."

	| window |
	window := self new.
	window open.
	window session openGame: aGame.
	^ window
]

{ #category : 'accessing' }
ChGameWindow >> annotation [

	^ annotation
]

{ #category : 'initialization' }
ChGameWindow >> bindKeysOf: aWindowPresenter [
	"The board takes its keys by itself, because Bloc does not pass them on."

	self keysAndActions do: [ :each |
		aWindowPresenter bindKeyCombination: (Character perform: each key) asKeyCombination toAction: [ session perform: each value ] ]
]

{ #category : 'accessing' }
ChGameWindow >> board [

	^ board
]

{ #category : 'actions' }
ChGameWindow >> chooseFile: aName type: aString toSave: aBlock [
	"Answer the window of the dialog."

	^ self keepDialog: ((self newFileDialog: StSaveFilePresenter)
			   extensions: { aName asFileReference extension } named: aString;
			   nameText: aName;
			   okAction: aBlock;
			   open)
]

{ #category : 'actions' }
ChGameWindow >> chooseFileToOpen [
	"Answer the window of the dialog."

	^ self keepDialog: ((self newFileDialog: StOpenFilePresenter)
			   extensions: #( 'pgn' ) named: 'PGN games';
			   okAction: [ :file | self openFile: file ];
			   open)
]

{ #category : 'actions' }
ChGameWindow >> chooseFileToSave [
	"Answer the window of the dialog."

	^ self chooseFile: 'game.pgn' type: 'PGN games' toSave: [ :file | self saveFile: file ]
]

{ #category : 'actions' }
ChGameWindow >> chooseGameFrom: games [
	"Answer the window of the dialog."

	^ self keepDialog: ((ChGameList newApplication: self application)
			   games: games;
			   whenChosen: [ :game | self openGame: game ];
			   openDialog)
]

{ #category : 'actions' }
ChGameWindow >> chooseGifToSave [
	"Answer the window of the dialog."

	^ self chooseFile: 'game.gif' type: 'GIF pictures' toSave: [ :file | self saveGif: file ]
]

{ #category : 'actions' }
ChGameWindow >> chooseNewGame [
	"Answer the window of the dialog."

	^ self keepDialog: ((ChNewGameDialog newApplication: self application)
			   session: session;
			   whenAccepted: [ :position :white :black | self start: position white: white black: black ];
			   openDialog)
]

{ #category : 'actions' }
ChGameWindow >> closeDialogs [

	dialogs do: [ :dialog | dialog close ].
	dialogs := #(  )
]

{ #category : 'initialization' }
ChGameWindow >> connectPresenters [

	self refresh
]

{ #category : 'actions' }
ChGameWindow >> copyFen [

	Clipboard clipboardText: session position fen.
	self note: 'The FEN is in the clipboard'
]

{ #category : 'layout' }
ChGameWindow >> defaultLayout [
	"The board takes the place that the moves and the buttons leave."

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: toolbar expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 8;
				   add: boardPresenter;
				   add: self sideLayout expand: false;
				   yourself);
		  yourself
]

{ #category : 'updating' }
ChGameWindow >> forgetNote [

	note := nil.
	self refresh
]

{ #category : 'initialization' }
ChGameWindow >> initialize [

	dialogs := #(  ).
	session := ChGameSession new.
	session
		whenDefer: [ :action | self defer: action ];
		whenChanged: [ self forgetNote ].
	super initialize
]

{ #category : 'initialization' }
ChGameWindow >> initializeBoard [

	board := ChBoardElement new.
	board whenMoved: [ :move | session play: move ].
	self keysAndActions do: [ :each |
			board addShortcut: (BlShortcutWithAction new
					 combination: (BlKeyCombination perform: each key);
					 action: [ :event | session perform: each value ];
					 yourself) ].
	board addEventHandlerOn: BlMouseDownEvent do: [ :event | board requestFocus ].
	boardPresenter := self instantiate: SpBlocPresenter.
	boardPresenter blocElement: board
]

{ #category : 'initialization' }
ChGameWindow >> initializeButtons [

	firstButton := self newButton: '<<' help: 'Show the start of the game' action: [ session showFirst ].
	previousButton := self newButton: '<' help: 'Show the position before the move' action: [ session showPrevious ].
	nextButton := self newButton: '>' help: 'Show the next move' action: [ session showNext ].
	lastButton := self newButton: '>>' help: 'Show the last move' action: [ session showLast ].
	takeBackButton := self
		                  newButton: 'Take back'
		                  help: 'Remove the last move of a person, and the answer to it'
		                  action: [ session takeBack ].
	claimDrawButton := self
		                   newButton: 'Claim draw'
		                   help:
		                   'End the game as a draw, after 50 moves without a capture or a pawn move, or when the position came three times'
		                   action: [ session claimDraw ].
	resignButton := self newButton: 'Resign' help: 'Give up the game' action: [ session resign ]
]

{ #category : 'initialization' }
ChGameWindow >> initializeMoves [

	moves := self newTable.
	moves
		hideColumnHeaders;
		addColumn: ((SpStringTableColumn evaluated: [ :row | row number asString , '.' ])
				 width: 40;
				 yourself);
		addColumn: (self newMoveColumn: [ :row | row white ]);
		addColumn: (self newMoveColumn: [ :row | row black ])
]

{ #category : 'initialization' }
ChGameWindow >> initializePresenters [

	self initializeBoard.
	self initializeToolbar.
	self initializeMoves.
	self initializeButtons.
	upperPlayer := self newLabel.
	lowerPlayer := self newLabel.
	status := self newLabel.
	status displayBold: [ :label | true ].
	annotation := self newText.
	annotation
		placeholder: 'No comment on this move';
		beNotEditable
]

{ #category : 'initialization' }
ChGameWindow >> initializeToolbar [

	toolbar := self newToolbar.
	toolbar
		add: (self
				 newItem: 'New game'
				 icon: #smallNew
				 help: 'Choose the players and the first position'
				 action: [ self chooseNewGame ]);
		add: (self
				 newItem: 'Open'
				 icon: #smallOpen
				 help: 'Open a game from a PGN file'
				 action: [ self chooseFileToOpen ]);
		add: (self
				 newItem: 'Save'
				 icon: #smallSave
				 help: 'Save the game in a PGN file'
				 action: [ self chooseFileToSave ]);
		add: (self
				 newItem: 'Save GIF'
				 icon: #smallScreenshot
				 help: 'Save the game as an animated picture'
				 action: [ self chooseGifToSave ]);
		add: (self
				 newItem: 'Copy FEN'
				 icon: #smallCopy
				 help: 'Copy the shown position as FEN'
				 action: [ self copyFen ]);
		add: (self
				 newItem: 'Turn'
				 icon: #refresh
				 help: 'Show the board from the other side'
				 action: [ self turnAround ])
]

{ #category : 'initialization' }
ChGameWindow >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Chess';
		initialExtent: 940 @ 700;
		whenOpenedDo: [ self bindKeysOf: aWindowPresenter ];
		whenClosedDo: [
				self closeDialogs.
				self stopGif.
				session close ]
]

{ #category : 'private' }
ChGameWindow >> keepDialog: aDialogWindow [
	"The dialogs do not block me, so I can close before them. I then close them too."

	dialogs := (dialogs reject: [ :dialog | dialog isClosed ]) copyWith: aDialogWindow.
	^ aDialogWindow
]

{ #category : 'private' }
ChGameWindow >> keysAndActions [
	"The keys have the same names in Pharo and in Bloc."

	^ {
		  (#arrowLeft -> #showPrevious).
		  (#arrowRight -> #showNext).
		  (#home -> #showFirst).
		  (#end -> #showLast) }
]

{ #category : 'private' }
ChGameWindow >> labelFor: aColor [

	^ (session nameAt: aColor) ifNil: [ aColor capitalized ] ifNotNil: [ :name |
			  '{1}: {2}' format: {
					  aColor capitalized.
					  name } ]
]

{ #category : 'accessing' }
ChGameWindow >> moves [

	^ moves
]

{ #category : 'private' }
ChGameWindow >> newButton: aString help: aHelp action: aBlock [

	^ self newButton
		  label: aString;
		  help: aHelp;
		  action: aBlock;
		  yourself
]

{ #category : 'private' }
ChGameWindow >> newFileDialog: aClass [
	"In Pharo 13, only `new` gives a dialog the model that it needs, and not `newApplication:`."

	^ aClass new
		  application: self application;
		  yourself
]

{ #category : 'private' }
ChGameWindow >> newItem: aString icon: aSymbol help: aHelp action: aBlock [

	^ self newToolbarButton
		  label: aString;
		  icon: (self iconNamed: aSymbol);
		  help: aHelp;
		  action: aBlock;
		  yourself
]

{ #category : 'private' }
ChGameWindow >> newMoveColumn: aBlock [

	^ (ChMoveColumn evaluated: aBlock)
		  current: [ session node ];
		  whenClicked: [ :node | session show: node ];
		  yourself
]

{ #category : 'updating' }
ChGameWindow >> note: aString [
	"Show this in place of the status, until the game changes. The board stays as it is, for a person can be moving a piece."

	note := aString.
	self updateStatus
]

{ #category : 'actions' }
ChGameWindow >> openFile: aFile [
	"Show the game of a PGN file, or a list to choose from when it has many. A game with an error is left out, and the status says so."

	| games errors |
	games := OrderedCollection new.
	errors := OrderedCollection new.
	[ (ChPgnReader on: (self textOf: aFile) readStream) do: [ :game | games add: game ] onError: [ :error | errors add: error ] ]
		on: FileException
		do: [ :error | ^ self note: 'Cannot read ' , aFile basename ].
	games ifEmpty: [
		^ self note: (errors ifEmpty: [ 'There is no game in ' , aFile basename ] ifNotEmpty: [ errors first messageText ]) ].
	games size = 1
		ifTrue: [ self openGame: games first ]
		ifFalse: [ self chooseGameFrom: games ].
	errors ifNotEmpty: [ self note: ('Games left out for an error: {1}' format: { errors size }) ]
]

{ #category : 'actions' }
ChGameWindow >> openGame: aGame [

	board
		cancelMove;
		isWhiteBelow: true.
	session openGame: aGame
]

{ #category : 'updating' }
ChGameWindow >> refresh [
	"Show the session as it is now."

	self updateBoard.
	self updatePlayers.
	self updateMoves.
	self updateButtons.
	self updateAnnotation.
	self updateStatus
]

{ #category : 'layout' }
ChGameWindow >> rowOf: presenters [
	"The rows are all of one width, which is the width of the side."

	| row space width |
	space := 4.
	width := 270 + space // presenters size - space.
	row := SpBoxLayout newLeftToRight
		       spacing: space;
		       yourself.
	presenters do: [ :each |
			row add: each withConstraints: [ :constraints |
					constraints
						width: width;
						height: 28 ] ].
	^ row
]

{ #category : 'actions' }
ChGameWindow >> saveFile: aFile [

	| pgn |
	pgn := session game pgn.
	[
		aFile ensureDelete.
		aFile writeStreamDo: [ :stream | stream << pgn ].
		self note: 'Saved in ' , aFile basename ]
		on: FileException
		do: [ self note: 'Cannot write ' , aFile basename ]
]

{ #category : 'actions' }
ChGameWindow >> saveGif: aFile [
	"Make a GIF of the main line, seen from the side that the board shows. A dialog can still ask for it when I am closed, and I then do nothing."

	| writer |
	session isClosed ifTrue: [ ^ self ].
	self stopGif.
	writer := ChGifWriter on: session game.
	writer isWhiteBelow: board isWhiteBelow.
	self note: 'Making ' , aFile basename.
	gifProcess := [
		              | result |
		              result := [
			                        writer saveAs: aFile.
			                        'Saved in ' , aFile basename ]
			                        on: FileException
			                        do: [ 'Cannot write ' , aFile basename ].
		              self defer: [ self note: result ] ] forkAt: Processor userBackgroundPriority named: 'Chess GIF'
]

{ #category : 'accessing' }
ChGameWindow >> session [

	^ session
]

{ #category : 'layout' }
ChGameWindow >> sideLayout [
	"The rows of buttons give the width of this side."

	^ SpBoxLayout newTopToBottom
		  spacing: 6;
		  add: upperPlayer expand: false;
		  add: moves;
		  add: annotation height: 70;
		  add: (self rowOf: {
						   firstButton.
						   previousButton.
						   nextButton.
						   lastButton })
		  expand: false;
		  add: (self rowOf: {
						   takeBackButton.
						   claimDrawButton.
						   resignButton })
		  expand: false;
		  add: status expand: false;
		  add: lowerPlayer expand: false;
		  yourself
]

{ #category : 'actions' }
ChGameWindow >> start: aPosition white: aPlayer black: anotherPlayer [
	"The person who plays alone against the computer has the pieces below."

	board
		cancelMove;
		isWhiteBelow: (aPlayer isPerson or: [ anotherPlayer isPerson not ]).
	session start: aPosition white: aPlayer black: anotherPlayer
]

{ #category : 'accessing' }
ChGameWindow >> status [

	^ status
]

{ #category : 'actions' }
ChGameWindow >> stopGif [

	gifProcess ifNotNil: [ :process | process terminate ].
	gifProcess := nil
]

{ #category : 'private' }
ChGameWindow >> textOf: aFile [
	"PGN files are in UTF-8, and old ones are in Windows-1252, which has the letters of Latin-1 and more. A lenient encoder accepts every byte, also those of a file that is no text."

	| bytes |
	bytes := aFile binaryReadStreamDo: [ :stream | stream upToEnd ].
	^ [ bytes utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [
				  (ZnCharacterEncoder newForEncoding: 'cp1252')
					  beLenient;
					  decodeBytes: bytes ]
]

{ #category : 'actions' }
ChGameWindow >> turnAround [

	board turnAround.
	self refresh
]

{ #category : 'updating' }
ChGameWindow >> updateAnnotation [
	"Show what the annotator wrote about the move, and the other moves that the game has in its place."

	| node lines |
	node := session node.
	lines := OrderedCollection new.
	lines
		add: node commentBefore;
		add: node comment.
	node isRoot ifFalse: [
			| others |
			others := node parent children copyWithout: node.
			others ifNotEmpty: [ lines add: 'Other moves: ' , (', ' join: (others collect: [ :each | each san ])) ] ].
	annotation text: ((String cr join: (lines reject: [ :line | line isEmpty ])) copyReplaceAll: String lf with: String cr)
]

{ #category : 'updating' }
ChGameWindow >> updateBoard [
	"A new position takes the piece out of the hand of the person, so give one only when it is another. Equal positions can come from different moves, and the board shows the last move."

	board background: self theme windowColor.
	board chessPosition == session position ifFalse: [ board chessPosition: session position ].
	board movableColors = session movableColors ifFalse: [ board movableColors: session movableColors ]
]

{ #category : 'updating' }
ChGameWindow >> updateButtons [

	| node |
	node := session node.
	firstButton enabled: node isRoot not.
	previousButton enabled: node isRoot not.
	nextButton enabled: node next isNotNil.
	lastButton enabled: node next isNotNil.
	takeBackButton enabled: session canTakeBack.
	claimDrawButton enabled: session canClaimDraw.
	resignButton enabled: session canResign
]

{ #category : 'updating' }
ChGameWindow >> updateMoves [

	| rows |
	rows := ChMoveRow rowsOf: session game.
	moves items: rows.
	moves verticalAlignment desiredVisibleRow: (rows findFirst: [ :row | row includes: session node ])
]

{ #category : 'updating' }
ChGameWindow >> updatePlayers [
	"Each player is on the side of its pieces."

	| labels |
	labels := #( #black #white ) collect: [ :color | self labelFor: color ].
	board isWhiteBelow ifFalse: [ labels := labels reversed ].
	upperPlayer label: labels first.
	lowerPlayer label: labels last
]

{ #category : 'updating' }
ChGameWindow >> updateStatus [
	"A long status does not fit beside the board, so its help shows it whole."

	| text |
	text := note ifNil: [ session status ].
	status
		label: text;
		help: text
]
