"
I test the tree of moves of a game. For example, I check that a second move from the same position becomes a variation.
"
Class {
	#name : 'ChGameTest',
	#superclass : 'ChTestCase',
	#instVars : [
		'game'
	],
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'running' }
ChGameTest >> setUp [

	super setUp.
	game := ChGame new
]

{ #category : 'tests' }
ChGameTest >> testIllegalMoveIsRefused [

	self should: [ game play: (ChMove from: #e2 to: #e5) ] raise: ChIllegalMove.
	self assertEmpty: game root children
]

{ #category : 'tests' }
ChGameTest >> testMainLine [

	game playSan: 'e4'.
	game playUci: 'e7e5'.
	self assertCollection: (game root mainLine collect: [ :node | node san ] as: Array) equals: #( 'e4' 'e5' ).
	self assert: game position equals: (ChPosition initial playAllSan: 'e4 e5')
]

{ #category : 'tests' }
ChGameTest >> testNewGameHasTheSevenTags [

	self assert: game tags keys asArray equals: #( 'Event' 'Site' 'Date' 'Round' 'White' 'Black' 'Result' ).
	self assert: game result equals: '*'
]

{ #category : 'tests' }
ChGameTest >> testPositionIsInTheTags [

	| fen |
	fen := '4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'.
	self assert: ((ChGame from: (self position: fen)) tagAt: 'FEN') equals: fen.
	self assert: ((ChGame from: (ChPosition chess960: 0)) tagAt: 'Variant') equals: 'Chess960'
]

{ #category : 'tests' }
ChGameTest >> testPromoteAndRemove [

	| first second |
	first := game root playSan: 'e4'.
	second := game root playSan: 'd4'.
	self deny: second isMainLine.
	game root promote: second.
	self assert: second isMainLine.
	game root remove: second.
	self assert: game root next identicalTo: first
]

{ #category : 'tests' }
ChGameTest >> testResultIsInTheTag [

	game result: '1/2-1/2'.
	self assert: (game tagAt: 'Result') equals: '1/2-1/2'.
	self should: [ game result: '2-0' ] raise: NotFound
]

{ #category : 'tests' }
ChGameTest >> testSameMoveIsOneNode [

	self assert: (game root playSan: 'e4') identicalTo: (game root playSan: 'e4').
	self assert: game root children size equals: 1
]

{ #category : 'tests' }
ChGameTest >> testTagsThatPgnCannotWrite [

	self should: [ game tagAt: 'White Elo' put: '2000' ] raise: ChError.
	game tagAt: 'Event' put: (self lines: #( 'two' 'lines' )).
	self assert: (game tagAt: 'Event') equals: 'two lines'
]
