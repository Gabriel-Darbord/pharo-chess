"
I test a game without its window. The actions that come from the computer wait in a queue until the test runs them, so each test knows what happens when.
"
Class {
	#name : 'ChGameSessionTest',
	#superclass : 'TestCase',
	#instVars : [
		'session',
		'actions',
		'computer',
		'arrived'
	],
	#category : 'Chess-Window-Tests',
	#package : 'Chess-Window-Tests'
}

{ #category : 'helpers' }
ChGameSessionTest >> answer [
	"Let the move of the computer arrive."

	self deny: (arrived waitTimeoutSeconds: 5).
	actions next value
]

{ #category : 'helpers' }
ChGameSessionTest >> assertMoves: moves [

	self assert: (' ' join: (session game root mainLine collect: [ :node | node san ])) equals: moves
]

{ #category : 'helpers' }
ChGameSessionTest >> play: moves [
	"Play as a person in the shown position."

	moves substrings do: [ :san | session play: (session position moveFromSan: san) ]
]

{ #category : 'helpers' }
ChGameSessionTest >> playAgainst: moves [
	"Play White against a computer that answers these moves."

	computer := ChScriptedPlayer moves: moves.
	session start: ChPosition initial white: ChPerson new black: computer
]

{ #category : 'helpers' }
ChGameSessionTest >> playTwoPersonsFrom: aFen [

	session start: (ChPosition fromFen: aFen) white: ChPerson new black: ChPerson new
]

{ #category : 'running' }
ChGameSessionTest >> setUp [
	"The block uses its own variables, because a search can still answer when the test is over and its variables are cleared."

	| queue semaphore |
	super setUp.
	actions := queue := SharedQueue new.
	arrived := semaphore := Semaphore new.
	session := ChGameSession new.
	session whenDefer: [ :action |
			queue nextPut: action.
			semaphore signal ]
]

{ #category : 'running' }
ChGameSessionTest >> tearDown [

	session close.
	super tearDown
]

{ #category : 'tests - results' }
ChGameSessionTest >> testCheckmate [

	self playAgainst: 'e5 Qh4'.
	self play: 'f3'.
	self answer.
	self play: 'g4'.
	self answer.
	self assert: session status equals: 'Black wins by checkmate (0-1)'.
	self assert: session game result equals: '0-1'.
	self deny: session canResign
]

{ #category : 'tests - results' }
ChGameSessionTest >> testClaimDraw [
	"The one who has to move can claim before the move that repeats the position."

	self playTwoPersonsFrom: ChPosition initial fen.
	self play: 'Nf3 Nf6 Ng1 Ng8 Nf3 Nf6'.
	self deny: session canClaimDraw.
	self play: 'Ng1'.
	self assert: session canClaimDraw.
	self play: 'Ng8'.
	self assert: session canClaimDraw.
	session claimDraw.
	self assert: session status equals: 'Draw: the same position three times (1/2-1/2)'.
	self assert: session game result equals: '1/2-1/2'
]

{ #category : 'tests' }
ChGameSessionTest >> testCloseStopsAll [

	| changes |
	self playAgainst: ''.
	self play: 'e4'.
	changes := 0.
	session whenChanged: [ changes := changes + 1 ].
	session close.
	self assert: computer hasQuit.
	self answer.
	self assert: changes equals: 0
]

{ #category : 'tests' }
ChGameSessionTest >> testClosedSessionStartsNothing [
	"A dialog can still ask for a game when the window is closed."

	session close.
	self playAgainst: 'e5'.
	self play: 'e4'.
	self assertEmpty: computer searches.
	self deny: session isThinking
]

{ #category : 'tests' }
ChGameSessionTest >> testComputerAnswers [

	self playAgainst: 'e5 Nc6'.
	self play: 'e4'.
	self assert: session status equals: 'Script is thinking'.
	self answer.
	self assertMoves: 'e4 e5'.
	self assert: session node identicalTo: session game last.
	self assert: session status equals: 'White to move'.
	self play: 'Nf3'.
	self answer.
	self assertMoves: 'e4 e5 Nf3 Nc6'
]

{ #category : 'tests' }
ChGameSessionTest >> testComputerBegins [

	computer := ChScriptedPlayer moves: 'd4'.
	session start: ChPosition initial white: computer black: ChPerson new.
	self deny: session canTakeBack.
	self answer.
	self assertMoves: 'd4'.
	self deny: session canTakeBack.
	self assert: session movableColors equals: #( #black )
]

{ #category : 'tests' }
ChGameSessionTest >> testErrorOfTheComputer [
	"The person can take the move back and try again."

	self playAgainst: 'xx e5'.
	self play: 'e4'.
	self answer.
	self assert: session status equals: 'Script cannot play: no idea'.
	session takeBack.
	self assert: session status equals: 'White to move'.
	self play: 'e4'.
	self answer.
	self assertMoves: 'e4 e5'
]

{ #category : 'tests' }
ChGameSessionTest >> testLookingBackDuringTheThinking [
	"The answer comes, and the person still looks at the place that they chose."

	self playAgainst: 'e5'.
	self play: 'e4'.
	session showFirst.
	self answer.
	self assertMoves: 'e4 e5'.
	self assert: session node isRoot
]

{ #category : 'tests' }
ChGameSessionTest >> testNewGameLetsTheOldPlayersGo [

	| old |
	self playAgainst: ''.
	old := computer.
	self play: 'e4'.
	self playAgainst: ''.
	self assert: old hasQuit.
	self assert: old searches last isStopped
]

{ #category : 'tests' }
ChGameSessionTest >> testOpenGame [
	"The moves do not say why White has won, so the text does not either."

	session openGame: (ChGame fromPgn: '[White "Anna"] [Result "1-0"] 1. e4 e5 1-0').
	self assert: session node isRoot.
	self assert: session status equals: 'White wins (1-0)'.
	self assert: (session nameAt: #white) equals: 'Anna'.
	self assert: (session nameAt: #black) isNil.
	self play: 'd4'.
	self assert: session game result equals: '*'
]

{ #category : 'tests' }
ChGameSessionTest >> testOtherMoveStartsANewLine [

	self playAgainst: 'e5 d5'.
	self play: 'e4'.
	self answer.
	session showFirst.
	self play: 'd4'.
	self answer.
	self assertMoves: 'd4 d5'.
	self assert: (session game root children collect: [ :node | node san ]) equals: #( 'd4' 'e4' )
]

{ #category : 'tests - results' }
ChGameSessionTest >> testResign [

	self playAgainst: ''.
	self play: 'e4'.
	session resign.
	self assert: computer searches last isStopped.
	self assert: session status equals: 'Black wins by resignation (0-1)'.
	self assert: session game result equals: '0-1'
]

{ #category : 'tests - results' }
ChGameSessionTest >> testResignAfterAnError [
	"The result takes the place of the error."

	self playAgainst: 'xx'.
	self play: 'e4'.
	self answer.
	self assert: session status equals: 'Script cannot play: no idea'.
	session resign.
	self assert: session status equals: 'Black wins by resignation (0-1)'
]

{ #category : 'tests' }
ChGameSessionTest >> testSameMoveOnlyShowsTheNextPosition [

	self playAgainst: 'e5'.
	self play: 'e4'.
	self answer.
	session showFirst.
	self play: 'e4'.
	self assertMoves: 'e4 e5'.
	self assert: computer searches size equals: 1
]

{ #category : 'tests - results' }
ChGameSessionTest >> testStalemate [

	self playTwoPersonsFrom: '7k/8/5KQ1/8/8/8/8/8 w - - 0 1'.
	self play: 'Qf7'.
	self assert: session status equals: 'Draw: stalemate (1/2-1/2)'
]

{ #category : 'tests' }
ChGameSessionTest >> testTags [

	self playAgainst: ''.
	self assert: (session game tagAt: 'Black') equals: 'Script'.
	self assert: ((session game tagAt: 'Date') matchesRegex: '\d\d\d\d\.\d\d\.\d\d')
]

{ #category : 'tests - take back' }
ChGameSessionTest >> testTakeBackBetweenPersons [

	self playTwoPersonsFrom: ChPosition initial fen.
	self play: 'e4 e5'.
	session takeBack.
	self assertMoves: 'e4'
]

{ #category : 'tests - take back' }
ChGameSessionTest >> testTakeBackDuringTheThinking [
	"The search stops, and its move comes too late."

	self playAgainst: ''.
	self play: 'e4'.
	session takeBack.
	self assert: computer searches last isStopped.
	self answer.
	self assertMoves: ''.
	self deny: session canTakeBack
]

{ #category : 'tests - take back' }
ChGameSessionTest >> testTakeBackFromTheComputer [
	"Both the answer and the move before it go away."

	self playAgainst: 'e5 Nc6'.
	self play: 'e4'.
	self answer.
	self play: 'Nf3'.
	self answer.
	session takeBack.
	self assertMoves: 'e4 e5'.
	self assert: session status equals: 'White to move'
]

{ #category : 'tests - take back' }
ChGameSessionTest >> testTakeBackTheLastMoveOfAGame [

	self playTwoPersonsFrom: ChPosition initial fen.
	self play: 'f3 e5 g4 Qh4'.
	self assert: session movableColors equals: #(  ).
	session takeBack.
	self assert: session game result equals: '*'.
	self assert: session movableColors equals: #( #white #black )
]

{ #category : 'tests - results' }
ChGameSessionTest >> testTwoComputersEndARepetition [
	"After seven moves, Black can bring the first position for the third time."

	session
		start: ChPosition initial
		white: (ChScriptedPlayer moves: 'Nf3 Ng1 Nf3 Ng1')
		black: (ChScriptedPlayer moves: 'Nf6 Ng8 Nf6 Ng8').
	7 timesRepeat: [ self answer ].
	self assert: session outcome reason equals: #threefoldRepetition.
	self deny: session isThinking.
	self assert: session movableColors equals: #(  )
]
