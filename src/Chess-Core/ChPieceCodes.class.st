"
I name the small integers that stand for pieces on the board of a position.

A piece is its kind, from `Pawn` to `King`, plus its colour, `White` or `Black`. An empty square is 0. So `piece bitAnd: 7` is the kind of a piece, and `piece bitAnd: 8` its colour.

The rules use these integers because a board of 64 bytes is copied for every move. Everywhere else, use the objects of `ChPiece`:

	(ChPiece code: Knight + Black) fenLetter. ""$n""
"
Class {
	#name : 'ChPieceCodes',
	#superclass : 'SharedPool',
	#classVars : [
		'Bishop',
		'Black',
		'King',
		'Knight',
		'Pawn',
		'Queen',
		'Rook',
		'White'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'class initialization' }
ChPieceCodes class >> initialize [

	Pawn := 1.
	Knight := 2.
	Bishop := 3.
	Rook := 4.
	Queen := 5.
	King := 6.
	White := 0.
	Black := 8
]
