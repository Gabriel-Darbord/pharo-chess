"
I test that PGN is read, written, and read back the same. For example, I check that a wrong move in a variation is reported with its line and its column.
"
Class {
	#name : 'ChPgnTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'asserting' }
ChPgnTest >> assert: aPgn fails: aProblem line: aLine column: aColumn [

	self
		should: [ ChGame fromPgn: aPgn ]
		raise: ChNotationError
		withExceptionDo: [ :error |
			self assert: error problem equals: aProblem.
			self assert: error line equals: aLine.
			self assert: error column equals: aColumn ]
]

{ #category : 'asserting' }
ChPgnTest >> assertReadBack: aGame [

	| copy |
	copy := ChGame fromPgn: aGame pgn.
	self assert: copy pgn equals: aGame pgn.
	self assert: (copy hasSameContentAs: aGame)
]

{ #category : 'asserting' }
ChPgnTest >> assertReading: aCollection findsGamesOf: names errorsOnLines: numbers [
	"The collection holds the lines of a file. A game without tags has an empty name."

	| games errors |
	games := OrderedCollection new.
	errors := OrderedCollection new.
	(ChPgnReader on: (self lines: aCollection) readStream)
		do: [ :game | games add: (game tagAt: 'White') ]
		onError: [ :error | errors add: error line ].
	self assert: games asArray equals: names.
	self assert: errors asArray equals: numbers
]

{ #category : 'tests - writing' }
ChPgnTest >> testCommentThatLooksLikeAnotherGame [

	| game |
	game := ChGame new.
	(game playSan: 'e4') comment: (self lines: #( 'see' '' '[White "Anna"]' '' '1. e4 { good' )).
	self assertReadBack: game.
	game := ChGame new.
	(game playSan: 'e4') comment: (self lines: #( 'see' '' '[White "Anna"]' '' '1. e4 *' )).
	self assertReadBack: game
]

{ #category : 'tests - writing' }
ChPgnTest >> testCommentWithABrace [
	"Such a comment cannot stand between braces."

	| game |
	game := ChGame new.
	(game playSan: 'e4') comment: (self lines: #( 'a } b' '' '  indented' )).
	game playSan: 'e5'.
	self assert: (game pgn includesSubstring: (self lines: #( '1. e4 ; a } b' '; ' ';   indented' '1... e5 *' ))).
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testCommentWithBracketsAndABrace [
	"Only a name and a quoted value make a tag."

	#( '[see the diagram]' '[#]' '[%cal Ga1a8]' '[Smith]' '[Smith, "Chess"]' '[' ) do: [ :text |
			| game |
			game := ChGame fromPgn: (self lines: {
						         '1. e4 { The plan:'.
						         text.
						         'with the set {a4, b5 is good } e5 2. Nf3 *' }).
			self assert: game root children first comment equals: (self lines: {
						 'The plan:'.
						 text.
						 'with the set {a4, b5 is good' }) ]
]

{ #category : 'tests - reading' }
ChPgnTest >> testCommentsAndMarks [

	| game move |
	game := ChGame fromPgn: '{Start} 1. e4! $14 {Best by test} {and more} e5 ; to the end of the line
2. Nf3 *'.
	self assert: game root comment equals: 'Start'.
	move := game root next.
	self assert: move marks equals: #( 1 14 ).
	self assert: move comment equals: (self lines: #( 'Best by test' 'and more' )).
	self assert: move next comment equals: 'to the end of the line'.
	self assertReadBack: game
]

{ #category : 'tests - errors' }
ChPgnTest >> testErrorInAVariation [

	self
		assert: '[White "Anna"]

1. e4 e5
(1... c5 2. Nf6) *'
		fails: '''Nf6'' is not a legal move here'
		line: 4
		column: 13
]

{ #category : 'tests - errors' }
ChPgnTest >> testErrorsInMoves [

	self assert: '1. e4 (' fails: 'the variation has no closing parenthesis' line: 1 column: 7.
	self assert: '(1. e4) *' fails: 'a variation needs a move before it' line: 1 column: 1.
	self assert: '1. e4 () *' fails: 'the variation has no move' line: 1 column: 8.
	self assert: '1. e4 ) *' fails: 'this parenthesis closes no variation' line: 1 column: 7.
	self assert: '1. e4 {to *

' fails: 'the comment has no closing brace' line: 1 column: 7.
	self assert: '1. e4 $ *' fails: 'a mark needs a number after $' line: 1 column: 7.
	self assert: '1. e4 !!! *' fails: 'this mark is not known' line: 1 column: 7.
	self assert: '$1 1. e4 *' fails: 'a mark needs a move before it' line: 1 column: 1.
	self assert: '1. e4 <x> *' fails: 'this character has no meaning here' line: 1 column: 7
]

{ #category : 'tests - errors' }
ChPgnTest >> testErrorsInTags [

	self assert: '[Event "x]' fails: 'the value of the tag has no closing double quote' line: 1 column: 9.
	self assert: '[Event x]' fails: 'the value of the tag must start with a double quote' line: 1 column: 8.
	self assert: '[ "x"]' fails: 'the name of the tag is missing' line: 1 column: 3.
	self assert: '[Event "x"
1. e4' fails: 'the tag must end with ]' line: 2 column: 1.
	self assert: '[Event "x"]
[FEN "8/8/8/8/8/8/8/9 w - - 0 1"]' fails: '''9'' is not a piece' line: 2 column: 21.
	self assert: '[Variant "Atomic"]' fails: 'the rules of this variant are not known' line: 1 column: 11.
	self assert: '' fails: 'there is no game in the text' line: 1 column: 1
]

{ #category : 'tests - reading' }
ChPgnTest >> testGameStartsFromItsPosition [

	| game |
	game := ChGame fromPgn: '[SetUp "1"]
[FEN "4k3/8/8/8/8/8/4P3/4K3 b - - 0 40"]

40... Kd7 41. e4 *'.
	self assert: game position fen equals: '8/3k4/8/8/4P3/8/8/4K3 b - - 0 41'.
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testLinesThatStartWithPercentAreSkipped [

	self assert: (ChGame fromPgn: '% made by hand
1. e4
%1... d5
e5 *') position fen equals: 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2'
]

{ #category : 'tests - writing' }
ChPgnTest >> testLongLinesAreCut [

	| game knights |
	game := ChGame new.
	knights := #( 'Nf3' 'Nf6' 'Ng1' 'Ng8' ).
	1 to: 200 do: [ :index | game playSan: (knights atWrap: index) ].
	game pgn linesDo: [ :line | self assert: line size <= 79 ].
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testMissingResultComesFromTheTag [

	self assert: (ChGame fromPgn: '[Result "1-0"]

1. e4') result equals: '1-0'.
	self assert: (ChGame fromPgn: '1. e4') result equals: '*'
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterALineOfAnotherProgram [

	self
		assertReading: #( '[White "Anna"]' '' '1. e5 *' '' '% note' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 3 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnError [

	self
		assertReading: #( '[White "Anna"]' '' '1. e5 *' '' '[White "Boris"]' '' '1. e4 (1. d4' '' '[White "Clara"]' '' '1. d4 *' )
		findsGamesOf: #( 'Clara' )
		errorsOnLines: #( 3 7 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnErrorBeforeAComment [
	"What is left of the wrong game can have results, tags and parentheses that do not count."

	self
		assertReading: #( '[White "Anna"]' '' '1. e5 { 1-0' '[White "Nobody"]' '} (1. d4 1-0) ; 0-1' 'e5 [%x] $1 *' '1. e4 *' )
		findsGamesOf: #( '' )
		errorsOnLines: #( 3 ).
	self
		assertReading: #( '[White "Anna"]' '' '1. e5 { oops *' '' '[White "Boris"]' '' '1. e4 { good } *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 3 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnErrorBeforeTheMoves [
	"The moves after the text belong to the wrong game, even after a blank line."

	#( '{ intro }' '{ one } { two }' '; intro' '{ intro' 'Some words of 2012.' '$1' ) do: [ :text |
			self
				assertReading: {
						'[White "Anna"]'.
						'[FEN "?"]'.
						''.
						text.
						''.
						'1. e4 *'.
						''.
						'[White "Boris"]'.
						''.
						'1. d4 *' }
				findsGamesOf: #( 'Boris' )
				errorsOnLines: #( 2 ) ].
	#( '{ intro' 'Some words of 2012.' '$1' ) do: [ :text |
			self
				assertReading: {
						'[White "Anna"]'.
						''.
						text.
						''.
						'1. e4 *'.
						''.
						'1. d4 *' }
				findsGamesOf: #( '' )
				errorsOnLines: #( 3 ) ].
	self assertReading: #( '{ intro' '' '1. e4 *' ) findsGamesOf: #( '' ) errorsOnLines: #( 1 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnErrorBetweenTags [

	self
		assertReading: #( '[White "Anna"]]' '[Black "Zoe"]' '' '1. e4 *' '' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 1 ).
	self assertReading: #( '[White "Anna"] 1. e5 *' '[White "Boris"]' '' '1. e4 *' ) findsGamesOf: #( 'Boris' ) errorsOnLines: #( 1 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnErrorInATag [
	"The other tags and the moves of the wrong game are no game."

	self
		assertReading: #( '[White Anna]' '[Black "Zoe"]' '' '1. e4 *' '' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 1 ).
	self
		assertReading: #( '[White "Anna"]' '[FEN "?"]' '' '1. e4 *' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 2 ).
	self
		assertReading: #( '[FEN "?"]' '' '[FEN "?"]' '' '*' '' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 1 3 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnAfterAnUnclosedComment [

	self
		assertReading: #( '[White "Anna"]' '' '1. e4 { oops *' '' '[White "Boris"]' '' '1. e4 *' '' '[White "Clara"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' 'Clara' )
		errorsOnLines: #( 3 ).
	self
		assertReading:
		#( '[White "Anna"]' '' '1. e4 { oops *' '[White "Boris"]' '' '1. e4 { good } *' '' '[White "Clara"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' 'Clara' )
		errorsOnLines: #( 3 ).
	self assertReading: #( '1. e4 { oops *' '' '1. e4 *' ) findsGamesOf: #( '' ) errorsOnLines: #( 1 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnWithoutABlankLine [

	self
		assertReading: #( '[White "Anna"]' '' '1. e5 *' '[White "Boris"]' '' '1. e4 *' '' '[White "Clara"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' 'Clara' )
		errorsOnLines: #( 3 ).
	self
		assertReading: #( '[White "Anna"]' '' '1. e5' '[White "Boris"]' '' '1. e4 *' )
		findsGamesOf: #( 'Boris' )
		errorsOnLines: #( 3 )
]

{ #category : 'tests - errors' }
ChPgnTest >> testReadingGoesOnWithoutTags [

	self assertReading: #( '1. e5 *' '' '1. e4 *' '' '1. d4 *' ) findsGamesOf: #( '' '' ) errorsOnLines: #( 1 ).
	self assertReading: #( '1. e5 * 1. e4 *' ) findsGamesOf: #( '' ) errorsOnLines: #( 1 ).
	self assertReading: #( '1. e5' '' '1. e4 *' ) findsGamesOf: #( '' ) errorsOnLines: #( 1 ).
	self assertReading: #( '1. e4 (1. d4 *' '' '1. d4 *' ) findsGamesOf: #( '' ) errorsOnLines: #( 1 )
]

{ #category : 'tests - reading' }
ChPgnTest >> testResultAfterTheMovesIsKept [
	"The tag and the end of the moves can differ in a file. Both are kept as they are."

	| game |
	game := ChGame fromPgn: '[Result "1-0"]

1. e4 1/2-1/2'.
	self assert: game result equals: '1/2-1/2'.
	self assert: (game tagAt: 'Result') equals: '1-0'.
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testSeveralGames [

	| games |
	games := (ChPgnReader on: '[White "Anna"]

1. e4 1-0

[White "Boris"]

[White "Clara"]

1. d4 d5

[White "Dora"]

0-1' readStream) upToEnd.
	self assertCollection: (games collect: [ :game | game tagAt: 'White' ] as: Array) equals: #( 'Anna' 'Boris' 'Clara' 'Dora' ).
	self assertCollection: (games collect: [ :game | game result ] as: Array) equals: #( '1-0' '*' '*' '0-1' )
]

{ #category : 'tests - reading' }
ChPgnTest >> testTagWithQuotes [

	| game |
	game := ChGame fromPgn: '[Event "The \"open\" of A\\B"]
*'.
	self assert: (game tagAt: 'Event') equals: 'The "open" of A\B'.
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testTextWithMarkOfUtf8 [

	self assert: (ChGame fromPgn: (String with: (Character value: 16rFEFF)) , '[White "Anna"]

*') tags keys asArray equals: #( 'White' )
]

{ #category : 'tests - reading' }
ChPgnTest >> testVariantChess960 [

	| game |
	game := ChGame fromPgn: '[Variant "Chess 960"]
[SetUp "1"]
[FEN "4k3/8/8/8/8/8/8/1K5R w H - 0 1"]

1. O-O *'.
	self assert: game position fen equals: '4k3/8/8/8/8/8/8/5RK1 b - - 1 1'.
	self assert: game root position isChess960.
	self assertReadBack: game
]

{ #category : 'tests - reading' }
ChPgnTest >> testVariations [

	| game second |
	game := ChGame fromPgn: '1. e4 e5 (1... c5 2. Nf3 (2. c3 d5) d6) ({Or} 1... e6) 2. Nf3 *'.
	self assertCollection: (game root mainLine collect: [ :node | node san ] as: Array) equals: #( 'e4' 'e5' 'Nf3' ).
	second := game root next children.
	self assertCollection: (second collect: [ :node | node san ] as: Array) equals: #( 'e5' 'c5' 'e6' ).
	self assertCollection: (second second children collect: [ :node | node san ] as: Array) equals: #( 'Nf3' 'c3' ).
	self assert: second third commentBefore equals: 'Or'.
	self assertReadBack: game
]

{ #category : 'tests - writing' }
ChPgnTest >> testWrittenText [

	| game |
	game := ChGame new.
	game tagAt: 'White' put: 'Anna'.
	(game playSan: 'e4')
		addMark: 1;
		comment: 'Good'.
	game playSan: 'e5'.
	(game root next playSan: 'c5') playSan: 'Nf3'.
	game playSan: 'Nf3'.
	game result: '1-0'.
	self assert: game pgn equals: '[Event "?"]
[Site "?"]
[Date "????.??.??"]
[Round "?"]
[White "Anna"]
[Black "?"]
[Result "1-0"]

1. e4 $1 { Good } 1... e5 ( 1... c5 2. Nf3 ) 2. Nf3 1-0

' withUnixLineEndings
]
