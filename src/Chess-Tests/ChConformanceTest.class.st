"
I test the reports that compare this library with others, on small files in memory. For example, I check that a wrong count of moves is reported as a difference.
"
Class {
	#name : 'ChConformanceTest',
	#superclass : 'ChTestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'tests' }
ChConformanceTest >> testGameReport [

	| folder report |
	folder := FileSystem memory workingDirectory.
	folder / 'games.pgn' writeStreamDo: [ :stream | stream << '1. e4 {a b} (1. d4 $5) *' ].
	report := ChGameReport new.
	report read: folder / 'games.pgn' report: folder / 'report.txt' written: folder / 'written.pgn'.
	self assert: report summary equals: '1 games, 3 positions, 0 games not read back the same, 0 unreadable games'.
	self
		assert: (folder / 'report.txt') contents lines
		equals: #( 'game 1 *' '0||||rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1|20|ongoing|ongoing||'
			   '1|e2e4|e4||rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1|20|ongoing|ongoing||a b'
			   '1|d2d4|d4|5|rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1|20|ongoing|ongoing||' ).
	self assert: (folder / 'written.pgn') contents equals: (self lines: #( '1. e4 { a b } ( 1. d4 $5 ) *'
	    '' '' ))
]

{ #category : 'tests' }
ChConformanceTest >> testGameReportOfUnreadableGame [

	| folder report |
	folder := FileSystem memory workingDirectory.
	folder / 'games.pgn' writeStreamDo: [ :stream |
		stream << (self lines: #( '[FEN "?"]' '' '1. e4 1-0' '' '[White "Anna"]' '' '*' )) ].
	report := ChGameReport new.
	report read: folder / 'games.pgn' report: folder / 'report.txt' written: folder / 'written.pgn'.
	self assertCollection: report errors equals: #( 'line 1, column 8: a FEN has at least 4 fields' ) asOrderedCollection.
	self
		assert: (folder / 'report.txt') contents lines
		equals: #( 'unreadable game' 'game 1 *' '0||||rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1|20|ongoing|ongoing||' )
]

{ #category : 'tests' }
ChConformanceTest >> testPerftSuite [

	| file suite |
	file := FileSystem memory workingDirectory / 'some.perft'.
	file writeStreamDo: [ :stream |
		stream << 'id 0
epd rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -
perft 1 20
perft 2 401
perft 3 8902' ].
	suite := ChPerftSuite new.
	suite
		maximum: 1000;
		run: file.
	self assertCollection: suite failures equals: { 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -: depth 2 gives 400, not 401' } asOrderedCollection.
	self assert: (suite report beginsWith: '2 counts compared, 420 positions counted, 1 differences')
]
