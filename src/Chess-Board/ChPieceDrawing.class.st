"
I am the picture of a piece, made of lines and curves, so I am sharp at any size. I draw on the Cairo context of an Alexandrie canvas, in a square whose corner is at 0@0:

	| canvas |
	canvas := AeCanvas extent: 90 @ 90.
	(ChPieceDrawing of: (ChPiece white: #knight)) drawOn: canvas privateAeCairoContext size: 90.
	canvas asForm

The pictures are by Colin M.L. Burnett (Cburnett), from Wikimedia Commons, under the BSD licence. The file NOTICE.md at the root of the repository names each file and holds the licence.

Internal representation: each picture is a list of shapes, drawn one after the other in a square of 45 units. A shape has the colour of its inside and of its line (`nil` for none), the width of the line, the form of its ends and of its corners, and its path. The path uses the commands M, L, C and Z of SVG, with absolute positions only.
"
Class {
	#name : 'ChPieceDrawing',
	#superclass : 'Object',
	#instVars : [
		'shapes'
	],
	#classInstVars : [
		'drawings'
	],
	#category : 'Chess-Board',
	#package : 'Chess-Board'
}

{ #category : 'private' }
ChPieceDrawing class >> allDrawings [

	| all |
	all := Array new: 14.
	ChPiece all do: [ :piece |
			all at: piece code put: (self new
					 shapes: (self perform: (piece color , piece kind capitalized) asSymbol);
					 yourself) ].
	^ all
]

{ #category : 'instance creation' }
ChPieceDrawing class >> atCode: aCode [
	"The code is one of `ChPieceCodes`, as in the board of a position. It saves the making of a piece."

	^ (drawings ifNil: [ drawings := self allDrawings ]) at: aCode
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackBishop [

	^ #(
		   #( black black 1.5 butt round 'M 9 36.6 C 12.39 35.63 19.11 37.03 22.5 34.6 C 25.89 37.03 32.61 35.63 36 36.6 C 36 36.6 37.65 37.14 39 38.6 C 38.32 39.57 37.35 39.59 36 39.1 C 32.61 38.13 25.89 39.56 22.5 38.1 C 19.11 39.56 12.39 38.13 9 39.1 C 7.65 39.59 6.68 39.57 6 38.6 C 7.35 37.14 9 36.6 9 36.6 Z' )
		   #( black black 1.5 butt round 'M 15 32.6 C 17.5 35.1 27.5 35.1 30 32.6 C 30.5 31.1 30 30.6 30 30.6 C 30 28.1 27.5 26.6 27.5 26.6 C 33 25.1 33.5 15.1 22.5 11.1 C 11.5 15.1 12 25.1 17.5 26.6 C 17.5 26.6 15 28.1 15 30.6 C 15 30.6 14.5 31.1 15 32.6 Z' )
		   #( black black 1.5 butt round 'M 25 8.6 C 25 9.98 23.88 11.1 22.5 11.1 C 21.12 11.1 20 9.98 20 8.6 C 20 7.22 21.12 6.1 22.5 6.1 C 23.88 6.1 25 7.22 25 8.6 Z' )
		   #( nil white 1.5 round miter 'M 17.5 26.6 L 27.5 26.6 M 15 30.6 L 30 30.6 M 22.5 16.1 L 22.5 21.1 M 20 18.6 L 25 18.6' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackKing [

	^ #(
		   #( nil black 1.5 round miter 'M 22.5 11.63 L 22.5 6' )
		   #( black black 1.5 butt miter 'M 22.5 25 C 22.5 25 27 17.5 25.5 14.5 C 25.5 14.5 24.5 12 22.5 12 C 20.5 12 19.5 14.5 19.5 14.5 C 18 17.5 22.5 25 22.5 25' )
		   #( black black 1.5 round round 'M 12.5 37 C 18 40.5 27 40.5 32.5 37 L 32.5 30 C 32.5 30 41.5 25.5 38.5 19.5 C 34.5 13 25 16 22.5 23.5 L 22.5 27 L 22.5 23.5 C 20 16 10.5 13 6.5 19.5 C 3.5 25.5 12.5 30 12.5 30 L 12.5 37' )
		   #( nil black 1.5 round miter 'M 20 8 L 25 8' )
		   #( nil white 1.5 round round 'M 32 29.5 C 32 29.5 40.5 25.5 38.03 19.85 C 34.15 14 25 18 22.5 24.5 L 22.5 26.6 L 22.5 24.5 C 20 18 10.85 14 6.97 19.85 C 4.5 25.5 13 29.5 13 29.5' )
		   #( nil white 1.5 round round 'M 12.5 30 C 18 27 27 27 32.5 30 M 12.5 33.5 C 18 30.5 27 30.5 32.5 33.5 M 12.5 37 C 18 34 27 34 32.5 37' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackKnight [

	^ #(
		   #( black black 1.5 round round 'M 22 10.3 C 32.5 11.3 38.5 18.3 38 39.3 L 15 39.3 C 15 30.3 25 32.8 23 18.3' )
		   #( black black 1.5 round round 'M 24 18.3 C 24.38 21.21 18.45 25.67 16 27.3 C 13 29.3 13.18 31.64 11 31.3 C 9.96 30.36 12.41 28.26 11 28.3 C 10 28.3 11.19 29.53 10 30.3 C 9 30.3 6 31.3 6 26.3 C 6 24.3 12 14.3 12 14.3 C 12 14.3 13.89 12.4 14 10.8 C 13.27 9.81 13.5 8.8 13.5 7.8 C 14.5 6.8 16.5 10.3 16.5 10.3 L 18.5 10.3 C 18.5 10.3 19.28 8.31 21 7.3 C 22 7.3 22 10.3 22 10.3' )
		   #( white white 1.5 round round 'M 9.5 25.8 C 9.5 26.08 9.28 26.3 9 26.3 C 8.72 26.3 8.5 26.08 8.5 25.8 C 8.5 25.52 8.72 25.3 9 25.3 C 9.28 25.3 9.5 25.52 9.5 25.8 Z' )
		   #( white white 1.5 round round 'M 14.93 16.05 C 14.52 16.77 13.99 17.24 13.75 17.1 C 13.51 16.96 13.65 16.27 14.07 15.55 C 14.48 14.83 15.01 14.36 15.25 14.5 C 15.49 14.64 15.35 15.33 14.93 16.05 Z' )
		   #( white nil 1.5 round round 'M 24.55 10.7 L 24.1 12.15 L 24.6 12.3 C 27.75 13.3 30.25 14.79 32.5 19.05 C 34.75 23.31 35.75 29.36 35.25 39.3 L 35.2 39.8 L 37.45 39.8 L 37.5 39.3 C 38 29.24 36.62 22.45 34.25 17.96 C 31.88 13.47 28.46 11.32 25.06 10.8 L 24.55 10.7 Z' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackPawn [

	^ #(
		   #( black black 1.5 round miter 'M 22.5 9 C 20.29 9 18.5 10.79 18.5 13 C 18.5 13.89 18.79 14.71 19.28 15.38 C 17.33 16.5 16 18.59 16 21 C 16 23.03 16.94 24.84 18.41 26.03 C 15.41 27.09 11 31.58 11 39.5 L 34 39.5 C 34 31.58 29.59 27.09 26.59 26.03 C 28.06 24.84 29 23.03 29 21 C 29 18.59 27.67 16.5 25.72 15.38 C 26.21 14.71 26.5 13.89 26.5 13 C 26.5 10.79 24.71 9 22.5 9 Z' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackQueen [

	^ #(
		   #( black black 1.5 butt round 'M 9 26 C 17.5 24.5 30 24.5 36 26 L 38.5 13.5 L 31 25 L 30.7 10.9 L 25.5 24.5 L 22.5 10 L 19.5 24.5 L 14.3 10.9 L 14 25 L 6.5 13.5 L 9 26 Z' )
		   #( black black 1.5 round round 'M 9 26 C 9 28 10.5 28 11.5 30 C 12.5 31.5 12.5 31 12 33.5 C 10.5 34.5 11 36 11 36 C 9.5 37.5 11 38.5 11 38.5 C 17.5 39.5 27.5 39.5 34 38.5 C 34 38.5 35.5 37.5 34 36 C 34 36 34.5 34.5 33 33.5 C 32.5 31 32.5 31.5 33.5 30 C 34.5 28 36 28 36 26 C 27.5 24.5 17.5 24.5 9 26 Z' )
		   #( black black 1.5 round round 'M 11.5 30 C 15 29 30 29 33.5 30' )
		   #( black black 1.5 round round 'M 12 33.5 C 18 32.5 27 32.5 33 33.5' )
		   #( black black 1.5 round round 'M 8 12 C 8 13.1 7.1 14 6 14 C 4.9 14 4 13.1 4 12 C 4 10.9 4.9 10 6 10 C 7.1 10 8 10.9 8 12 Z' )
		   #( black black 1.5 round round 'M 16 9 C 16 10.1 15.1 11 14 11 C 12.9 11 12 10.1 12 9 C 12 7.9 12.9 7 14 7 C 15.1 7 16 7.9 16 9 Z' )
		   #( black black 1.5 round round 'M 24.5 8 C 24.5 9.1 23.6 10 22.5 10 C 21.4 10 20.5 9.1 20.5 8 C 20.5 6.9 21.4 6 22.5 6 C 23.6 6 24.5 6.9 24.5 8 Z' )
		   #( black black 1.5 round round 'M 33 9 C 33 10.1 32.1 11 31 11 C 29.9 11 29 10.1 29 9 C 29 7.9 29.9 7 31 7 C 32.1 7 33 7.9 33 9 Z' )
		   #( black black 1.5 round round 'M 41 12 C 41 13.1 40.1 14 39 14 C 37.9 14 37 13.1 37 12 C 37 10.9 37.9 10 39 10 C 40.1 10 41 10.9 41 12 Z' )
		   #( nil black 1.5 butt round 'M 11 38.5 C 18.45 41.09 26.55 41.09 34 38.5' )
		   #( nil white 1.5 round round 'M 11 29 C 18.45 26.41 26.55 26.41 34 29' )
		   #( nil white 1.5 round round 'M 12.5 31.5 L 32.5 31.5' )
		   #( nil white 1.5 round round 'M 11.5 34.5 C 18.64 36.86 26.36 36.86 33.5 34.5' )
		   #( nil white 1.5 round round 'M 10.5 37.5 C 18.25 40.33 26.75 40.33 34.5 37.5' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> blackRook [

	^ #(
		   #( black black 1.5 butt round 'M 9 39.3 L 36 39.3 L 36 36.3 L 9 36.3 L 9 39.3 Z' )
		   #( black black 1.5 butt round 'M 12.5 32.3 L 14 29.8 L 31 29.8 L 32.5 32.3 L 12.5 32.3 Z' )
		   #( black black 1.5 butt round 'M 12 36.3 L 12 32.3 L 33 32.3 L 33 36.3 L 12 36.3 Z' )
		   #( black black 1.5 butt miter 'M 14 29.8 L 14 16.8 L 31 16.8 L 31 29.8 L 14 29.8 Z' )
		   #( black black 1.5 butt round 'M 14 16.8 L 11 14.3 L 34 14.3 L 31 16.8 L 14 16.8 Z' )
		   #( black black 1.5 butt round 'M 11 14.3 L 11 9.3 L 15 9.3 L 15 11.3 L 20 11.3 L 20 9.3 L 25 9.3 L 25 11.3 L 30 11.3 L 30 9.3 L 34 9.3 L 34 14.3 L 11 14.3 Z' )
		   #( nil white 1 round miter 'M 12 35.8 L 33 35.8 L 33 35.8' )
		   #( nil white 1 round miter 'M 13 31.8 L 32 31.8' )
		   #( nil white 1 round miter 'M 14 29.8 L 31 29.8' )
		   #( nil white 1 round miter 'M 14 16.8 L 31 16.8' )
		   #( nil white 1 round miter 'M 11 14.3 L 34 14.3' ) )
]

{ #category : 'instance creation' }
ChPieceDrawing class >> of: aPiece [

	^ self atCode: aPiece code
]

{ #category : 'pieces' }
ChPieceDrawing class >> whiteBishop [

	^ #(
		   #( white black 1.5 butt round 'M 9 36.6 C 12.39 35.63 19.11 37.03 22.5 34.6 C 25.89 37.03 32.61 35.63 36 36.6 C 36 36.6 37.65 37.14 39 38.6 C 38.32 39.57 37.35 39.59 36 39.1 C 32.61 38.13 25.89 39.56 22.5 38.1 C 19.11 39.56 12.39 38.13 9 39.1 C 7.65 39.59 6.68 39.57 6 38.6 C 7.35 37.14 9 36.6 9 36.6 Z' )
		   #( white black 1.5 butt round 'M 15 32.6 C 17.5 35.1 27.5 35.1 30 32.6 C 30.5 31.1 30 30.6 30 30.6 C 30 28.1 27.5 26.6 27.5 26.6 C 33 25.1 33.5 15.1 22.5 11.1 C 11.5 15.1 12 25.1 17.5 26.6 C 17.5 26.6 15 28.1 15 30.6 C 15 30.6 14.5 31.1 15 32.6 Z' )
		   #( white black 1.5 butt round 'M 25 8.6 C 25 9.98 23.88 11.1 22.5 11.1 C 21.12 11.1 20 9.98 20 8.6 C 20 7.22 21.12 6.1 22.5 6.1 C 23.88 6.1 25 7.22 25 8.6 Z' )
		   #( nil black 1.5 round miter 'M 17.5 26.6 L 27.5 26.6 M 15 30.6 L 30 30.6 M 22.5 16.1 L 22.5 21.1 M 20 18.6 L 25 18.6' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> whiteKing [

	^ #(
		   #( nil black 1.5 round miter 'M 22.5 11.63 L 22.5 6 M 20 8 L 25 8' )
		   #( white black 1.5 butt miter 'M 22.5 25 C 22.5 25 27 17.5 25.5 14.5 C 25.5 14.5 24.5 12 22.5 12 C 20.5 12 19.5 14.5 19.5 14.5 C 18 17.5 22.5 25 22.5 25' )
		   #( white black 1.5 round round 'M 12.5 37 C 18 40.5 27 40.5 32.5 37 L 32.5 30 C 32.5 30 41.5 25.5 38.5 19.5 C 34.5 13 25 16 22.5 23.5 L 22.5 27 L 22.5 23.5 C 20 16 10.5 13 6.5 19.5 C 3.5 25.5 12.5 30 12.5 30 L 12.5 37' )
		   #( nil black 1.5 round round 'M 12.5 30 C 18 27 27 27 32.5 30 M 12.5 33.5 C 18 30.5 27 30.5 32.5 33.5 M 12.5 37 C 18 34 27 34 32.5 37' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> whiteKnight [

	^ #(
		   #( white black 1.5 round round 'M 22 10.3 C 32.5 11.3 38.5 18.3 38 39.3 L 15 39.3 C 15 30.3 25 32.8 23 18.3' )
		   #( white black 1.5 round round 'M 24 18.3 C 24.38 21.21 18.45 25.67 16 27.3 C 13 29.3 13.18 31.64 11 31.3 C 9.96 30.36 12.41 28.26 11 28.3 C 10 28.3 11.19 29.53 10 30.3 C 9 30.3 6 31.3 6 26.3 C 6 24.3 12 14.3 12 14.3 C 12 14.3 13.89 12.4 14 10.8 C 13.27 9.81 13.5 8.8 13.5 7.8 C 14.5 6.8 16.5 10.3 16.5 10.3 L 18.5 10.3 C 18.5 10.3 19.28 8.31 21 7.3 C 22 7.3 22 10.3 22 10.3' )
		   #( black black 1.5 round round 'M 9.5 25.8 C 9.5 26.08 9.28 26.3 9 26.3 C 8.72 26.3 8.5 26.08 8.5 25.8 C 8.5 25.52 8.72 25.3 9 25.3 C 9.28 25.3 9.5 25.52 9.5 25.8 Z' )
		   #( black black 1.5 round round 'M 14.93 16.05 C 14.52 16.77 13.99 17.24 13.75 17.1 C 13.51 16.96 13.65 16.27 14.07 15.55 C 14.48 14.83 15.01 14.36 15.25 14.5 C 15.49 14.64 15.35 15.33 14.93 16.05 Z' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> whitePawn [

	^ #(
		   #( white black 1.5 round miter 'M 22.5 9 C 20.29 9 18.5 10.79 18.5 13 C 18.5 13.89 18.79 14.71 19.28 15.38 C 17.33 16.5 16 18.59 16 21 C 16 23.03 16.94 24.84 18.41 26.03 C 15.41 27.09 11 31.58 11 39.5 L 34 39.5 C 34 31.58 29.59 27.09 26.59 26.03 C 28.06 24.84 29 23.03 29 21 C 29 18.59 27.67 16.5 25.72 15.38 C 26.21 14.71 26.5 13.89 26.5 13 C 26.5 10.79 24.71 9 22.5 9 Z' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> whiteQueen [

	^ #(
		   #( white black 1.5 butt round 'M 9 26 C 17.5 24.5 30 24.5 36 26 L 38.5 13.5 L 31 25 L 30.7 10.9 L 25.5 24.5 L 22.5 10 L 19.5 24.5 L 14.3 10.9 L 14 25 L 6.5 13.5 L 9 26 Z' )
		   #( white black 1.5 butt round 'M 9 26 C 9 28 10.5 28 11.5 30 C 12.5 31.5 12.5 31 12 33.5 C 10.5 34.5 11 36 11 36 C 9.5 37.5 11 38.5 11 38.5 C 17.5 39.5 27.5 39.5 34 38.5 C 34 38.5 35.5 37.5 34 36 C 34 36 34.5 34.5 33 33.5 C 32.5 31 32.5 31.5 33.5 30 C 34.5 28 36 28 36 26 C 27.5 24.5 17.5 24.5 9 26 Z' )
		   #( nil black 1.5 butt round 'M 11.5 30 C 15 29 30 29 33.5 30' )
		   #( nil black 1.5 butt round 'M 12 33.5 C 18 32.5 27 32.5 33 33.5' )
		   #( white black 1.5 butt round 'M 8 12 C 8 13.1 7.1 14 6 14 C 4.9 14 4 13.1 4 12 C 4 10.9 4.9 10 6 10 C 7.1 10 8 10.9 8 12 Z' )
		   #( white black 1.5 butt round 'M 16 9 C 16 10.1 15.1 11 14 11 C 12.9 11 12 10.1 12 9 C 12 7.9 12.9 7 14 7 C 15.1 7 16 7.9 16 9 Z' )
		   #( white black 1.5 butt round 'M 24.5 8 C 24.5 9.1 23.6 10 22.5 10 C 21.4 10 20.5 9.1 20.5 8 C 20.5 6.9 21.4 6 22.5 6 C 23.6 6 24.5 6.9 24.5 8 Z' )
		   #( white black 1.5 butt round 'M 33 9 C 33 10.1 32.1 11 31 11 C 29.9 11 29 10.1 29 9 C 29 7.9 29.9 7 31 7 C 32.1 7 33 7.9 33 9 Z' )
		   #( white black 1.5 butt round 'M 41 12 C 41 13.1 40.1 14 39 14 C 37.9 14 37 13.1 37 12 C 37 10.9 37.9 10 39 10 C 40.1 10 41 10.9 41 12 Z' ) )
]

{ #category : 'pieces' }
ChPieceDrawing class >> whiteRook [

	^ #(
		   #( white black 1.5 butt round 'M 9 39.3 L 36 39.3 L 36 36.3 L 9 36.3 L 9 39.3 Z' )
		   #( white black 1.5 butt round 'M 12 36.3 L 12 32.3 L 33 32.3 L 33 36.3 L 12 36.3 Z' )
		   #( white black 1.5 butt round 'M 11 14.3 L 11 9.3 L 15 9.3 L 15 11.3 L 20 11.3 L 20 9.3 L 25 9.3 L 25 11.3 L 30 11.3 L 30 9.3 L 34 9.3 L 34 14.3' )
		   #( white black 1.5 round round 'M 34 14.3 L 31 17.3 L 14 17.3 L 11 14.3' )
		   #( white black 1.5 butt miter 'M 31 17.3 L 31 29.8 L 14 29.8 L 14 17.3' )
		   #( white black 1.5 round round 'M 31 29.8 L 32.5 32.3 L 12.5 32.3 L 14 29.8' )
		   #( nil black 1.5 round miter 'M 11 14.3 L 34 14.3' ) )
]

{ #category : 'private' }
ChPieceDrawing >> addCommand: aCommand to: aContext [

	| letter |
	letter := aCommand first.
	letter = $M ifTrue: [ ^ aContext moveToX: aCommand second y: aCommand third ].
	letter = $L ifTrue: [ ^ aContext lineToX: aCommand second y: aCommand third ].
	letter = $Z ifTrue: [ ^ aContext closePath ].
	aContext
		curveViaX: aCommand second
		y: aCommand third
		viaX: aCommand fourth
		y: aCommand fifth
		toX: aCommand sixth
		y: aCommand seventh
]

{ #category : 'private' }
ChPieceDrawing >> colorNamed: aSymbol [

	^ aSymbol = #white
		  ifTrue: [ Color white ]
		  ifFalse: [ Color black ]
]

{ #category : 'private' }
ChPieceDrawing >> commandsOf: aString [
	"Answer an array for each command: its letter, then its numbers."

	| commands |
	commands := OrderedCollection new.
	aString substrings do: [ :token |
			token first isLetter
				ifTrue: [ commands add: (OrderedCollection with: token first) ]
				ifFalse: [ commands last add: token asNumber asFloat ] ].
	^ commands collect: [ :command | command asArray ] as: Array
]

{ #category : 'drawing' }
ChPieceDrawing >> drawOn: aContext size: aNumber [

	aContext restoreStateAfter: [
			aContext scaleByX: aNumber / 45.0 y: aNumber / 45.0.
			aContext strokeJoinMiterLimit: 4.0.
			shapes do: [ :shape | self drawShape: shape on: aContext ] ]
]

{ #category : 'private' }
ChPieceDrawing >> drawShape: aShape on: aContext [

	aContext resetPath.
	aShape sixth do: [ :command | self addCommand: command to: aContext ].
	aShape first ifNotNil: [ :name |
			aContext sourceColor: (self colorNamed: name).
			aContext fillPreserve ].
	aShape second ifNotNil: [ :name |
			aContext sourceColor: (self colorNamed: name).
			aContext strokeSize: aShape third.
			aShape fourth = #round
				ifTrue: [ aContext useStrokeCapRound ]
				ifFalse: [ aContext useStrokeCapButt ].
			aShape fifth = #round
				ifTrue: [ aContext useStrokeJoinRound ]
				ifFalse: [ aContext useStrokeJoinMiter ].
			aContext stroke ].
	aContext resetPath
]

{ #category : 'initialization' }
ChPieceDrawing >> shapes: anArray [
	"Read the path of each shape once, since I am drawn often."

	shapes := anArray collect: [ :shape | shape allButLast copyWith: (self commandsOf: shape last) ]
]
