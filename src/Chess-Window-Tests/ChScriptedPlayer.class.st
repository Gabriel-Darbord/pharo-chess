"
I am a computer player for tests: I play the moves that I was given, or think without an end when there is none left.

	ChScriptedPlayer moves: 'e5 Nc6'
"
Class {
	#name : 'ChScriptedPlayer',
	#superclass : 'ChPlayer',
	#instVars : [
		'moves',
		'searches',
		'hasQuit'
	],
	#category : 'Chess-Window-Tests',
	#package : 'Chess-Window-Tests'
}

{ #category : 'accessing' }
ChScriptedPlayer class >> choiceOrder [

	^ 100
]

{ #category : 'accessing' }
ChScriptedPlayer class >> choices [
	"Nobody chooses me in a window."

	^ #(  )
]

{ #category : 'instance creation' }
ChScriptedPlayer class >> moves: aString [

	^ self new
		  moves: aString;
		  yourself
]

{ #category : 'testing' }
ChScriptedPlayer >> hasQuit [

	^ hasQuit
]

{ #category : 'initialization' }
ChScriptedPlayer >> initialize [

	super initialize.
	self moves: ''.
	searches := OrderedCollection new.
	hasQuit := false
]

{ #category : 'accessing' }
ChScriptedPlayer >> moves: aString [

	moves := aString substrings asOrderedCollection
]

{ #category : 'accessing' }
ChScriptedPlayer >> name [

	^ 'Script'
]

{ #category : 'playing' }
ChScriptedPlayer >> quit [

	hasQuit := true.
	super quit
]

{ #category : 'playing' }
ChScriptedPlayer >> search: aPosition [

	| search |
	search := ChScriptedSearch new
		          position: aPosition;
		          yourself.
	searches add: search.
	moves ifNotEmpty: [ search answer: moves removeFirst ].
	^ search
]

{ #category : 'accessing' }
ChScriptedPlayer >> searches [

	^ searches
]

{ #category : 'playing' }
ChScriptedPlayer >> stop [

	searches ifNotEmpty: [ searches last stop ]
]
