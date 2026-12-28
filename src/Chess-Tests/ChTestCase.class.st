"
I am the superclass of the tests of chess. I play moves written with the names of their squares, without a parser:

	self play: 'e2e4 e7e5 g1f3' from: ChPosition initial
"
Class {
	#name : 'ChTestCase',
	#superclass : 'TestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'testing' }
ChTestCase class >> isAbstract [

	^ self = ChTestCase
]

{ #category : 'helpers' }
ChTestCase >> lines: aCollection [

	^ String lf join: aCollection
]

{ #category : 'helpers' }
ChTestCase >> play: aString from: aPosition [
	"Castling is written as the king going to its rook."

	^ aString substrings
		  inject: aPosition
		  into: [ :position :squares | position play: (ChMove from: (squares first: 2) to: (squares last: 2)) ]
]

{ #category : 'helpers' }
ChTestCase >> position: aFen [

	^ ChPosition fromFen: aFen
]
