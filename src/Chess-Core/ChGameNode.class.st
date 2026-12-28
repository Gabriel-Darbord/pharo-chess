"
I am a place in the tree of moves of a game: the position after a move, with what the annotator wrote about the move. The root of the tree has no move.

	| game node |
	game := ChGame new.
	node := game root playSan: 'e4'.
	node comment: 'The best move by test'.
	node addMark: 1. ""written $1, it means a good move""
	node playSan: 'e5'.
	node playSan: 'c5'. ""a variation, because e5 is there already""

My first child is the main line, and each other child starts a variation. Playing a move that I have already answers the child that is there.

- `comment` is the text after my move.
- `commentBefore` is the text before my move. PGN has a place for it only when my move starts a variation.
- `marks` holds the numbers that PGN calls NAG. From 1 to 6 they are `!`, `?`, `!!`, `??`, `!?` and `?!`.
"
Class {
	#name : 'ChGameNode',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'position',
		'children',
		'comment',
		'commentBefore',
		'marks'
	],
	#category : 'Chess-Core-Notations',
	#package : 'Chess-Core',
	#tag : 'Notations'
}

{ #category : 'instance creation' }
ChGameNode class >> parent: aNode position: aPosition [

	^ self new setParent: aNode position: aPosition
]

{ #category : 'playing' }
ChGameNode >> addChildAfter: aMove [
	"Add a node after a move that is known to be legal, even when a child has the move already."

	| child |
	child := self class parent: self position: (position playUnchecked: aMove).
	children := children copyWith: child.
	^ child
]

{ #category : 'annotations' }
ChGameNode >> addComment: aString [
	"Add a line to the text after my move."

	self comment: (comment
			 ifEmpty: [ aString ]
			 ifNotEmpty: [ comment , String lf , aString ])
]

{ #category : 'annotations' }
ChGameNode >> addMark: anInteger [

	(marks includes: anInteger) ifFalse: [ marks := marks copyWith: anInteger ]
]

{ #category : 'accessing' }
ChGameNode >> children [
	"Answer the nodes after me: the main line first, then the variations."

	^ children
]

{ #category : 'private' }
ChGameNode >> clean: aString [
	"The lines of a comment end with a line feed, whatever file it comes from."

	^ aString withUnixLineEndings trimBoth
]

{ #category : 'annotations' }
ChGameNode >> comment [
	"Answer the text after my move, or an empty string."

	^ comment
]

{ #category : 'annotations' }
ChGameNode >> comment: aString [

	comment := self clean: aString
]

{ #category : 'annotations' }
ChGameNode >> commentBefore [

	^ commentBefore
]

{ #category : 'annotations' }
ChGameNode >> commentBefore: aString [

	commentBefore := self clean: aString
]

{ #category : 'comparing' }
ChGameNode >> hasSameTreeAs: aNode [
	"Answer whether the same moves, comments and marks start from both nodes."

	^ position = aNode position and: [
		  comment = aNode comment and: [
			  commentBefore = aNode commentBefore and: [
				  marks = aNode marks and: [
					  children size = aNode children size and: [
						  (1 to: children size) allSatisfy: [ :index | (children at: index) hasSameTreeAs: (aNode children at: index) ] ] ] ] ] ]
]

{ #category : 'testing' }
ChGameNode >> isMainLine [
	"Answer whether the main line of the game leads to me."

	| node |
	node := self.
	[ node isRoot ] whileFalse: [
		node parent next == node ifFalse: [ ^ false ].
		node := node parent ].
	^ true
]

{ #category : 'testing' }
ChGameNode >> isRoot [

	^ parent isNil
]

{ #category : 'accessing' }
ChGameNode >> mainLine [
	"Answer the nodes after me, following the first child each time."

	| nodes node |
	nodes := OrderedCollection new.
	node := self.
	[ (node := node next) isNil ] whileFalse: [ nodes add: node ].
	^ nodes
]

{ #category : 'annotations' }
ChGameNode >> marks [

	^ marks
]

{ #category : 'accessing' }
ChGameNode >> move [
	"Answer the move that leads to me, or nil for the root."

	^ parent ifNotNil: [ position lastMove ]
]

{ #category : 'accessing' }
ChGameNode >> next [
	"Answer the next node of the main line, or nil at its end."

	^ children ifNotEmpty: [ children first ] ifEmpty: [ nil ]
]

{ #category : 'accessing' }
ChGameNode >> parent [
	"Answer the node before my move, or nil for the root."

	^ parent
]

{ #category : 'playing' }
ChGameNode >> play: aMove [
	"Answer the node after the move. When I do not have it yet, it becomes my last variation, or the main line when I had no move."

	^ children detect: [ :child | child move = aMove ] ifNone: [
		  position checkLegal: aMove.
		  self addChildAfter: aMove ]
]

{ #category : 'playing' }
ChGameNode >> playSan: aString [

	^ self play: (position moveFromSan: aString)
]

{ #category : 'playing' }
ChGameNode >> playUci: aString [

	^ self play: (position moveFromUci: aString)
]

{ #category : 'accessing' }
ChGameNode >> position [

	^ position
]

{ #category : 'printing' }
ChGameNode >> printOn: aStream [

	aStream << 'a ChGameNode (' << (self isRoot
		 ifTrue: [ 'root' ]
		 ifFalse: [ self san ]) << ')'
]

{ #category : 'variations' }
ChGameNode >> promote: aNode [
	"Make one of my children the main line."

	children := { aNode } , (children copyWithout: aNode)
]

{ #category : 'variations' }
ChGameNode >> remove: aNode [
	"Remove one of my children, and all that follows it."

	children := children copyWithout: aNode
]

{ #category : 'annotations' }
ChGameNode >> removeMark: anInteger [

	marks := marks copyWithout: anInteger
]

{ #category : 'accessing' }
ChGameNode >> san [
	"Answer my move as people write it."

	^ parent position sanOf: self move
]

{ #category : 'initialization' }
ChGameNode >> setParent: aNode position: aPosition [

	parent := aNode.
	position := aPosition.
	children := #(  ).
	marks := #(  ).
	comment := commentBefore := ''
]
