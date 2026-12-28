"
I make an animated GIF of the main line of a game. I need no window:

	(ChGifWriter on: (ChGame fromPgn: '1. e4 e5 2. Nf3 Nc6 *'))
		size: 320;
		delay: 800 milliSeconds;
		saveAs: 'game.gif' asFileReference

A PGN text that has a tag `FEN` starts from that position. A single position is a game without moves:

	(ChGifWriter on: (ChGame from: (ChPosition fromFen: '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'))) gif

- `size` is the length of a side in pixels, as for a `ChBoardDrawing`.
- `delay` is how long each position stays. The last one stays three times as long, and then the game starts again.

The first picture shows the whole board. Each picture after it holds only the area that changed, which keeps the file small.

A picture in a GIF has at most 256 colours. When the board has more, because of the smooth edges of the pieces, I keep those that cover the most pixels, and give every other pixel the nearest of them.
"
Class {
	#name : 'ChGifWriter',
	#superclass : 'Object',
	#instVars : [
		'game',
		'drawing',
		'delay'
	],
	#category : 'Chess-Board',
	#package : 'Chess-Board'
}

{ #category : 'instance creation' }
ChGifWriter class >> on: aGame [

	^ self new
		  game: aGame;
		  yourself
]

{ #category : 'private' }
ChGifWriter >> areaThatChangesFrom: aForm to: anotherForm [
	"Answer the smallest rectangle outside which both forms are the same."

	| width old new left top right bottom |
	width := aForm width.
	old := aForm bits.
	new := anotherForm bits.
	left := width.
	top := aForm height.
	right := bottom := 0.
	1 to: new size do: [ :index |
			(old at: index) = (new at: index) ifFalse: [
					| x y |
					x := index - 1 \\ width.
					y := index - 1 // width.
					left := left min: x.
					right := right max: x + 1.
					top := top min: y.
					bottom := bottom max: y + 1 ] ].
	^ left @ top corner: right @ bottom
]

{ #category : 'private' }
ChGifWriter >> copy: aRectangle of: aForm [
	"Answer this part of a form of 32 bits, with a table of at most 256 colours."

	| pixels colors indexes copy |
	pixels := self pixelsOf: aForm in: aRectangle.
	colors := self mainColorsOf: pixels.
	indexes := self indexesOf: pixels asSet in: colors.
	copy := ColorForm extent: aRectangle extent depth: 8.
	copy colors: (colors collect: [ :pixel | Color colorFromPixelValue: pixel depth: 32 ]).
	self put: (pixels collect: [ :pixel | indexes at: pixel ]) in: copy.
	^ copy
]

{ #category : 'accessing' }
ChGifWriter >> delay: aDuration [

	delay := aDuration
]

{ #category : 'private' }
ChGifWriter >> delayOf: aNode [

	^ aNode next ifNil: [ delay * 3 ] ifNotNil: [ delay ]
]

{ #category : 'private' }
ChGifWriter >> distanceFrom: aPixel to: anotherPixel [

	^ (1 to: 3) sumNumbers: [ :byte | ((aPixel byteAt: byte) - (anotherPixel byteAt: byte)) squared ]
]

{ #category : 'private' }
ChGifWriter >> framesDo: aBlock [

	| shown |
	{ game root } , game root mainLine do: [ :node |
			| form area |
			form := drawing
				        position: node position;
				        asForm.
			area := shown ifNil: [ form boundingBox ] ifNotNil: [ self areaThatChangesFrom: shown to: form ].
			shown := form.
			aBlock value: (AnimatedImageFrame new
					 form: (self copy: area of: form);
					 offset: area origin;
					 delay: (self delayOf: node) asMilliSeconds;
					 disposal: #leaveCurrent;
					 yourself) ]
]

{ #category : 'accessing' }
ChGifWriter >> game: aGame [

	game := aGame
]

{ #category : 'writing' }
ChGifWriter >> gif [
	"Answer the bytes of the GIF."

	^ ByteArray streamContents: [ :stream |
			  | writer |
			  writer := GIFReadWriter on: stream.
			  writer loopCount: 0.
			  self framesDo: [ :frame | writer nextPutFrame: frame ].
			  writer close ]
]

{ #category : 'private' }
ChGifWriter >> indexesOf: pixels in: colors [
	"Answer for each pixel where its colour, or the nearest one, is in the table. The table of a form starts at 0."

	| indexes |
	indexes := Dictionary new: pixels size.
	colors withIndexDo: [ :color :index | indexes at: color put: index - 1 ].
	pixels do: [ :pixel |
		indexes at: pixel ifAbsentPut: [ indexes at: (colors detectMin: [ :color | self distanceFrom: pixel to: color ]) ] ].
	^ indexes
]

{ #category : 'initialization' }
ChGifWriter >> initialize [

	super initialize.
	drawing := ChBoardDrawing new.
	delay := 1 second
]

{ #category : 'accessing' }
ChGifWriter >> isWhiteBelow: aBoolean [

	drawing isWhiteBelow: aBoolean
]

{ #category : 'private' }
ChGifWriter >> mainColorsOf: pixels [
	"Answer the colours that cover the most pixels, as many as a GIF can hold."

	| counts colors |
	counts := pixels asBag.
	colors := counts asSet asArray sorted: [ :pixel | counts occurrencesOf: pixel ] descending.
	^ colors first: (colors size min: 256)
]

{ #category : 'private' }
ChGifWriter >> pixelsOf: aForm in: aRectangle [
	"Answer the pixels row by row, each without its transparency."

	| pixels |
	pixels := OrderedCollection new: aRectangle area.
	aRectangle top to: aRectangle bottom - 1 do: [ :y |
		aRectangle left + 1 to: aRectangle right do: [ :x | pixels add: ((aForm bits at: y * aForm width + x) bitOr: 16rFF000000) ] ].
	^ pixels
]

{ #category : 'private' }
ChGifWriter >> put: indexes in: aForm [
	"A word of the form holds four pixels, the first one in its highest byte. A row starts with a new word."

	| bits wordsInRow |
	bits := aForm bits.
	wordsInRow := aForm width + 3 // 4.
	indexes withIndexDo: [ :colorIndex :index |
			| x word |
			x := index - 1 \\ aForm width.
			word := index - 1 // aForm width * wordsInRow + (x // 4) + 1.
			bits at: word put: ((bits at: word) bitOr: (colorIndex bitShift: 24 - (x \\ 4 * 8))) ]
]

{ #category : 'writing' }
ChGifWriter >> saveAs: aFile [
	"Write the GIF in this file, in place of what the file holds."

	| bytes |
	bytes := self gif.
	aFile ensureDelete.
	aFile binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ]
]

{ #category : 'accessing' }
ChGifWriter >> showsCoordinates: aBoolean [

	drawing showsCoordinates: aBoolean
]

{ #category : 'accessing' }
ChGifWriter >> size: aNumber [

	drawing size: aNumber
]
