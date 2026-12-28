"
I read the characters of a PGN file for `ChPgnReader`, and know the line and the column of the next one.

	| scanner |
	scanner := ChPgnScanner on: '1. e4 {good}' readStream.
	scanner peek. ""$1""
	scanner nextWord. ""'1'""

I hold one line at a time, so a file of any size can be read. `peek` goes over blanks and line ends to the next character that matters. I leave out the lines that start with `%`, which PGN keeps for other programs.

A comment without its closing brace could go on to the end of the file. So `nextComment` keeps the lines that it passes, and puts them back in `pendingLines` when it finds no end. In the text of a comment, only a name and a quoted value between brackets are a tag, see `isAtWholeTag`.
"
Class {
	#name : 'ChPgnScanner',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'line',
		'lineNumber',
		'index',
		'isAfterBlankLine',
		'pendingLines'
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

{ #category : 'testing' }
ChPgnScanner >> isAtFirstMove [
	"Answer whether the first move of a game starts here, after a blank line."

	^ isAfterBlankLine and: [
			  self isAtLineStart and: [
					  | text |
					  text := line trimLeft.
					  (text beginsWith: '1.') and: [ (text beginsWith: '1..') not ] ] ]
]

{ #category : 'private' }
ChPgnScanner >> isAtLineStart [

	^ line isNotNil and: [ (line first: index - 1) isAllSeparators ]
]

{ #category : 'testing' }
ChPgnScanner >> isAtTag [
	"Answer whether a tag starts the line. Programs write commands such as [%clk 0:01:00], which are no tags."

	^ self isAtLineStart and: [
			  | text |
			  text := line trimLeft.
			  (text beginsWith: '[') and: [ (text beginsWith: '[%') not ] ]
]

{ #category : 'testing' }
ChPgnScanner >> isAtWholeTag [
	"Answer whether the line starts with a tag that has a name and a quoted value. The text of a comment can have other brackets, such as [see the diagram]."

	^ self isAtTag and: [ line trimLeft matchesRegex: '\[\s*[\w+#=:\-]+\s*".*"\s*\].*' ]
]

{ #category : 'accessing' }
ChPgnScanner >> lineNumber [

	^ lineNumber
]

{ #category : 'scanning' }
ChPgnScanner >> nextComment [
	"Answer the text up to the next closing brace, which can be on another line, and pass the brace. Answer nil and stay here when the comment has no end: the file has no such brace, or another comment starts first, after the tags of another game."

	| first number start isAfterBlank passed |
	first := line.
	number := lineNumber.
	start := index.
	isAfterBlank := isAfterBlankLine.
	passed := OrderedCollection new.
	^ self textOfCommentPassing: passed ifUnclosed: [
			  pendingLines addAllFirst: passed.
			  line := first.
			  lineNumber := number.
			  index := start.
			  isAfterBlankLine := isAfterBlank.
			  nil ]
]

{ #category : 'scanning' }
ChPgnScanner >> nextDigits [

	^ self nextUntil: [ :character | (character between: $0 and: $9) not ]
]

{ #category : 'private' }
ChPgnScanner >> nextLine [

	isAfterBlankLine := line isNotNil and: [ line isAllSeparators ].
	line := pendingLines ifEmpty: [ stream nextLine ] ifNotEmpty: [ pendingLines removeFirst ].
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
	"Pass the lines of other programs. A blank line before them still counts."

	| isAfterBlank |
	isAfterBlank := false.
	[
		self nextLine.
		isAfterBlank := isAfterBlank or: [ isAfterBlankLine ].
		line isNotNil and: [ line beginsWith: '%' ] ] whileTrue.
	isAfterBlankLine := isAfterBlank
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

{ #category : 'private' }
ChPgnScanner >> opensComment [
	"Answer whether the line has an opening brace before any closing one."

	^ (line detect: [ :character | '{}' includes: character ] ifNone: [ nil ]) = ${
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
ChPgnScanner >> peekAfterBlankLine [
	"Go to the next character that is not blank. Answer whether a blank line or the end of the file comes before it."

	| start |
	start := lineNumber.
	^ self peek isNil or: [ lineNumber > start and: [ isAfterBlankLine ] ]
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
	pendingLines := OrderedCollection new.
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
ChPgnScanner >> skipTagLines [
	"Pass the lines of tags, up to those that come after a blank line."

	[ line isNotNil and: [ (line trimLeft beginsWith: '[') and: [ (isAfterBlankLine and: [ self isAtTag ]) not ] ] ] whileTrue: [
		self nextTextLine ]
]

{ #category : 'scanning' }
ChPgnScanner >> skipUnclosedComment [
	"What follows is text without an end, so only the start of another game means something."

	[
		self nextTextLine.
		line isNil or: [ self isAtWholeTag or: [ self isAtFirstMove ] ] ] whileFalse
]

{ #category : 'private' }
ChPgnScanner >> textOfCommentPassing: passed ifUnclosed: aBlock [
	"Add to the collection each line that I go to."

	| contents end hasTag |
	contents := WriteStream on: String new.
	hasTag := false.
	[ (end := line indexOf: $} startingAt: index) = 0 ] whileTrue: [
			contents
				<< self restOfLine;
				lf.
			self nextLine.
			line ifNil: [ ^ aBlock value ].
			passed add: line.
			hasTag := hasTag or: [ self isAtWholeTag ].
			(hasTag and: [ self opensComment ]) ifTrue: [ ^ aBlock value ] ].
	contents << (line copyFrom: index to: end - 1).
	index := end + 1.
	^ contents contents
]
