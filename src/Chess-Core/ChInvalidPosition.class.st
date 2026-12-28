"
I say that a position cannot be used, because the rules have no answer for it: a side without a king, a pawn on the first rank, or a king that can be captured. `square` is where the fault is, or 0 when it is on no square.

	| board |
	board := ByteArray new: 64.
	[ ChPosition board: board isWhiteToMove: true ]
		on: ChInvalidPosition
		do: [ :error | error messageText ] ""'White has no king'""
"
Class {
	#name : 'ChInvalidPosition',
	#superclass : 'ChError',
	#instVars : [
		'square'
	],
	#category : 'Chess-Core-Errors',
	#package : 'Chess-Core',
	#tag : 'Errors'
}

{ #category : 'signaling' }
ChInvalidPosition >> signal: aString square: anInteger [

	square := anInteger.
	^ self signal: aString
]

{ #category : 'accessing' }
ChInvalidPosition >> square [
	"Answer the square with the fault, or 0."

	^ square
]
