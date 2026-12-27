"
I compare the counts of legal moves with those of a file, and keep the differences.

	(ChPerftSuite new
		maximum: 1000000;
		run: 'chess960.perft' asFileReference) report

The file has the format of the perft suites of python-chess: a line `epd`, with a position, then lines such as `perft 3 8902`, with a depth and the published count. I skip the counts above `maximum`, which take long.
"
Class {
	#name : 'ChPerftSuite',
	#superclass : 'Object',
	#instVars : [
		'maximum',
		'counts',
		'nodes',
		'failures',
		'position',
		'fen'
	],
	#category : 'Chess-Conformance',
	#package : 'Chess-Conformance'
}

{ #category : 'private' }
ChPerftSuite >> compareDepth: depth with: published [

	| counted |
	published > maximum ifTrue: [ ^ self ].
	counted := position perft: depth.
	counts := counts + 1.
	nodes := nodes + counted.
	counted = published ifFalse: [
			failures add: ('{1}: depth {2} gives {3}, not {4}' format: {
						 fen.
						 depth.
						 counted.
						 published }) ]
]

{ #category : 'accessing' }
ChPerftSuite >> failures [
	"Answer one line of text for each count that differs."

	^ failures
]

{ #category : 'initialization' }
ChPerftSuite >> initialize [

	super initialize.
	maximum := 1000000.
	counts := 0.
	nodes := 0.
	failures := OrderedCollection new
]

{ #category : 'accessing' }
ChPerftSuite >> maximum: anInteger [

	maximum := anInteger
]

{ #category : 'accessing' }
ChPerftSuite >> report [

	^ String streamContents: [ :stream |
			  stream
				  << counts asString;
				  << ' counts compared, ';
				  << nodes asString;
				  << ' positions counted, ';
				  << failures size asString;
				  << ' differences'.
			  failures do: [ :failure |
					  stream
						  lf;
						  << failure ] ]
]

{ #category : 'running' }
ChPerftSuite >> run: aFileReference [

	aFileReference contents linesDo: [ :line | self runLine: line substrings ]
]

{ #category : 'private' }
ChPerftSuite >> runLine: words [

	words ifEmpty: [ ^ self ].
	words first = 'epd' ifTrue: [
			fen := ' ' join: words allButFirst.
			^ position := ChPosition fromFen: fen ].
	words first = 'perft' ifTrue: [ self compareDepth: words second asInteger with: words third asInteger ]
]
