"
I test the texts that go to an engine and come back: limits, options, scores and lines of play. For example, I check that a score of 35 is printed as `+0.35`.
"
Class {
	#name : 'ChEngineTextTest',
	#superclass : 'TestCase',
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'helpers' }
ChEngineTextTest >> lineFrom: aString in: aPosition [

	^ ChEngineLine fromInfo: aString substrings in: aPosition
]

{ #category : 'tests' }
ChEngineTextTest >> testInfoWithoutALine [

	self assert: (self lineFrom: 'string score cp 1 pv e2e4' in: ChPosition initial) isNil.
	self assert: (self lineFrom: 'depth 3 currmove e2e4' in: ChPosition initial) isNil.
	self assert: (self lineFrom: 'depth' in: ChPosition initial) isNil
]

{ #category : 'tests' }
ChEngineTextTest >> testLimits [

	self assert: ChSearchLimit none uci equals: 'go infinite'.
	self assert: (ChSearchLimit time: 1.5 seconds) uci equals: 'go movetime 1500'.
	self assert: ((ChSearchLimit depth: 12) nodes: 5000) uci equals: 'go depth 12 nodes 5000'.
	self assert: (ChSearchLimit mate: 3) uci equals: 'go mate 3'.
	self
		assert: ((ChSearchLimit whiteTime: 1 minute blackTime: 0 seconds)
				 whiteIncrement: 1 second blackIncrement: 2 seconds;
				 movesToGo: 5) uci
		equals: 'go wtime 60000 btime 1 winc 1000 binc 2000 movestogo 5'
]

{ #category : 'tests' }
ChEngineTextTest >> testLine [

	| line position |
	position := ChPosition initial playSan: 'e4'.
	line := self lineFrom: 'depth 12 seldepth 18 multipv 2 score cp -31 lowerbound nodes 4500 nps 900000 time 5 pv e7e5 g1f3 e1e8 b8c6' in: position.
	self assert: line depth equals: 12.
	self assert: line rank equals: 2.
	self assert: line score equals: (ChEngineScore centipawns: -31).
	self assert: line scoreForWhite equals: (ChEngineScore centipawns: 31).
	self assert: line bound equals: #lower.
	self assert: line nodes equals: 4500.
	self assert: line time equals: 5 milliSeconds.
	self assert: line sanText equals: '1... e5 2. Nf3'.
	self assert: line moves equals: {
			(ChMove from: #e7 to: #e5).
			(ChMove from: #g1 to: #f3) }
]

{ #category : 'tests' }
ChEngineTextTest >> testOptions [

	| option |
	option := ChUciOption fromText: 'name Skill Level min type spin default 20 min 0 max 20'.
	self assert: option name equals: 'Skill Level min'.
	self assert: option default equals: '20'.
	self assert: (option textOf: 5) equals: '5'.
	self should: [ option textOf: 21 ] raise: ChEngineError.
	option := ChUciOption fromText: 'name Style type combo default Normal var Solid var Very Risky'.
	self assertCollection: option choices equals: #( 'Solid' 'Very Risky' ) asOrderedCollection.
	self should: [ option textOf: 'Risky' ] raise: ChEngineError.
	option := ChUciOption fromText: 'name Ponder type check default false'.
	self assert: (option textOf: true) equals: 'true'.
	option := ChUciOption fromText: 'name File type string default <empty>'.
	self assert: option default equals: ''.
	self should: [ option textOf: (String lf join: #( 'a' 'quit' )) ] raise: ChEngineError
]

{ #category : 'tests' }
ChEngineTextTest >> testScores [

	self assert: (ChEngineScore centipawns: 35) printString equals: '+0.35'.
	self assert: (ChEngineScore centipawns: -1205) printString equals: '-12.05'.
	self assert: (ChEngineScore centipawns: 0) printString equals: '0.00'.
	self assert: (ChEngineScore mateIn: 3) printString equals: '#3'.
	self assert: (ChEngineScore mateIn: 3) negated equals: (ChEngineScore mateIn: -3)
]
