"
I test how the opponent judges a position. My best check: a position and its mirror, with the colours exchanged, are worth the same.
"
Class {
	#name : 'ChEvaluatorTest',
	#superclass : 'TestCase',
	#category : 'Chess-Opponent-Tests',
	#package : 'Chess-Opponent-Tests'
}

{ #category : 'helpers' }
ChEvaluatorTest >> mirrorOf: aFen [
	"Exchange the colours and turn the board upside down. This helper takes positions without castling and en passant."

	| fields ranks |
	fields := aFen substrings.
	ranks := ($/ split: fields first) reversed collect: [ :rank |
			         rank collect: [ :letter |
					         letter isLowercase
						         ifTrue: [ letter asUppercase ]
						         ifFalse: [ letter asLowercase ] ] ].
	^ String streamContents: [ :stream |
			  ranks do: [ :rank | stream nextPutAll: rank ] separatedBy: [ stream nextPut: $/ ].
			  stream nextPutAll: (fields second = 'w'
					   ifTrue: [ ' b' ]
					   ifFalse: [ ' w' ]).
			  stream nextPutAll: ' - - 0 1' ]
]

{ #category : 'tests' }
ChEvaluatorTest >> testInitialPositionIsEven [

	| toMove |
	toMove := ChEvaluator new valueOf: ChPosition initial.
	self assert: toMove equals: 10
]

{ #category : 'tests' }
ChEvaluatorTest >> testLonelyKingIsWorseInTheCorner [

	self assert: (self valueOf: 'k7/8/2K5/8/8/8/8/3Q4 w - - 0 1') > (self valueOf: '8/8/8/3k4/8/8/8/KQ6 w - - 0 1')
]

{ #category : 'tests' }
ChEvaluatorTest >> testMirrorIsWorthTheSame [

	#( '2rr3k/pp3pp1/1nnqbN1p/3pN3/2pP4/2P3Q1/PPB4P/R4RK1 w - - 0 1' '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1'
	   '4k3/8/3P4/8/8/3p4/7P/4K3 w - - 0 1' '8/8/8/4k3/8/8/8/KQ6 w - - 0 1' '1k1r4/pp1b1R2/3q2pp/4p3/2B5/4Q3/PPP2B2/2K5 b - - 0 1'
	   '6k1/5ppp/8/8/8/8/r4PPP/3R2K1 b - - 0 1' ) do: [ :fen |
		self assert: (self valueOf: fen) equals: (self valueOf: (self mirrorOf: fen)) ]
]

{ #category : 'tests' }
ChEvaluatorTest >> testPassedPawnGrows [

	| near far |
	far := self valueOf: '4k3/8/8/8/8/3P4/8/4K3 w - - 0 1'.
	near := self valueOf: '4k3/8/3P4/8/8/8/8/4K3 w - - 0 1'.
	self assert: near > (far + 50)
]

{ #category : 'tests' }
ChEvaluatorTest >> testValueIsForTheSideToMove [

	self assert: (self valueOf: '4k3/8/8/8/8/8/8/Q3K3 w - - 0 1') > 900.
	self assert: (self valueOf: '4k3/8/8/8/8/8/8/Q3K3 b - - 0 1') < -900
]

{ #category : 'helpers' }
ChEvaluatorTest >> valueOf: aFen [

	^ ChEvaluator new valueOf: (ChPosition fromFen: aFen)
]
