"
I say that a move is not legal in a position. I know both.

	[ ChPosition initial play: (ChMove from: 'e2' to: 'e5') ]
		on: ChIllegalMove
		do: [ :error | error move ] ""a ChMove (e2e5)""
"
Class {
	#name : 'ChIllegalMove',
	#superclass : 'ChError',
	#instVars : [
		'move',
		'position'
	],
	#category : 'Chess-Core-Errors',
	#package : 'Chess-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
ChIllegalMove >> move [

	^ move
]

{ #category : 'accessing' }
ChIllegalMove >> position [

	^ position
]

{ #category : 'signaling' }
ChIllegalMove >> signalMove: aMove position: aPosition [

	move := aMove.
	position := aPosition.
	^ self signal: aMove uci , ' is not legal'
]
