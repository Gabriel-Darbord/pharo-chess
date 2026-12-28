"
I am a person, who plays on the board. Nobody can ask me to search a move.
"
Class {
	#name : 'ChPerson',
	#superclass : 'ChPlayer',
	#category : 'Chess-Core-Players',
	#package : 'Chess-Core',
	#tag : 'Players'
}

{ #category : 'accessing' }
ChPerson class >> choiceOrder [

	^ 1
]

{ #category : 'accessing' }
ChPerson class >> choices [

	^ { self new }
]

{ #category : 'testing' }
ChPerson >> isPerson [

	^ true
]

{ #category : 'accessing' }
ChPerson >> name [

	^ 'Person'
]

{ #category : 'playing' }
ChPerson >> search: aPosition [

	self shouldNotImplement
]
