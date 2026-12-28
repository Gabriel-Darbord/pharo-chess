"
I am a game that is played or looked at, without anything to see. `ChGameWindow` shows me, and tests can play with me alone:

	| session |
	session := ChGameSession new.
	session whenChanged: [ session status traceCr ].
	session
		start: ChPosition initial
		white: ChPerson new
		black: (ChOpponent level: ChLevel club).
	session play: (session position moveFromSan: 'e4').
	session close

I ask the computer for its moves, one at a time, and tell the block of `whenChanged:` after each change.

`node` is the place of the game that is shown. The person can go to any place with `show:`. A move from an earlier place starts a new main line, and the old moves stay in the game as a variation. `takeBack` removes the last moves, up to the last position where a person had to move.

My messages belong to one process, the one of the window. The moves of the computer come from other processes, so a window gives me with `whenDefer:` a block that brings an action to its own process.

`close` ends the thinking and the programs. Nothing of me runs after it.
"
Class {
	#name : 'ChGameSession',
	#superclass : 'Object',
	#instVars : [
		'game',
		'node',
		'white',
		'black',
		'search',
		'ending',
		'errorText',
		'changedBlock',
		'deferBlock',
		'isClosed'
	],
	#category : 'Chess-Window',
	#package : 'Chess-Window'
}

{ #category : 'accessing' }
ChGameSession >> black [

	^ black
]

{ #category : 'testing' }
ChGameSession >> canClaimDraw [

	^ self isOver not and: [ self nextPlayer isPerson and: [ self lastPosition canClaimDraw ] ]
]

{ #category : 'testing' }
ChGameSession >> canResign [

	^ self isOver not and: [ self personColors isNotEmpty ]
]

{ #category : 'testing' }
ChGameSession >> canTakeBack [

	^ self takeBackTarget isNotNil
]

{ #category : 'private' }
ChGameSession >> changePlayers: aPlayer and: anotherPlayer [

	self stopThinking.
	white quit.
	black quit.
	white := aPlayer.
	black := anotherPlayer.
	ending := nil.
	errorText := nil
]

{ #category : 'private' }
ChGameSession >> changed [

	changedBlock value
]

{ #category : 'playing' }
ChGameSession >> claimDraw [

	self endWith: self lastPosition outcomeIfClaimed
]

{ #category : 'starting' }
ChGameSession >> close [
	"Stop the thinking and the programs, and tell nobody. No computer thinks for me after this, whatever I am asked."

	isClosed := true.
	changedBlock := [ ].
	self stopThinking.
	white quit.
	black quit
]

{ #category : 'private' }
ChGameSession >> continue [

	self think.
	self changed
]

{ #category : 'private' }
ChGameSession >> endSearch: aSearch [
	"The search can be an old one, that was stopped."

	aSearch == search ifFalse: [ ^ self ].
	search := nil.
	[ self playForComputer: aSearch bestMove ]
		on: ChError
		do: [ :error |
				errorText := error messageText.
				self changed ]
]

{ #category : 'private' }
ChGameSession >> endWith: anOutcome [

	self stopThinking.
	errorText := nil.
	ending := anOutcome.
	self setResult.
	self changed
]

{ #category : 'accessing' }
ChGameSession >> game [

	^ game
]

{ #category : 'initialization' }
ChGameSession >> initialize [

	super initialize.
	isClosed := false.
	changedBlock := [ ].
	deferBlock := [ :action | action value ].
	white := ChPerson new.
	black := ChPerson new.
	game := ChGame new.
	node := game root
]

{ #category : 'testing' }
ChGameSession >> isClosed [

	^ isClosed
]

{ #category : 'testing' }
ChGameSession >> isOver [

	^ game result ~= '*' or: [ self outcome isOver ]
]

{ #category : 'testing' }
ChGameSession >> isThinking [

	^ search isNotNil
]

{ #category : 'accessing' }
ChGameSession >> lastPosition [

	^ game position
]

{ #category : 'accessing' }
ChGameSession >> movableColors [
	"Answer whose pieces the person can move in the shown position. At the end of a game that is over, nobody moves."

	^ (node next isNil and: [ self isOver ])
		  ifTrue: [ #(  ) ]
		  ifFalse: [ self personColors ]
]

{ #category : 'accessing' }
ChGameSession >> nameAt: aColor [
	"Answer the name that the game gives to a player, or nil when nobody knows it."

	| name |
	name := game tagAt: aColor capitalized.
	^ (#( '' '?' ) includes: name) ifFalse: [ name ]
]

{ #category : 'accessing' }
ChGameSession >> nextPlayer [
	"Answer who has to move at the end of the game."

	^ self playerAt: self lastPosition sideToMove
]

{ #category : 'accessing' }
ChGameSession >> node [
	"Answer the place of the game that is shown."

	^ node
]

{ #category : 'private' }
ChGameSession >> noteNewLine [
	"The game has another end than before."

	ending := nil.
	errorText := nil.
	self setResult.
	self continue
]

{ #category : 'starting' }
ChGameSession >> openGame: aGame [
	"Show a game from its start. Two persons can go on with it."

	self changePlayers: ChPerson new and: ChPerson new.
	game := aGame.
	self show: game root
]

{ #category : 'accessing' }
ChGameSession >> outcome [
	"Answer how the game ended. A game from a file can have a result that its moves do not explain, see `result`."

	^ ending ifNil: [ self lastPosition outcome ]
]

{ #category : 'accessing' }
ChGameSession >> personColors [
	"Answer the colors that persons play."

	^ #( #white #black ) select: [ :color | (self playerAt: color) isPerson ]
]

{ #category : 'playing' }
ChGameSession >> play: aMove [
	"Play the move of a person in the shown position. A move that the game has there already only shows the next position."

	(node next isNotNil and: [ node next move = aMove ]) ifTrue: [ ^ self show: node next ].
	self stopThinking.
	node promote: (node play: aMove).
	node := node next.
	self noteNewLine
]

{ #category : 'private' }
ChGameSession >> playForComputer: aMove [
	"Show the move, unless the person looks at another place of the game."

	| last next |
	aMove ifNil: [ ChError signal: 'it answered no move' ].
	last := game last.
	next := last play: aMove.
	node == last ifTrue: [ node := next ].
	(self personColors isEmpty and: [ next position canClaimDraw ]) ifTrue: [ ending := next position outcomeIfClaimed ].
	self setResult.
	self continue
]

{ #category : 'accessing' }
ChGameSession >> playerAt: aColor [

	^ aColor = #white
		  ifTrue: [ white ]
		  ifFalse: [ black ]
]

{ #category : 'accessing' }
ChGameSession >> position [

	^ node position
]

{ #category : 'playing' }
ChGameSession >> resign [
	"The person gives up. When both players are persons, it is the one who has to move."

	self endWith: (ChOutcome resignationOf: self resigningColor)
]

{ #category : 'private' }
ChGameSession >> resigningColor [

	^ self personColors size = 1
		  ifTrue: [ self personColors first ]
		  ifFalse: [ self lastPosition sideToMove ]
]

{ #category : 'accessing' }
ChGameSession >> result [
	"Answer the result as a text for people, with its reason when it is known."

	| words |
	self outcome isOver ifTrue: [
			^ '{1} ({2})' format: {
					  self outcome description.
					  self outcome result } ].
	words := {
		         ('1-0' -> 'White wins').
		         ('0-1' -> 'Black wins').
		         ('1/2-1/2' -> 'Draw') } asDictionary at: game result ifAbsent: [ ^ self outcome description ].
	^ '{1} ({2})' format: {
			  words.
			  game result }
]

{ #category : 'private' }
ChGameSession >> setResult [

	game result: self outcome result
]

{ #category : 'showing' }
ChGameSession >> show: aNode [
	"Show a place of the game. The computer goes on thinking."

	node := aNode.
	self changed
]

{ #category : 'showing' }
ChGameSession >> showFirst [

	self show: game root
]

{ #category : 'showing' }
ChGameSession >> showLast [

	self show: game last
]

{ #category : 'showing' }
ChGameSession >> showNext [

	node next ifNotNil: [ :next | self show: next ]
]

{ #category : 'showing' }
ChGameSession >> showPrevious [

	node parent ifNotNil: [ :previous | self show: previous ]
]

{ #category : 'starting' }
ChGameSession >> start: aPosition white: aPlayer black: anotherPlayer [
	"Start a new game, and let the computer think when it has the first move."

	self changePlayers: aPlayer and: anotherPlayer.
	game := ChGame from: aPosition.
	game
		tagAt: 'White' put: white name;
		tagAt: 'Black' put: black name;
		tagAt: 'Date' put: self today.
	node := game root.
	self setResult.
	self continue
]

{ #category : 'accessing' }
ChGameSession >> status [
	"Answer in one line what happens in the game."

	errorText ifNotNil: [
			^ '{1} cannot play: {2}' format: {
					  self nextPlayer name.
					  errorText } ].
	self isOver ifTrue: [ ^ self result ].
	self isThinking ifTrue: [ ^ self nextPlayer name , ' is thinking' ].
	^ self lastPosition sideToMove capitalized , (self lastPosition isCheck
		   ifTrue: [ ' to move, in check' ]
		   ifFalse: [ ' to move' ])
]

{ #category : 'private' }
ChGameSession >> stopThinking [
	"Forget the search first, so that its move comes too late."

	| old |
	old := search.
	search := nil.
	old ifNotNil: [ old stop ]
]

{ #category : 'playing' }
ChGameSession >> takeBack [
	"Remove the last moves of the game, and show the position where a person can move again. When the game had another line there, this line is back."

	node := self takeBackTarget.
	self stopThinking.
	node remove: node next.
	self noteNewLine
]

{ #category : 'private' }
ChGameSession >> takeBackTarget [
	"Answer the last place of the game, before its end, where a person has to move, or nil."

	| target |
	target := game last parent.
	[ target isNil or: [ (self playerAt: target position sideToMove) isPerson ] ] whileFalse: [ target := target parent ].
	^ target
]

{ #category : 'private' }
ChGameSession >> think [
	"Ask the computer for a move when it has to play at the end of the game."

	(isClosed or: [ search isNotNil or: [ self isOver or: [ self nextPlayer isPerson ] ] ]) ifTrue: [ ^ self ].
	search := self nextPlayer search: self lastPosition.
	search whenOver: [ :each | deferBlock value: [ self endSearch: each ] ]
]

{ #category : 'private' }
ChGameSession >> today [

	^ String streamContents: [ :stream | Date today printOn: stream format: #( 3 2 1 $. 1 1 2 ) ]
]

{ #category : 'initialization' }
ChGameSession >> whenChanged: aBlock [
	"Evaluate the block after each change of the game or of what is shown."

	changedBlock := aBlock
]

{ #category : 'initialization' }
ChGameSession >> whenDefer: aBlock [
	"Give each action that comes from another process to this block."

	deferBlock := aBlock
]

{ #category : 'accessing' }
ChGameSession >> white [

	^ white
]
