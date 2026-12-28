"
I am a search of the opponent in Pharo. `ChOpponent>>search:` makes me and starts me. My process ends with me, soon after `stop`.
"
Class {
	#name : 'ChOpponentSearch',
	#superclass : 'ChMoveSearch',
	#instVars : [
		'opponent',
		'isStopped'
	],
	#category : 'Chess-Opponent',
	#package : 'Chess-Opponent'
}

{ #category : 'instance creation' }
ChOpponentSearch class >> of: anOpponent in: aPosition [

	^ self new setOpponent: anOpponent position: aPosition
]

{ #category : 'initialization' }
ChOpponentSearch >> initialize [

	super initialize.
	isStopped := false
]

{ #category : 'testing' }
ChOpponentSearch >> isStopped [

	^ isStopped
]

{ #category : 'private' }
ChOpponentSearch >> run [
	"Whatever ends this process, who waits for me goes on."

	[
		[ self endWithMove: (opponent moveFor: self) ]
			on: Error
			do: [ :error | self endWithError: error description ] ] ifCurtailed: [
		self endWithError: 'the process of the search was ended' ]
]

{ #category : 'initialization' }
ChOpponentSearch >> setOpponent: anOpponent position: aPosition [

	opponent := anOpponent.
	position := aPosition
]

{ #category : 'running' }
ChOpponentSearch >> start [
	"Below the priority of user code, the windows go on while I think."

	[ self run ] forkAt: Processor userBackgroundPriority named: 'Chess opponent'
]

{ #category : 'running' }
ChOpponentSearch >> stop [

	isStopped := true
]
