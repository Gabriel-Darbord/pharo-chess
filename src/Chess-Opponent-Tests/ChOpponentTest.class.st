"
I test that the opponent thinks in the background and stops when it is asked, and that a level wins against a weaker one.
"
Class {
	#name : 'ChOpponentTest',
	#superclass : 'TestCase',
	#category : 'Chess-Opponent-Tests',
	#package : 'Chess-Opponent-Tests'
}

{ #category : 'helpers' }
ChOpponentTest >> assert: aLevel beats: aPlayer in: games [
	"The strongest levels take seconds for a move. A tenth of it is enough here."

	| match |
	aLevel nodes: (aLevel nodes // 10 max: 2000).
	match := ChMatch of: (self playerOf: aLevel) against: aPlayer.
	match play: games.
	self assert: match score > (1 / 2)
]

{ #category : 'accessing' }
ChOpponentTest >> defaultTimeLimit [
	"The tests of strength play whole games, which takes a slow machine more than the usual ten seconds."

	^ 2 minutes
]

{ #category : 'helpers' }
ChOpponentTest >> endless [
	"Answer an opponent that thinks until its time is over."

	^ ChOpponent level: (ChLevel new
			   nodes: 1000000000;
			   yourself)
]

{ #category : 'helpers' }
ChOpponentTest >> playerOf: aLevel [

	| thinker |
	thinker := ChThinker level: aLevel random: (Random seed: 42).
	^ [ :position | thinker bestMoveIn: position ]
]

{ #category : 'helpers' }
ChOpponentTest >> processes [

	^ Process allSubInstances select: [ :process | process name = 'Chess opponent' and: [ process isTerminated not ] ]
]

{ #category : 'tests' }
ChOpponentTest >> testAnErrorReachesWhoWaits [

	self should: [ (ChOpponent level: ChLevel club) bestMoveFor: nil ] raise: ChError
]

{ #category : 'tests' }
ChOpponentTest >> testBestMove [

	| position |
	position := ChPosition fromFen: '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1'.
	self assert: ((ChOpponent level: ChLevel strong) bestMoveFor: position) equals: (ChMove from: 'd1' to: 'd8')
]

{ #category : 'tests - strength' }
ChOpponentTest >> testEachLevelBeatsTheOneBelow [

	(ChLevel all first: 4) overlappingPairsDo: [ :lower :higher | self assert: higher beats: (self playerOf: lower) in: 10 ]
]

{ #category : 'tests - strength' }
ChOpponentTest >> testHighestLevelBeatsRandomMoves [

	| random |
	random := Random seed: 42.
	self assert: ChLevel expert beats: [ :position | position legalMoves atRandom: random ] in: 4
]

{ #category : 'tests' }
ChOpponentTest >> testLevelsAreNamed [

	self
		assertCollection: (ChLevel all collect: [ :level | level name ])
		hasSameElements: #( 'Beginner' 'Casual' 'Club' 'Strong' 'Expert' ).
	self assert: (ChLevel named: 'Club') depth equals: ChLevel club depth.
	self should: [ ChLevel named: 'Champion' ] raise: NotFound
]

{ #category : 'tests' }
ChOpponentTest >> testNewSearchStopsTheOneBefore [

	| opponent first second |
	opponent := self endless.
	first := opponent search: ChPosition initial.
	second := opponent search: (ChPosition initial playSan: 'e4').
	first wait.
	self deny: second isOver.
	second stop.
	second wait.
	self assert: second isOver
]

{ #category : 'tests' }
ChOpponentTest >> testNoMoveInAMate [

	| position |
	position := ChPosition initial playAllSan: 'f3 e5 g4 Qh4'.
	self assert: ((ChOpponent level: ChLevel beginner) bestMoveFor: position) isNil
]

{ #category : 'tests' }
ChOpponentTest >> testSearchAnswersAtOnce [

	| opponent search |
	opponent := self endless.
	search := opponent search: ChPosition initial.
	self deny: search isOver.
	opponent stop.
	self assert: (search bestMove isNil or: [ ChPosition initial isLegal: search bestMove ]).
	self assert: search isOver
]

{ #category : 'tests' }
ChOpponentTest >> testStopEndsTheProcess [

	| before opponent search started |
	before := self processes.
	opponent := self endless.
	search := opponent search: ChPosition initial.
	started := self processes difference: before.
	self assert: started size equals: 1.
	opponent stop.
	search wait.
	10 milliSeconds wait.
	self assertEmpty: (self processes intersection: started)
]

{ #category : 'tests' }
ChOpponentTest >> testWhenOver [

	| done move |
	done := Semaphore new.
	((ChOpponent level: ChLevel club) search: ChPosition initial) whenOver: [ :search |
			move := search bestMove.
			done signal ].
	self deny: (done waitTimeoutSeconds: 20).
	self assert: (ChPosition initial isLegal: move)
]
