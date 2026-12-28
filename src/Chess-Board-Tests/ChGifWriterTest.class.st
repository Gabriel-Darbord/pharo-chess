"
I test the animated pictures of a game. I read each GIF again with the reader of Pharo, and compare its pictures with those that a `ChBoardDrawing` makes.
"
Class {
	#name : 'ChGifWriterTest',
	#superclass : 'TestCase',
	#category : 'Chess-Board-Tests',
	#package : 'Chess-Board-Tests'
}

{ #category : 'helpers' }
ChGifWriterTest >> assertPicture: aForm looksLike: anotherForm [
	"Compare one pixel of 49. Those on the smooth edges may be rounded."

	self assert: aForm extent equals: anotherForm extent.
	0 to: aForm width - 1 by: 7 do: [ :x |
	0 to: aForm height - 1 by: 7 do: [ :y | self assert: ((aForm colorAt: x @ y) diff: (anotherForm colorAt: x @ y)) < 0.05 ] ]
]

{ #category : 'helpers' }
ChGifWriterTest >> assertPicture: aForm shows: aPosition [

	self assertPicture: aForm looksLike: (ChBoardDrawing on: aPosition) asForm
]

{ #category : 'helpers' }
ChGifWriterTest >> framesOf: aWriter [

	| reader |
	reader := GIFReadWriter on: aWriter gif readStream.
	reader nextImage.
	^ reader frames
]

{ #category : 'tests' }
ChGifWriterTest >> testDelays [

	| writer |
	writer := ChGifWriter on: (ChGame fromPgn: '1. e4 e5 *').
	writer
		size: 80;
		delay: 200 milliSeconds.
	self assert: ((self framesOf: writer) collect: [ :frame | frame delay ]) asArray equals: #( 200 200 600 )
]

{ #category : 'tests' }
ChGifWriterTest >> testGameFromAPositionInFen [

	| fen frames |
	fen := '4k3/P7/8/8/8/8/8/4K3 w - - 0 1'.
	frames := self framesOf: (ChGifWriter on: (ChGame fromPgn: ('[SetUp "1"] [FEN "{1}"] 1. a8=Q+ Ke7 *' format: { fen }))).
	self assert: frames size equals: 3.
	self assertPicture: frames first form shows: (ChPosition fromFen: fen)
]

{ #category : 'tests' }
ChGifWriterTest >> testLaterPicturesHoldOnlyTheChange [
	"The coordinates are not drawn again, so the area is the two squares, from e4 down to e2."

	| writer frame |
	writer := ChGifWriter on: (ChGame fromPgn: '1. e4 *').
	writer size: 160.
	frame := (self framesOf: writer) last.
	self assert: (80 @ 80 corner: 100 @ 140) equals: (frame offset extent: frame form extent)
]

{ #category : 'tests' }
ChGifWriterTest >> testPictureOfOnePosition [

	| position frames |
	position := ChPosition fromFen: '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'.
	frames := self framesOf: (ChGifWriter on: (ChGame from: position)).
	self assert: frames size equals: 1.
	self assertPicture: frames first form shows: position
]

{ #category : 'tests' }
ChGifWriterTest >> testPicturesTogetherShowTheLastPosition [

	| game picture |
	game := ChGame fromPgn: '1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0'.
	picture := Form extent: 480 @ 480 depth: 32.
	(self framesOf: (ChGifWriter on: game)) do: [ :frame | frame form displayOn: picture at: frame offset ].
	self assertPicture: picture shows: game last position
]

{ #category : 'tests' }
ChGifWriterTest >> testSaveAs [

	| file writer |
	file := FileSystem memory workingDirectory / 'game.gif'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: (ByteArray new: 100000) ].
	writer := ChGifWriter on: (ChGame fromPgn: '1. e4 *').
	writer size: 80.
	writer saveAs: file.
	self assert: (file binaryReadStreamDo: [ :stream | stream upToEnd ]) equals: writer gif
]

{ #category : 'tests' }
ChGifWriterTest >> testSeenFromBlack [

	| writer drawing |
	writer := ChGifWriter on: (ChGame fromPgn: '1. e4 *').
	writer
		isWhiteBelow: false;
		showsCoordinates: false.
	drawing := ChBoardDrawing on: ChPosition initial.
	drawing
		isWhiteBelow: false;
		showsCoordinates: false.
	self assertPicture: (self framesOf: writer) first form looksLike: drawing asForm
]
