"
I am one side of a game: a person, or a program that chooses its moves. A window asks me for the next move without knowing which one I am:

	player isPerson ifFalse: [
		(player search: position) whenOver: [ :search | self play: search bestMove ] ]

`ChPlayer choices` answers one player of each sort that the image has, so a package that brings a new sort of player only has to make a subclass of me. A player holds nothing until its first `search:`, and `quit` frees what it holds.

My subclasses say their `name`. A program also answers a `ChMoveSearch` to `search:`, at once, and knows how to `stop` it.
"
Class {
	#name : 'ChPlayer',
	#superclass : 'Object',
	#category : 'Chess-Core-Players',
	#package : 'Chess-Core',
	#tag : 'Players'
}

{ #category : 'accessing' }
ChPlayer class >> choiceOrder [
	"Say where my players stand among the choices."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
ChPlayer class >> choices [
	"Answer new players to choose from, a person first. My subclasses answer their own."

	^ (self allSubclasses sorted: #choiceOrder ascending) flatCollect: [ :each | each choices ]
]

{ #category : 'testing' }
ChPlayer >> isPerson [

	^ false
]

{ #category : 'accessing' }
ChPlayer >> name [

	^ self subclassResponsibility
]

{ #category : 'testing' }
ChPlayer >> needsProgram [
	"Answer whether I run a program of the computer. Then `program` answers its path, and `program:` sets it."

	^ false
]

{ #category : 'printing' }
ChPlayer >> printOn: aStream [

	aStream << self class name << ' (' << self name << ')'
]

{ #category : 'playing' }
ChPlayer >> quit [
	"Stop thinking and free what I hold. I may not make the sender wait."

	self stop
]

{ #category : 'playing' }
ChPlayer >> search: aPosition [
	"Answer at once a `ChMoveSearch`, which goes on in the background."

	^ self subclassResponsibility
]

{ #category : 'playing' }
ChPlayer >> stop [
	"Stop thinking, if I think."

	
]
