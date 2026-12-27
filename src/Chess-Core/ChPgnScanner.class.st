"
I read the characters of a PGN file for `ChPgnReader`, and know the line and the column of the next one.

	| scanner |
	scanner := ChPgnScanner on: '1. e4 {good}' readStream.
	scanner peek. ""$1""
	scanner nextWord. ""'1'""

I hold one line at a time, so a file of any size can be read. `peek` goes over blanks and line ends to the next character that matters. I leave out the lines that start with `%`, which PGN keeps for other programs.
"
Class {
	#name : 'ChPgnScanner',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'line',
		'lineNumber',
		'index',
		'isAfterBlankLine'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChPgnScanner class >> on: aStream [

	^ self new setStream: aStream
]

{ #category : 'accessing' }
ChPgnScanner >> column [
	"Answer the column of the next character."

	^ index
]

{ #category : 'private' }
ChPgnScanner >> hasByteOrderMark [
	"A file in UTF-8 can start with a mark that belongs to no line."

	^ lineNumber = 1 and: [ line isNotNil and: [ line isNotEmpty and: [ line first codePoint = 16rFEFF ] ] ]
]

{ #category : 'accessing' }
ChPgnScanner >> isAfterBlankLine [
	"Answer whether a blank line, or nothing, comes before the line I am on."

	^ isAfterBlankLine
]

{ #category : 'private' }
ChPgnScanner >> isAtFirstTag [

	^ isAfterBlankLine and: [ line beginsWith: '[' ]
]

{ #category : 'accessing' }
ChPgnScanner >> lineNumber [

	^ lineNumber
]

{ #category : 'scanning' }
ChPgnScanner >> nextComment [
	"Answer the text up to the next closing brace, which can be on another line, and pass the brace. Answer nil when there is none."

	^ String streamContents: [ :contents |
		  | end |
		  [ (end := line indexOf: $} startingAt: index) = 0 ] whileTrue: [
			  contents
				  << self restOfLine;
				  lf.
			  self nextLine.
			  line ifNil: [ ^ nil ] ].
		  contents << (line copyFrom: index to: end - 1).
		  index := end + 1 ]
]

{ #category : 'scanning' }
ChPgnScanner >> nextDigits [

	^ self nextUntil: [ :character | (character between: $0 and: $9) not ]
]

{ #category : 'private' }
ChPgnScanner >> nextLine [

	isAfterBlankLine := line isNotNil and: [ line isAllSeparators ].
	line := stream nextLine.
	lineNumber := lineNumber + 1.
	index := self hasByteOrderMark
		         ifTrue: [ 2 ]
		         ifFalse: [ 1 ]
]

{ #category : 'scanning' }
ChPgnScanner >> nextMark [
	"Answer the next characters that are ! or ?."

	^ self nextUntil: [ :character | ('!?' includes: character) not ]
]

{ #category : 'scanning' }
ChPgnScanner >> nextString [
	"Answer the text up to the next double quote on the line, and pass the quote. Answer nil when there is none."

	^ String streamContents: [ :contents |
		  | character |
		  [
		  index > line size ifTrue: [ ^ nil ].
		  character := line at: index.
		  index := index + 1.
		  character = $" ] whileFalse: [
			  (character = $\ and: [ index <= line size and: [ '"\' includes: (line at: index) ] ]) ifTrue: [
				  character := line at: index.
				  index := index + 1 ].
			  contents nextPut: character ] ]
]

{ #category : 'scanning' }
ChPgnScanner >> nextTagName [

	^ self nextUntil: [ :character | (character isAlphaNumeric or: [ '_+#=:-' includes: character ]) not ]
]

{ #category : 'private' }
ChPgnScanner >> nextTextLine [

	[
	self nextLine.
	line isNotNil and: [ line beginsWith: '%' ] ] whileTrue
]

{ #category : 'private' }
ChPgnScanner >> nextUntil: aBlock [

	| start |
	start := index.
	[ index <= line size and: [ (aBlock value: (line at: index)) not ] ] whileTrue: [ index := index + 1 ].
	^ line copyFrom: start to: index - 1
]

{ #category : 'scanning' }
ChPgnScanner >> nextWord [
	"Answer the characters up to a blank or to one that PGN gives a meaning of its own."

	^ self nextUntil: [ :character | character isSeparator or: [ '.()[]{}<>;$!?"' includes: character ] ]
]

{ #category : 'scanning' }
ChPgnScanner >> peek [
	"Go to the next character that is not blank, and answer it without passing it. Answer nil at the end."

	[ line isNil ] whileFalse: [
		[ index <= line size ] whileTrue: [
			| character |
			character := line at: index.
			character isSeparator ifFalse: [ ^ character ].
			index := index + 1 ].
		self nextTextLine ].
	^ nil
]

{ #category : 'scanning' }
ChPgnScanner >> peekTagName [
	"Answer the name of the tag that starts at the next character, without passing it."

	| start name |
	start := index.
	index := index + 1.
	name := self nextTagName.
	index := start.
	^ name
]

{ #category : 'scanning' }
ChPgnScanner >> restOfLine [
	"Answer what is left of the line."

	| rest |
	rest := line copyFrom: index to: line size.
	index := line size + 1.
	^ rest
]

{ #category : 'initialization' }
ChPgnScanner >> setStream: aStream [

	stream := aStream.
	line := ''.
	lineNumber := 0.
	index := 1.
	isAfterBlankLine := true
]

{ #category : 'scanning' }
ChPgnScanner >> skip [
	"Pass one character."

	index := index + 1
]

{ #category : 'scanning' }
ChPgnScanner >> skipToNextGame [
	"Go to the next line that starts a tag after a blank line. I can be at its start already."

	[ line isNil or: [ index = 1 and: [ self isAtFirstTag ] ] ] whileFalse: [ self nextTextLine ]
]
