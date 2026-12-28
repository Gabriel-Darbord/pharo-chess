"
I write games in PGN on a stream of characters:

	'games.pgn' asFileReference writeStreamDo: [ :stream |
		| writer |
		writer := ChPgnWriter on: stream.
		games do: [ :game | writer write: game ] ]

`ChPgnReader` reads the same game back: the same tags, moves, comments, variations, marks and result.

I start a new line before a move that would end after column 79. A comment keeps its own lines, whatever their length, because a line end inside it is part of the text. PGN cannot write a closing brace between braces, so a comment that has one is written with `;`, one line after the other.
"
Class {
	#name : 'ChPgnWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'column',
		'needsNumber'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChPgnWriter class >> on: aStream [

	^ self new setStream: aStream
]

{ #category : 'initialization' }
ChPgnWriter >> setStream: aStream [

	stream := aStream
]

{ #category : 'writing' }
ChPgnWriter >> write: aGame [
	"Write the game and a blank line after it."

	column := 0.
	needsNumber := true.
	aGame tags keysAndValuesDo: [ :name :value | self writeTag: name value: value ].
	aGame tags ifNotEmpty: [ stream lf ].
	self writeComment: aGame root comment.
	self writeMovesAfter: aGame root.
	self writeToken: aGame result.
	stream
		lf;
		lf
]

{ #category : 'private' }
ChPgnWriter >> writeComment: aString [
	"A comment with a brace in it cannot stand between braces: a closing one would end it, and an opening one can look like the comment of another game."

	aString ifEmpty: [ ^ self ].
	needsNumber := true.
	(aString includesAny: '{}') ifTrue: [ ^ self writeLineComment: aString ].
	self writeToken: (String streamContents: [ :token | token << '{ ' << aString << ' }' ]).
	(aString includes: Character lf) ifTrue: [ column := aString lines last size + 2 ]
]

{ #category : 'private' }
ChPgnWriter >> writeLineComment: aString [

	aString linesDo: [ :line |
		self writeToken: '; ' , line.
		stream lf.
		column := 0 ]
]

{ #category : 'private' }
ChPgnWriter >> writeMovesAfter: aNode [
	"Write the main line, and after each of its moves the variations that replace it."

	| node |
	node := aNode.
	[ node next isNil ] whileFalse: [
		self writeNode: node next.
		node children allButFirst do: [ :variation | self writeVariation: variation ].
		node := node next ]
]

{ #category : 'private' }
ChPgnWriter >> writeNode: aNode [

	| position |
	position := aNode parent position.
	(needsNumber or: [ position isWhiteToMove ]) ifTrue: [
		self writeToken: position fullmoveNumber asString , (position isWhiteToMove
				 ifTrue: [ '.' ]
				 ifFalse: [ '...' ]) ].
	needsNumber := false.
	self writeToken: aNode san.
	aNode marks do: [ :mark | self writeToken: '$' , mark asString ].
	self writeComment: aNode comment
]

{ #category : 'private' }
ChPgnWriter >> writeTag: name value: value [

	stream << '[' << name << ' "'.
	value do: [ :character |
		('"\' includes: character) ifTrue: [ stream nextPut: $\ ].
		stream nextPut: character ].
	stream << '"]'.
	stream lf
]

{ #category : 'private' }
ChPgnWriter >> writeToken: aString [
	"Write the text after a space, or on a new line when it would be too long for this one."

	column > 0 ifTrue: [
		column + 1 + aString size > 79
			ifTrue: [
				stream lf.
				column := 0 ]
			ifFalse: [
				stream space.
				column := column + 1 ] ].
	stream << aString.
	column := column + aString size
]

{ #category : 'private' }
ChPgnWriter >> writeVariation: aNode [

	self writeToken: '('.
	needsNumber := true.
	self
		writeComment: aNode commentBefore;
		writeNode: aNode;
		writeMovesAfter: aNode;
		writeToken: ')'.
	needsNumber := true
]
