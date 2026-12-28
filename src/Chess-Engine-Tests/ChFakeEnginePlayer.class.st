"
I am a `ChEnginePlayer` whose engine is a `ChFakeConnection`, so tests need no program.
"
Class {
	#name : 'ChFakeEnginePlayer',
	#superclass : 'ChEnginePlayer',
	#instVars : [
		'connection'
	],
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'accessing' }
ChFakeEnginePlayer class >> choices [
	"Nobody chooses me in a window."

	^ #(  )
]

{ #category : 'accessing' }
ChFakeEnginePlayer >> connection [

	^ connection
]

{ #category : 'initialization' }
ChFakeEnginePlayer >> initialize [

	super initialize.
	connection := ChFakeConnection new
]

{ #category : 'private' }
ChFakeEnginePlayer >> newEngine [

	^ (ChUciEngine on: connection)
		  start;
		  yourself
]
