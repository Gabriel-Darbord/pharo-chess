"
I use the window as a person does, with simulated events: I drag pieces, and I click squares, moves of the list and buttons. For example, I play a whole game with the mouse, and I check that nothing runs after the window is closed.

The test with an engine uses the program that the environment variable `CHESS_ENGINE` names. It is skipped when it is not set.
"
Class {
	#name : 'ChGameWindowTest',
	#superclass : 'TestCase',
	#instVars : [
		'window',
		'folder',
		'hasOtherProcess',
		'worldExtent'
	],
	#category : 'Chess-Window-Tests',
	#package : 'Chess-Window-Tests'
}

{ #category : 'helpers' }
ChGameWindowTest >> assertMoves: moves [

	self assert: (' ' join: (window session game root mainLine collect: [ :node | node san ])) equals: moves
]

{ #category : 'helpers' }
ChGameWindowTest >> assertStatus: aString [

	self assert: window status label equals: aString
]

{ #category : 'helpers' }
ChGameWindowTest >> click: names [
	"Click these squares, such as 'e2 e4'."

	names substrings do: [ :name |
			window board eventSimulator clickAt: (self pointOf: name).
			self runCycles ]
]

{ #category : 'helpers' }
ChGameWindowTest >> clickOn: aPresenter [

	self clickOnMorph: [ aPresenter adapter widget ]
]

{ #category : 'helpers' }
ChGameWindowTest >> clickOnButton: aLabel [

	self clickOn: (window presenters detect: [ :each | (each isKindOf: SpButtonPresenter) and: [ each label = aLabel ] ])
]

{ #category : 'helpers' }
ChGameWindowTest >> clickOnMorph: aBlock [
	"Click once the morph is there and nothing covers it, for the window takes its layout in several steps."

	| isClicked |
	isClicked := false.
	self waitUntil: [
			self inWorld: [
					| morph |
					morph := aBlock value.
					isClicked := morph isNotNil and: [ self isOnTop: morph ].
					isClicked ifTrue: [ morph simulateClick ] ].
			isClicked ].
	self runCycles
]

{ #category : 'helpers' }
ChGameWindowTest >> clickOnMove: aSan [

	self clickOnMorph: [
			window moves adapter widget allMorphs
				detect: [ :morph | (morph isKindOf: LabelMorph) and: [ morph contents asString = aSan ] ]
				ifNone: [ nil ] ]
]

{ #category : 'accessing' }
ChGameWindowTest >> defaultTimeLimit [
	"A whole game in the window takes a slow machine more than the usual ten seconds."

	^ 1 minute
]

{ #category : 'helpers' }
ChGameWindowTest >> drag: names [
	"Drag a piece from the first square to the second."

	| from to |
	from := self pointOf: names substrings first.
	to := self pointOf: names substrings last.
	window board eventSimulator
		mouseDownAt: from;
		mouseMoveAt: from + to / 2;
		mouseMoveAt: to;
		mouseUpAt: to.
	self runCycles
]

{ #category : 'helpers' }
ChGameWindowTest >> inWorld: aBlock [
	"Evaluate the block in a cycle of the world, and wait until it is done. Two processes that lay out one window at once would spoil it."

	| done |
	done := Semaphore new.
	self currentWorld defer: [ [ aBlock value ] ensure: [ done signal ] ].
	hasOtherProcess ifFalse: [ self currentWorld doOneCycle ].
	self deny: (done waitTimeoutSeconds: 20)
]

{ #category : 'helpers' }
ChGameWindowTest >> isOnTop: aMorph [

	^ (self currentWorld morphsAt: aMorph center)
		  ifEmpty: [ false ]
		  ifNotEmpty: [ :morphs | morphs first withAllOwners includes: aMorph ]
]

{ #category : 'helpers' }
ChGameWindowTest >> isWorldCycling [
	"Answer whether another process runs the user interface. None does when the tests run in the process of the user interface."

	| cycled |
	cycled := Semaphore new.
	self currentWorld defer: [ cycled signal ].
	^ (cycled waitTimeoutMilliseconds: 300) not
]

{ #category : 'helpers' }
ChGameWindowTest >> playTwoPersonsFrom: aFen [

	window start: (ChPosition fromFen: aFen) white: ChPerson new black: ChPerson new.
	self runCycles
]

{ #category : 'helpers' }
ChGameWindowTest >> pointOf: aName [
	"Bloc works in a process of its own, so the board may still be taking its size."

	window board space settle.
	^ window board pointOfSquare: (ChSquares named: aName)
]

{ #category : 'helpers' }
ChGameWindowTest >> press: aKey in: aMorph [

	| hand event |
	hand := self currentWorld activeHand.
	hand newKeyboardFocus: aMorph.
	event := KeyboardEvent new
		         setType: #keyDown
		         buttons: 0
		         position: 0 @ 0
		         keyValue: 0
		         charCode: 0
		         hand: hand
		         stamp: 0.
	event key: aKey.
	hand handleEvent: event.
	self runCycles
]

{ #category : 'helpers' }
ChGameWindowTest >> runCycles [
	"Let the image do what waits for its user interface: what was deferred, and then what that deferred."

	2 timesRepeat: [ self inWorld: [ ] ]
]

{ #category : 'running' }
ChGameWindowTest >> setUp [
	"An image without a display has a world of 240 by 120, and a click outside the world does nothing."

	super setUp.
	folder := FileSystem memory workingDirectory.
	hasOtherProcess := self isWorldCycling.
	worldExtent := self currentWorld extent.
	window := ChGameWindow new.
	self inWorld: [
			self currentWorld extent: (worldExtent max: 1100 @ 800).
			window open.
			window window resize: 940 @ 700 ].
	self runCycles
]

{ #category : 'running' }
ChGameWindowTest >> tearDown [

	window ifNotNil: [
			self inWorld: [
					window window ifNotNil: [ :each | each close ].
					self currentWorld extent: worldExtent ] ].
	self runCycles.
	super tearDown
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testAnswerOfTheComputerKeepsTheSelection [
	"The person looks at an earlier position and has a piece in the hand when the answer comes."

	window start: ChPosition initial white: ChPerson new black: (ChOpponent level: (ChLevel new
				  nodes: 1000000000;
				  yourself)).
	self click: 'e2 e4'.
	window session showFirst.
	self click: 'd2'.
	window session black stop.
	self waitUntil: [ window session isThinking not ].
	self assert: window board selectedSquare equals: (ChSquares named: 'd2')
]

{ #category : 'tests - closing' }
ChGameWindowTest >> testCloseClosesTheDialogs [

	| dialogs |
	self inWorld: [
			dialogs := {
				           window chooseNewGame.
				           window chooseFileToOpen.
				           window chooseFileToSave.
				           window chooseGifToSave.
				           (window chooseGameFrom: { ChGame new }) } ].
	self runCycles.
	dialogs do: [ :dialog | self deny: dialog isClosed ].
	self inWorld: [ window window close ].
	self runCycles.
	dialogs do: [ :dialog | self assert: dialog isClosed ]
]

{ #category : 'tests - closing' }
ChGameWindowTest >> testCloseStopsTheEngine [

	| program player engine |
	program := OSEnvironment current at: 'CHESS_ENGINE' ifAbsent: [ self skip: 'CHESS_ENGINE does not name an engine' ].
	player := ChEnginePlayer new
		          program: program;
		          elo: 1400;
		          yourself.
	window start: ChPosition initial white: ChPerson new black: player.
	self click: 'e2 e4'.
	self waitUntil: [ window session isThinking not ].
	self assert: window board chessPosition fullmoveNumber equals: 2.
	self click: 'd2 d4'.
	engine := player engine.
	window window close.
	self waitUntil: [ engine connection isAlive not ]
]

{ #category : 'tests - closing' }
ChGameWindowTest >> testCloseStopsTheGif [

	| file |
	file := folder / 'game.gif'.
	window openGame: (ChGame fromPgn: '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 *').
	window saveGif: file.
	window window close.
	self assertEmpty: (Process allSubInstances select: [ :each | each name = 'Chess GIF' and: [ each isTerminated not ] ]).
	self deny: file exists
]

{ #category : 'tests - closing' }
ChGameWindowTest >> testCloseStopsTheOpponent [

	| processes |
	processes := [ Process allSubInstances select: [ :each | each name = 'Chess opponent' and: [ each isTerminated not ] ] ].
	window start: ChPosition initial white: ChPerson new black: (ChOpponent level: (ChLevel new
				  nodes: 1000000000;
				  yourself)).
	self click: 'e2 e4'.
	self waitUntil: [ processes value isNotEmpty ].
	window window close.
	self waitUntil: [ processes value isEmpty ].
	self waitUntil: [ window board space isNil ]
]

{ #category : 'tests - closing' }
ChGameWindowTest >> testClosedWindowMakesNoGif [

	| file |
	file := folder / 'game.gif'.
	window window close.
	window saveGif: file.
	self assertEmpty: (Process allSubInstances select: [ :each | each name = 'Chess GIF' and: [ each isTerminated not ] ]).
	self deny: file exists
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testIllegalMove [

	self playTwoPersonsFrom: ChPosition initial fen.
	self click: 'e2 e5'.
	self drag: 'g1 g3'.
	self drag: 'e7 e5'.
	self assertMoves: ''.
	self assertStatus: 'White to move'
]

{ #category : 'tests - showing' }
ChGameWindowTest >> testKeys [
	"The arrow keys work in the list of moves and, after a click, on the board."

	| host |
	window openGame: (ChGame fromPgn: '1. e4 e5 2. Nf3 Nc6 *').
	self press: KeyboardKey right in: window moves adapter widget.
	self assert: window session node san equals: 'e4'.
	self press: KeyboardKey end in: window moves adapter widget.
	self assert: window session node san equals: 'Nc6'.
	self click: 'e4'.
	host := window window adapter widget allMorphs detect: [ :morph | morph isKindOf: BlMorphicSpaceHostMorph ].
	self press: KeyboardKey left in: host.
	self waitUntil: [ window session node san = 'Nf3' ].
	self press: KeyboardKey home in: host.
	self waitUntil: [ window session node isRoot ]
]

{ #category : 'tests - showing' }
ChGameWindowTest >> testMovesToClickThrough [

	window openGame: (ChGame fromPgn: '1. e4 e5 2. Nf3 { good } (2. f4) Nc6 *').
	self runCycles.
	self clickOnMove: 'Nf3'.
	self assert: window session node san equals: 'Nf3'.
	self assert: window annotation text equals: 'good' , String cr , 'Other moves: f4'.
	self clickOnButton: '>'.
	self assert: window board chessPosition equals: window session game position.
	self clickOnButton: '<<'.
	self assert: window board chessPosition equals: ChPosition initial.
	self clickOnButton: '>>'.
	self clickOnButton: '<'.
	self assert: window session node san equals: 'Nf3'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testNewGameFromTheDialog [

	| dialog |
	window openGame: (ChGame fromPgn: '1. e4 e5 *').
	window session showLast.
	dialog := window chooseNewGame.
	dialog presenter start selectIndex: 2.
	dialog executeDefaultAction.
	self assertMoves: ''.
	self click: 'g1 f3'.
	self assertMoves: 'Nf3'.
	self assert: (window session game tagAt: 'SetUp') equals: '1'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenBinaryFile [
	"The bytes are no text in UTF-8, and hold no game."

	| file |
	file := folder / 'picture.pgn'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: (255 to: 0 by: -1) asByteArray ].
	window openFile: file.
	self assertMoves: ''.
	self deny: window status label equals: 'White to move'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenBrokenFile [

	| file |
	file := folder / 'broken.pgn'.
	window openFile: file.
	self assertStatus: 'Cannot read broken.pgn'.
	file writeStreamDo: [ :stream | stream << '1. e4 e5 2. Ke3 *' ].
	window openFile: file.
	self assert: (window status label includesSubstring: 'line 1')
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenFileFromWindows [
	"The byte 146 is a curly quote in Windows-1252, and nothing in Latin-1."

	| file |
	file := folder / 'windows.pgn'.
	file binaryWriteStreamDo: [ :stream |
			stream
				nextPutAll: '[White "O' asByteArray;
				nextPut: 146;
				nextPutAll: 'Kelly"] 1. e4 e5 *' asByteArray ].
	window openFile: file.
	self assert: (window session game tagAt: 'White') equals: 'O' , (Character value: 16r2019) asString , 'Kelly'.
	self assertMoves: 'e4 e5'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenFileWithManyGames [

	| dialog |
	dialog := window chooseGameFrom: {
			          (ChGame fromPgn: '1. e4 *').
			          (ChGame fromPgn: '1. d4 *') }.
	dialog presenter list selectIndex: 2.
	dialog executeDefaultAction.
	self assert: dialog isClosed.
	self assertMoves: 'd4'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenFileWithOneBrokenGame [

	| file |
	file := folder / 'two.pgn'.
	file writeStreamDo: [ :stream |
			stream << '[White "A"]

1. e4 e5 2. Ke3 *

[White "B"]

1. d4 d5 *
' ].
	window openFile: file.
	self assertMoves: 'd4 d5'.
	self assertStatus: 'Games left out for an error: 1'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testOpenOldFile [
	"The name has a letter in Latin-1."

	| file |
	file := folder / 'old.pgn'.
	file binaryWriteStreamDo: [ :stream |
		stream nextPutAll: ('[White "J' , (Character value: 233) asString , 'r"] 1. e4 *') asByteArray ].
	window openFile: file.
	self assert: (window session game tagAt: 'White') equals: 'J' , (Character value: 233) asString , 'r'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testOpponentInPharo [

	window start: ChPosition initial white: ChPerson new black: (ChOpponent level: ChLevel beginner).
	self drag: 'e2 e4'.
	self waitUntil: [ window session isThinking not ].
	self assert: window board chessPosition fullmoveNumber equals: 2.
	self assertStatus: 'White to move'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testPersonPlaysBlack [

	window start: ChPosition initial white: (ChScriptedPlayer moves: 'e4') black: ChPerson new.
	self deny: window board isWhiteBelow.
	self waitUntil: [ window session isThinking not ].
	self click: 'e7 e5'.
	self assertMoves: 'e4 e5'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testPromotion [
	"The choices cover the squares below the new piece: queen, rook, bishop and knight."

	self playTwoPersonsFrom: '7k/P7/8/8/8/8/8/K7 w - - 0 1'.
	self click: 'a7 a8'.
	self assert: window board choices size equals: 4.
	self assertMoves: ''.
	self click: 'a5'.
	self assertMoves: 'a8=N'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testResign [

	self playTwoPersonsFrom: ChPosition initial fen.
	self clickOnButton: 'Resign'.
	self assertStatus: 'Black wins by resignation (0-1)'.
	self click: 'e2 e4'.
	self assertMoves: ''
]

{ #category : 'tests - files' }
ChGameWindowTest >> testSaveAndOpen [

	| file |
	file := folder / 'game.pgn'.
	file writeStreamDo: [ :stream | 500 timesRepeat: [ stream << 'old text ' ] ].
	self playTwoPersonsFrom: '4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'.
	self click: 'e2 e4 e8 d7'.
	window saveFile: file.
	self assertStatus: 'Saved in game.pgn'.
	self playTwoPersonsFrom: ChPosition initial fen.
	window openFile: file.
	self assertMoves: 'e4 Kd7'.
	self assert: window session node isRoot
]

{ #category : 'tests - files' }
ChGameWindowTest >> testSaveGif [

	| file |
	file := folder / 'game.gif'.
	window openGame: (ChGame fromPgn: '1. e4 e5 *').
	window saveGif: file.
	self assertStatus: 'Making game.gif'.
	self waitUntil: [ window status label = 'Saved in game.gif' ].
	self assert: (file binaryReadStreamDo: [ :stream | stream next: 3 ]) asString equals: 'GIF'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testSavedGifKeepsTheChoices [
	"The person goes on playing while the GIF is made."

	self playTwoPersonsFrom: '7k/P7/8/8/8/8/8/K7 w - - 0 1'.
	window saveGif: folder / 'game.gif'.
	self click: 'a7 a8'.
	self assert: window board choices size equals: 4.
	self waitUntil: [ window status label = 'Saved in game.gif' ].
	self assert: window board choices size equals: 4.
	self click: 'a8'.
	self assertMoves: 'a8=Q+'
]

{ #category : 'tests - files' }
ChGameWindowTest >> testSavedGifKeepsThePieceInTheHand [

	| from to |
	self playTwoPersonsFrom: ChPosition initial fen.
	from := self pointOf: 'e2'.
	to := self pointOf: 'e4'.
	window board eventSimulator
		mouseDownAt: from;
		mouseMoveAt: from + to / 2.
	window saveGif: folder / 'game.gif'.
	self waitUntil: [ window status label = 'Saved in game.gif' ].
	window board eventSimulator
		mouseMoveAt: to;
		mouseUpAt: to.
	self runCycles.
	self assertMoves: 'e4'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testSpecialMoves [
	"Castling on each side, and a pawn that takes en passant."

	self playTwoPersonsFrom: 'r3k2r/3p4/8/4P3/8/8/8/R3K2R b KQkq - 0 1'.
	self click: 'd7 d5'.
	self drag: 'e5 d6'.
	self drag: 'e8 c8'.
	self click: 'e1 g1'.
	self assertMoves: 'd5 exd6 O-O-O O-O'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testTakeBack [

	window start: ChPosition initial white: ChPerson new black: (ChScriptedPlayer moves: 'e5 Nc6 d5').
	self click: 'e2 e4'.
	self waitUntil: [ window session isThinking not ].
	self click: 'g1 f3'.
	self waitUntil: [ window session isThinking not ].
	self assertMoves: 'e4 e5 Nf3 Nc6'.
	self clickOnButton: 'Take back'.
	self assertMoves: 'e4 e5'.
	self assert: (window board chessPosition pieceAt: (ChSquares named: 'g1')) isNotNil.
	self click: 'f1 c4'.
	self waitUntil: [ window session isThinking not ].
	self assertMoves: 'e4 e5 Bc4 d5'
]

{ #category : 'tests - showing' }
ChGameWindowTest >> testTurnAround [

	self playTwoPersonsFrom: ChPosition initial fen.
	window turnAround.
	self drag: 'e2 e4'.
	self assertMoves: 'e4'
]

{ #category : 'tests - playing' }
ChGameWindowTest >> testWholeGame [
	"Morphy against two amateurs, Paris 1858, with clicks and drags in turn."

	self playTwoPersonsFrom: ChPosition initial fen.
	#( 'e2 e4' 'e7 e5' 'g1 f3' 'd7 d6' 'd2 d4' 'c8 g4' 'd4 e5' 'g4 f3' 'd1 f3' 'd6 e5' 'f1 c4' 'g8 f6' 'f3 b3' 'd8 e7' 'b1 c3'
	   'c7 c6' 'c1 g5' 'b7 b5' 'c3 b5' 'c6 b5' 'c4 b5' 'b8 d7' 'e1 c1' 'a8 d8' 'd1 d7' 'd8 d7' 'h1 d1' 'e7 e6' 'b5 d7' 'f6 d7'
	   'b3 b8' 'd7 b8' 'd1 d8' ) doWithIndex: [ :names :index |
			index odd
				ifTrue: [ self click: names ]
				ifFalse: [ self drag: names ] ].
	self assertMoves:
		'e4 e5 Nf3 d6 d4 Bg4 dxe5 Bxf3 Qxf3 dxe5 Bc4 Nf6 Qb3 Qe7 Nc3 c6 Bg5 b5 Nxb5 cxb5 Bxb5+ Nbd7 O-O-O Rd8 Rxd7 Rxd7 Rd1 Qe6 Bxd7+ Nxd7 Qb8+ Nxb8 Rd8#'.
	self assertStatus: 'White wins by checkmate (1-0)'
]

{ #category : 'helpers' }
ChGameWindowTest >> waitUntil: aBlock [

	| limit |
	limit := DateAndTime now + 20 seconds.
	[ aBlock value ] whileFalse: [
			self assert: DateAndTime now < limit description: 'this takes too long'.
			10 milliSeconds wait.
			self runCycles ]
]
