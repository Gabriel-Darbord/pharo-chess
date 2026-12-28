"
I stand for an engine in tests: I keep the orders that I get, and answer them as I was told.

	connection := ChFakeConnection new.
	connection at: 'go infinite' answer: #( 'info depth 1 score cp 20 pv e2e4' ).
	connection at: 'stop' answer: #( 'bestmove e2e4' )
"
Class {
	#name : 'ChFakeConnection',
	#superclass : 'ChEngineConnection',
	#instVars : [
		'isAlive',
		'answers',
		'orders',
		'pending'
	],
	#category : 'Chess-Engine-Tests',
	#package : 'Chess-Engine-Tests'
}

{ #category : 'accessing' }
ChFakeConnection >> at: anOrder answer: lines [

	answers at: anOrder put: lines
]

{ #category : 'running' }
ChFakeConnection >> close [

	isAlive := false
]

{ #category : 'initialization' }
ChFakeConnection >> initialize [

	super initialize.
	isAlive := false.
	orders := OrderedCollection new.
	pending := OrderedCollection new.
	answers := Dictionary new.
	self at: 'uci' answer: #( 'Some engine 1.0' 'id name Some engine' 'id author Somebody' 'option name MultiPV type spin default 1 min 1 max 5'
		   'option name Hash type spin default 16 min 1 max 1024' 'option name Clear Hash type button' 'uciok' )
]

{ #category : 'testing' }
ChFakeConnection >> isAlive [

	^ isAlive
]

{ #category : 'talking' }
ChFakeConnection >> nextLines [

	| lines |
	lines := pending asArray.
	pending removeAll.
	^ lines
]

{ #category : 'running' }
ChFakeConnection >> open [

	isAlive := true
]

{ #category : 'accessing' }
ChFakeConnection >> orders [
	"Answer what I was sent, in this order."

	^ orders
]

{ #category : 'accessing' }
ChFakeConnection >> say: aLine [

	pending add: aLine
]

{ #category : 'talking' }
ChFakeConnection >> send: aLine [

	orders add: aLine.
	pending addAll: (answers at: aLine ifAbsent: [ #(  ) ])
]
