"
I carry lines of text to an engine and back. A `ChUciEngine` opens me, and closes me when it ends:

	connection open.
	connection send: 'uci'.
	connection nextLines. ""an Array of the lines that came since the last time""
	connection isAlive.
	connection close

I never wait for a line: `nextLines` answers an empty array when there is none.

My subclass `ChEngineProcess` runs a program on this computer. Another subclass could reach an engine over a network.
"
Class {
	#name : 'ChEngineConnection',
	#superclass : 'Object',
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'running' }
ChEngineConnection >> close [
	"Answer when the engine has ended. It got the order to quit already, unless it failed."

	^ self subclassResponsibility
]

{ #category : 'testing' }
ChEngineConnection >> isAlive [

	^ self subclassResponsibility
]

{ #category : 'talking' }
ChEngineConnection >> nextLines [
	"Answer the lines that came since the last time, without waiting for one."

	^ self subclassResponsibility
]

{ #category : 'running' }
ChEngineConnection >> open [
	"Reach the engine, or signal ChEngineError."

	^ self subclassResponsibility
]

{ #category : 'talking' }
ChEngineConnection >> send: aLine [
	"Do not fail when the engine has ended: `isAlive` tells it."

	^ self subclassResponsibility
]
