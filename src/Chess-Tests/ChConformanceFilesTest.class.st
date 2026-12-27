"
I compare the library with files that are too large for the repository. The environment variable `CHESS_CONFORMANCE` names their folder, and I am skipped when it is not set. For example, I check every count of the `*.perft` files of the folder.

For each `*.pgn` file of the folder, I write two files in its subfolder `pharo`: a report of all positions, and the same games written again. The script `conformance/compare.sh` compares them with what python-chess says. The page `docs/conformance.md` tells how to run all of this.
"
Class {
	#name : 'ChConformanceFilesTest',
	#superclass : 'TestCase',
	#category : 'Chess-Tests',
	#package : 'Chess-Tests'
}

{ #category : 'accessing' }
ChConformanceFilesTest >> defaultTimeLimit [

	^ 20 minutes
]

{ #category : 'helpers' }
ChConformanceFilesTest >> filesWithExtension: aString [

	| folder files |
	folder := OSEnvironment current at: 'CHESS_CONFORMANCE' ifAbsent: [ self skip: 'CHESS_CONFORMANCE does not name a folder' ].
	files := folder asFileReference children select: [ :file | file extension = aString ].
	self assert: files isNotEmpty description: 'there is no file to compare with'.
	^ files
]

{ #category : 'tests' }
ChConformanceFilesTest >> testGames [

	(self filesWithExtension: 'pgn') do: [ :file |
			| written report |
			written := (file parent / 'pharo') ensureCreateDirectory / file basename.
			report := ChGameReport new.
			report read: file report: (written withExtension: 'txt') written: written.
			self traceCr: ('{1}: {2}' format: {
						 file basename.
						 report summary }).
			report errors do: [ :error | self traceCr: error ].
			self assert: report differences equals: 0 ]
]

{ #category : 'tests' }
ChConformanceFilesTest >> testPerft [

	(self filesWithExtension: 'perft') do: [ :file |
			| suite |
			suite := ChPerftSuite new.
			suite
				maximum: 200000;
				run: file.
			self traceCr: ('{1}: {2}' format: {
						 file basename.
						 suite report }).
			self assertEmpty: suite failures ]
]
