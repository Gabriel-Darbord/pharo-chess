"
I say how well the opponent in Pharo plays.

	ChLevel all. ""from the weakest to the strongest""
	ChLevel beginner.
	ChLevel named: 'Expert'.

A level is made of:

- `depth`, how many moves ahead it looks at most;
- `nodes`, how many positions it looks at before it plays. So the strength does not depend on the speed of the computer;
- `noise`, how wrong it judges a position, in hundredths of a pawn. A little noise also makes two games differ;
- `oversight`, how many moves out of 100 it does not see at all;
- `isCareful`, whether it follows captures to their end before it judges. A player who does not do it takes a protected pawn with a queen.

`time` is the longest time for a move, whatever the level. Only a slow computer reaches it.
"
Class {
	#name : 'ChLevel',
	#superclass : 'Object',
	#instVars : [
		'name',
		'depth',
		'nodes',
		'noise',
		'oversight',
		'isCareful'
	],
	#category : 'Chess-Opponent',
	#package : 'Chess-Opponent'
}

{ #category : 'accessing' }
ChLevel class >> all [
	"Answer the levels, the weakest first."

	^ {
		  self beginner.
		  self casual.
		  self club.
		  self strong.
		  self expert }
]

{ #category : 'accessing' }
ChLevel class >> beginner [
	"Look at one move only, miss many, and do not see that a piece is protected."

	^ self new
		  name: 'Beginner';
		  depth: 1;
		  noise: 120;
		  oversight: 30;
		  beCareless
]

{ #category : 'accessing' }
ChLevel class >> casual [
	"Follow captures to their end, but do not wait for the answer to a quiet move."

	^ self new
		  name: 'Casual';
		  depth: 1;
		  noise: 60;
		  oversight: 5
]

{ #category : 'accessing' }
ChLevel class >> club [
	"See the answer to each move."

	^ self new
		  name: 'Club';
		  depth: 2;
		  noise: 40
]

{ #category : 'accessing' }
ChLevel class >> expert [

	^ self new
		  name: 'Expert';
		  nodes: 500000
]

{ #category : 'accessing' }
ChLevel class >> named: aString [

	^ self all detect: [ :level | level name = aString ] ifNone: [ NotFound signalFor: aString ]
]

{ #category : 'accessing' }
ChLevel class >> strong [

	^ self new
		  name: 'Strong';
		  nodes: 10000
]

{ #category : 'initialization' }
ChLevel >> beCareless [

	isCareful := false
]

{ #category : 'accessing' }
ChLevel >> depth [

	^ depth
]

{ #category : 'accessing' }
ChLevel >> depth: anInteger [

	depth := anInteger
]

{ #category : 'initialization' }
ChLevel >> initialize [

	super initialize.
	name := 'Custom'.
	depth := 60.
	nodes := 1000000.
	noise := 8.
	oversight := 0.
	isCareful := true
]

{ #category : 'testing' }
ChLevel >> isCareful [

	^ isCareful
]

{ #category : 'accessing' }
ChLevel >> name [

	^ name
]

{ #category : 'accessing' }
ChLevel >> name: aString [

	name := aString
]

{ #category : 'accessing' }
ChLevel >> nodes [

	^ nodes
]

{ #category : 'accessing' }
ChLevel >> nodes: anInteger [

	nodes := anInteger
]

{ #category : 'accessing' }
ChLevel >> noise [

	^ noise
]

{ #category : 'accessing' }
ChLevel >> noise: anInteger [

	noise := anInteger
]

{ #category : 'accessing' }
ChLevel >> oversight [

	^ oversight
]

{ #category : 'accessing' }
ChLevel >> oversight: anInteger [

	oversight := anInteger
]

{ #category : 'printing' }
ChLevel >> printOn: aStream [

	aStream << 'a ChLevel (' << name << ')'
]

{ #category : 'accessing' }
ChLevel >> time [

	^ 8 seconds
]
