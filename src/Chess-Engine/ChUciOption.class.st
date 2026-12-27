"
I am an option of an engine, as it describes me:

	| option |
	option := ChUciOption fromText: 'name Hash type spin default 16 min 1 max 33554432'.
	option name. ""'Hash'""
	option type. ""'spin'""
	option maximum. ""33554432""

The type is 'check' for true or false, 'spin' for an integer, 'combo' for one of my choices, 'string', or 'button' for an action without a value.
"
Class {
	#name : 'ChUciOption',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'default',
		'minimum',
		'maximum',
		'choices'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChUciOption class >> fromText: aString [
	"The text is what follows `option` in the line of the engine."

	^ self new setText: aString
]

{ #category : 'testing' }
ChUciOption >> accepts: aString [

	type = 'check' ifTrue: [ ^ #( 'true' 'false' ) includes: aString ].
	type = 'combo' ifTrue: [ ^ choices includes: aString ].
	type = 'spin' ifTrue: [ ^ self acceptsNumber: aString ].
	^ (aString includesAny: String crlf) not
]

{ #category : 'testing' }
ChUciOption >> acceptsNumber: aString [

	| number |
	number := Integer readFrom: aString ifFail: [ ^ false ].
	^ number asString = aString and: [ number between: minimum and: maximum ]
]

{ #category : 'accessing' }
ChUciOption >> choices [

	^ choices
]

{ #category : 'accessing' }
ChUciOption >> default [
	"Answer the text of the value at the start, or nil for a button."

	^ default
]

{ #category : 'initialization' }
ChUciOption >> initialize [

	super initialize.
	name := type := ''.
	choices := OrderedCollection new
]

{ #category : 'accessing' }
ChUciOption >> maximum [

	^ maximum
]

{ #category : 'accessing' }
ChUciOption >> minimum [

	^ minimum
]

{ #category : 'accessing' }
ChUciOption >> name [

	^ name
]

{ #category : 'printing' }
ChUciOption >> printOn: aStream [

	aStream << 'a ChUciOption (' << name << ' ' << type << ')'
]

{ #category : 'private' }
ChUciOption >> setField: key to: aString [

	key = 'name' ifTrue: [ name := aString ].
	key = 'type' ifTrue: [ type := aString ].
	key = 'default' ifTrue: [
		default := aString = '<empty>'
			           ifTrue: [ '' ]
			           ifFalse: [ aString ] ].
	key = 'min' ifTrue: [ minimum := aString asInteger ].
	key = 'max' ifTrue: [ maximum := aString asInteger ].
	key = 'var' ifTrue: [ choices add: aString ]
]

{ #category : 'initialization' }
ChUciOption >> setText: aString [
	"A name and a value can have several words. They go on until the next word that has a meaning."

	| key words |
	key := nil.
	words := OrderedCollection new.
	aString substrings do: [ :word |
		(self startsField: word after: key)
			ifTrue: [
				self setField: key to: (' ' join: words).
				key := word.
				words := OrderedCollection new ]
			ifFalse: [ words add: word ] ].
	self setField: key to: (' ' join: words)
]

{ #category : 'private' }
ChUciOption >> startsField: word after: key [
	"The name goes on until the type, because it can have a word such as `min` in it."

	key = 'name' ifTrue: [ ^ word = 'type' ].
	^ #( 'name' 'type' 'default' 'min' 'max' 'var' ) includes: word
]

{ #category : 'converting' }
ChUciOption >> textOf: aValue [
	"Answer the value as UCI writes it, or signal ChEngineError when I cannot have it."

	| text |
	text := aValue
		        ifNil: [ '' ]
		        ifNotNil: [ aValue asString ].
	(self accepts: text) ifFalse: [ ChEngineError signal: ('The option {1} cannot be {2}' format: { name. text printString }) ].
	^ text
]

{ #category : 'accessing' }
ChUciOption >> type [

	^ type
]
