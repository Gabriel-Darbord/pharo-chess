"
I am a position of a game: the pieces on the board, the side to move, and what FEN adds to them. I know my legal moves and whether the game is over.

I do not change. Playing a move answers another position, which knows me as `previous`:

	| position |
	position := ChPosition initial.
	position := position playSan: 'e4'.
	position := position playSan: 'e5'.
	position fen. ""'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2'""
	position previous lastMove. ""a ChMove (e2e4)""
	position legalMoves size. ""29""

So going back needs no undo, and I can count how often I occurred. Two positions are equal when their FEN fields are equal, whatever the moves before them.

`outcome` tells whether the game is over, and why.

Internal representation:

- `board` holds 64 bytes, one per square, with the integers of `ChPieceCodes`.
- `castlingRooks` holds four squares: the rooks with which White may castle on the king's side and on the queen's side, then the same for Black. A 0 means that the right is lost.
- `enPassantSquare` is the square behind a pawn that has just moved two squares, or 0. It is set even when no pawn can capture there.
"
Class {
	#name : 'ChPosition',
	#superclass : 'Object',
	#instVars : [
		'board',
		'isWhiteToMove',
		'castlingRooks',
		'enPassantSquare',
		'halfmoveClock',
		'fullmoveNumber',
		'whiteKing',
		'blackKing',
		'isChess960',
		'previous',
		'lastMove',
		'legalMoves'
	],
	#pools : [
		'ChPieceCodes'
	],
	#category : 'Chess-Core-Rules',
	#package : 'Chess-Core',
	#tag : 'Rules'
}

{ #category : 'private' }
ChPosition class >> backRank: letters [

	| board king rooks |
	board := ByteArray new: 64.
	letters doWithIndex: [ :letter :file |
		| code |
		code := (ChPiece fenLetter: letter) code.
		board
			at: file put: code;
			at: file + 8 put: Pawn;
			at: file + 48 put: Black + Pawn;
			at: file + 56 put: Black + code ].
	king := letters indexOf: $K.
	rooks := {
		         (letters indexOf: $R startingAt: king).
		         (letters indexOf: $R) }.
	^ self
		  board: board
		  isWhiteToMove: true
		  castlingRooks: (rooks , (rooks collect: [ :square | square + 56 ])) asByteArray
		  enPassantSquare: 0
		  halfmoveClock: 0
		  fullmoveNumber: 1
]

{ #category : 'instance creation' }
ChPosition class >> board: aByteArray isWhiteToMove: aBoolean [

	^ self
		  board: aByteArray
		  isWhiteToMove: aBoolean
		  castlingRooks: (ByteArray new: 4)
		  enPassantSquare: 0
		  halfmoveClock: 0
		  fullmoveNumber: 1
]

{ #category : 'instance creation' }
ChPosition class >> board: aByteArray isWhiteToMove: aBoolean castlingRooks: rookSquares enPassantSquare: square halfmoveClock: clock fullmoveNumber: number [
	"The class comment explains the arguments. Signal ChInvalidPosition when the rules have no answer for the position."

	| position |
	position := self new
		            setBoard: aByteArray
		            isWhiteToMove: aBoolean
		            castlingRooks: rookSquares
		            enPassantSquare: square
		            halfmoveClock: clock
		            fullmoveNumber: number.
	ChPositionValidator validate: position.
	^ position
]

{ #category : 'instance creation' }
ChPosition class >> chess960: anInteger [
	"Answer a starting position of Chess960 by its number, from 0 to 959. Number 518 is the one of standard chess."

	(anInteger between: 0 and: 959) ifFalse: [ ^ SubscriptOutOfBounds signalFor: anInteger ].
	^ (self backRank: (self chess960BackRank: anInteger)) asChess960
]

{ #category : 'private' }
ChPosition class >> chess960BackRank: anInteger [
	"Follow the numbering of Reinhard Scharnagl: the bishops first, then the queen and the knights. The rooks and the king fill what is left."

	| rank rest free knights |
	rank := String new: 8 withAll: $-.
	rank at: anInteger \\ 4 * 2 + 2 put: $B.
	rest := anInteger // 4.
	rank at: rest \\ 4 * 2 + 1 put: $B.
	rest := rest // 4.
	free := [ (1 to: 8) select: [ :file | (rank at: file) = $- ] ].
	rank at: (free value at: rest \\ 6 + 1) put: $Q.
	knights := #( #( 1 2 ) #( 1 3 ) #( 1 4 ) #( 1 5 ) #( 2 3 ) #( 2 4 ) #( 2 5 ) #( 3 4 ) #( 3 5 ) #( 4 5 ) ) at: rest // 6 + 1.
	(free value atAll: knights) do: [ :file | rank at: file put: $N ].
	free value with: 'RKR' do: [ :file :letter | rank at: file put: letter ].
	^ rank
]

{ #category : 'instance creation' }
ChPosition class >> fromFen: aString [
	"Answer the position that the FEN describes. Signal ChNotationError when it is wrong."

	^ ChFenParser parse: aString
]

{ #category : 'instance creation' }
ChPosition class >> initial [
	"Answer the position in which a game of standard chess starts."

	^ self backRank: 'RNBQKBNR'
]

{ #category : 'comparing' }
ChPosition >> = anObject [
	"Compare the fields of FEN, not the moves that were played."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [
		  halfmoveClock = anObject halfmoveClock and: [
			  fullmoveNumber = anObject fullmoveNumber and: [ self isRepetitionOf: anObject ] ] ]
]

{ #category : 'private - playing' }
ChPosition >> advance: aMove from: aPosition [

	previous := aPosition.
	lastMove := aMove.
	legalMoves := nil.
	enPassantSquare := 0.
	halfmoveClock := halfmoveClock + 1.
	isWhiteToMove ifFalse: [ fullmoveNumber := fullmoveNumber + 1 ].
	aMove isNull ifFalse: [
		board := board copy.
		self movePiece: (board at: aMove from) with: aMove ].
	isWhiteToMove := isWhiteToMove not
]

{ #category : 'converting' }
ChPosition >> asChess960 [

	^ self shallowCopy setChess960
]

{ #category : 'pieces' }
ChPosition >> at: aSquareName [
	"Answer the piece on a square such as 'e4', or nil."

	^ self pieceAt: (ChSquares named: aSquareName)
]

{ #category : 'accessing' }
ChPosition >> blackKing [

	^ blackKing
]

{ #category : 'accessing' }
ChPosition >> board [
	"Answer the 64 bytes that the class comment describes. Do not change them."

	^ board
]

{ #category : 'ends of the game' }
ChPosition >> canClaimDraw [

	^ self canClaimFiftyMoves or: [ self canClaimThreefoldRepetition ]
]

{ #category : 'ends of the game' }
ChPosition >> canClaimFiftyMoves [
	"Answer whether 50 moves of each side were played without a capture or a pawn move, or whether the side to move can play the last of them. Mate goes first."

	halfmoveClock < 99 ifTrue: [ ^ false ].
	halfmoveClock >= 100 ifTrue: [ ^ self legalMoves isNotEmpty ].
	^ self legalMoves anySatisfy: [ :move |
			  | next |
			  next := self playUnchecked: move.
			  next halfmoveClock = 100 and: [ next legalMoves isNotEmpty ] ]
]

{ #category : 'ends of the game' }
ChPosition >> canClaimThreefoldRepetition [
	"Answer whether I occurred three times, or whether the side to move can play a move that brings a position for the third time."

	self repetitions >= 3 ifTrue: [ ^ true ].
	halfmoveClock < 7 ifTrue: [ ^ false ].
	^ self legalMoves anySatisfy: [ :move | (self playUnchecked: move) repetitions >= 3 ]
]

{ #category : 'private - playing' }
ChPosition >> castle: aMove rook: rook [
	"Move the rook and answer the square of the king."

	| corner isKingSide |
	corner := aMove from - (ChSquares fileOf: aMove from).
	isKingSide := aMove to > aMove from.
	board
		at: aMove to put: 0;
		at: corner + (isKingSide
				 ifTrue: [ 6 ]
				 ifFalse: [ 4 ])
		put: rook.
	^ corner + (isKingSide
		   ifTrue: [ 7 ]
		   ifFalse: [ 3 ])
]

{ #category : 'accessing' }
ChPosition >> castlingRooks [
	"Answer the squares of the rooks with which castling is still allowed, as the class comment describes them."

	^ castlingRooks
]

{ #category : 'private' }
ChPosition >> checkLegal: aMove [

	(aMove isNull
		 ifTrue: [ self isCheck not ]
		 ifFalse: [ self isLegal: aMove ]) ifFalse: [ ChIllegalMove new signalMove: aMove position: self ]
]

{ #category : 'accessing' }
ChPosition >> enPassantSquare [

	^ enPassantSquare
]

{ #category : 'notations' }
ChPosition >> fen [
	"Answer my FEN. The square of en passant is there only when a pawn can legally capture on it, so that the same position always has the same text."

	^ ChFenWriter fenOf: self
]

{ #category : 'private - playing' }
ChPosition >> finishPawnMove: aMove piece: pawn [

	| from to |
	from := aMove from.
	to := aMove to.
	halfmoveClock := 0.
	aMove isPromotion ifTrue: [ ^ board at: to put: pawn - Pawn + aMove promotionCode ].
	(to - from) abs = 16 ifTrue: [ ^ enPassantSquare := from + to // 2 ].
	to = previous enPassantSquare ifTrue: [
		board
			at: (isWhiteToMove
					 ifTrue: [ to - 8 ]
					 ifFalse: [ to + 8 ])
			put: 0 ]
]

{ #category : 'accessing' }
ChPosition >> first [
	"Answer the position from which my moves were played."

	| position |
	position := self.
	[ position previous isNil ] whileFalse: [ position := position previous ].
	^ position
]

{ #category : 'accessing' }
ChPosition >> fullmoveNumber [

	^ fullmoveNumber
]

{ #category : 'private' }
ChPosition >> generateMoves [

	^ (ChMoveGenerator on: self) moves
]

{ #category : 'accessing' }
ChPosition >> halfmoveClock [
	"Answer how many moves of one side were played since the last capture or pawn move."

	^ halfmoveClock
]

{ #category : 'private' }
ChPosition >> hasChess960Castling [

	castlingRooks doWithIndex: [ :rook :index |
		(rook = 0 or: [
			 rook = (#( 8 1 64 57 ) at: index) and: [
				 (index <= 2
					  ifTrue: [ whiteKing ]
					  ifFalse: [ blackKing ]) = (#( 5 5 61 61 ) at: index) ] ]) ifFalse: [ ^ true ] ].
	^ false
]

{ #category : 'ends of the game' }
ChPosition >> hasInsufficientMaterial [
	"Answer whether no sequence of legal moves can give mate, as far as the pieces alone tell: two kings with at most one knight, or with bishops that are all on squares of the same colour."

	| knights light dark |
	knights := light := dark := 0.
	board doWithIndex: [ :code :square |
		| kind |
		kind := code bitAnd: 7.
		(kind = Pawn or: [ kind = Rook or: [ kind = Queen ] ]) ifTrue: [ ^ false ].
		kind = Knight ifTrue: [ knights := knights + 1 ].
		kind = Bishop ifTrue: [
			(ChSquares isLight: square)
				ifTrue: [ light := light + 1 ]
				ifFalse: [ dark := dark + 1 ] ] ].
	knights > 0 ifTrue: [ ^ knights + light + dark = 1 ].
	^ light = 0 or: [ dark = 0 ]
]

{ #category : 'testing' }
ChPosition >> hasLegalEnPassant [
	"Answer whether a pawn can capture en passant now."

	^ enPassantSquare > 0 and: [ (ChMoveGenerator on: self) hasEnPassant ]
]

{ #category : 'comparing' }
ChPosition >> hasSameEnPassantAs: aPosition [

	enPassantSquare = aPosition enPassantSquare ifTrue: [ ^ true ].
	^ (self hasLegalEnPassant or: [ aPosition hasLegalEnPassant ]) not
]

{ #category : 'comparing' }
ChPosition >> hash [

	^ board hash bitXor: isWhiteToMove hash
]

{ #category : 'testing' }
ChPosition >> is: aSquareName attackedBy: aColor [
	"Answer whether a piece of the colour, #white or #black, attacks the square."

	^ (ChMoveGenerator on: self forWhite: aColor ~= #white) isAttacked: (ChSquares named: aSquareName)
]

{ #category : 'moves' }
ChPosition >> isCapture: aMove [

	aMove isNull ifTrue: [ ^ false ].
	(board at: aMove to) = 0 ifTrue: [ ^ self isEnPassant: aMove ].
	^ (self isCastling: aMove) not
]

{ #category : 'moves' }
ChPosition >> isCastling: aMove [

	| king |
	aMove isNull ifTrue: [ ^ false ].
	king := board at: aMove from.
	^ (king bitAnd: 7) = King and: [
		  (board at: aMove to) = (king - King + Rook) ]
]

{ #category : 'testing' }
ChPosition >> isCheck [
	"Answer whether the king of the side to move is attacked."

	^ (ChMoveGenerator on: self) isCheck
]

{ #category : 'testing' }
ChPosition >> isCheckmate [

	^ self legalMoves isEmpty and: [ self isCheck ]
]

{ #category : 'testing' }
ChPosition >> isChess960 [
	"Answer whether castling is written as the king going to its rook. It is so when the game is known to be Chess960, or when a castling of mine does not exist in standard chess."

	^ isChess960
]

{ #category : 'moves' }
ChPosition >> isEnPassant: aMove [

	^ aMove isNull not and: [ aMove to = enPassantSquare and: [ ((board at: aMove from) bitAnd: 7) = Pawn ] ]
]

{ #category : 'moves' }
ChPosition >> isLegal: aMove [

	^ self legalMoves includes: aMove
]

{ #category : 'ends of the game' }
ChPosition >> isOver [

	^ self outcome isOver
]

{ #category : 'comparing' }
ChPosition >> isRepetitionOf: aPosition [
	"Answer whether the rule of repetition takes us for the same position: the same pieces on the same squares, the same side to move and the same possible moves. The counters do not matter."

	^ isWhiteToMove = aPosition isWhiteToMove and: [
		  board = aPosition board and: [
			  castlingRooks = aPosition castlingRooks and: [
				  self hasSameEnPassantAs: aPosition ] ] ]
]

{ #category : 'testing' }
ChPosition >> isStalemate [

	^ self legalMoves isEmpty and: [ self isCheck not ]
]

{ #category : 'accessing' }
ChPosition >> isWhiteToMove [

	^ isWhiteToMove
]

{ #category : 'moves' }
ChPosition >> kingTargetOf: aMove [
	"Answer the square on which the king ends after castling."

	^ aMove from - (ChSquares fileOf: aMove from) + (aMove to > aMove from
		   ifTrue: [ 7 ]
		   ifFalse: [ 3 ])
]

{ #category : 'accessing' }
ChPosition >> lastMove [

	^ lastMove
]

{ #category : 'moves' }
ChPosition >> legalMoves [

	^ legalMoves ifNil: [ legalMoves := self generateMoves asArray ]
]

{ #category : 'private - playing' }
ChPosition >> loseCastling [

	| index |
	index := isWhiteToMove
		         ifTrue: [ 1 ]
		         ifFalse: [ 3 ].
	((castlingRooks at: index) = 0 and: [ (castlingRooks at: index + 1) = 0 ]) ifTrue: [ ^ self ].
	castlingRooks := castlingRooks copy
		                 at: index put: 0;
		                 at: index + 1 put: 0;
		                 yourself
]

{ #category : 'private - playing' }
ChPosition >> loseCastlingWith: square [
	"The rook on the square has moved or was captured."

	| index |
	index := castlingRooks indexOf: square.
	index = 0 ifFalse: [ castlingRooks := castlingRooks copy at: index put: 0; yourself ]
]

{ #category : 'notations' }
ChPosition >> moveFromSan: aString [
	"Answer the legal move that the text means, such as 'Nf3'. Signal ChNotationError when there is none."

	^ (ChMoveParser on: aString in: self) parseSan
]

{ #category : 'notations' }
ChPosition >> moveFromUci: aString [
	"Answer the legal move that the text means, such as 'g1f3'. Signal ChNotationError when there is none."

	^ (ChMoveParser on: aString in: self) parseUci
]

{ #category : 'private - playing' }
ChPosition >> moveKing: king with: aMove [

	| to captured |
	to := aMove to.
	captured := board at: to.
	board at: aMove from put: 0.
	captured = (king - King + Rook)
		ifTrue: [ to := self castle: aMove rook: captured ]
		ifFalse: [
			captured = 0 ifFalse: [
				halfmoveClock := 0.
				self loseCastlingWith: to ] ].
	board at: to put: king.
	isWhiteToMove
		ifTrue: [ whiteKing := to ]
		ifFalse: [ blackKing := to ].
	self loseCastling
]

{ #category : 'private - playing' }
ChPosition >> movePiece: piece with: aMove [

	| to kind captured |
	kind := piece bitAnd: 7.
	kind = King ifTrue: [ ^ self moveKing: piece with: aMove ].
	to := aMove to.
	captured := board at: to.
	board
		at: aMove from put: 0;
		at: to put: piece.
	captured = 0 ifFalse: [
		halfmoveClock := 0.
		(captured bitAnd: 7) = Rook ifTrue: [ self loseCastlingWith: to ] ].
	kind = Pawn ifTrue: [ ^ self finishPawnMove: aMove piece: piece ].
	kind = Rook ifTrue: [ self loseCastlingWith: aMove from ]
]

{ #category : 'accessing' }
ChPosition >> moves [
	"Answer the moves that lead to me from the first position I know."

	| moves position |
	moves := OrderedCollection new.
	position := self.
	[ position previous isNil ] whileFalse: [
		moves addFirst: position lastMove.
		position := position previous ].
	^ moves
]

{ #category : 'ends of the game' }
ChPosition >> outcome [
	"Answer how the game ended, or an outcome that is not over. A draw that a player must claim does not end the game: see `outcomeIfClaimed`."

	| hasMove |
	hasMove := self legalMoves isNotEmpty.
	(hasMove not and: [ self isCheck ]) ifTrue: [
		^ ChOutcome checkmateBy: (isWhiteToMove
				   ifTrue: [ #black ]
				   ifFalse: [ #white ]) ].
	self hasInsufficientMaterial ifTrue: [ ^ ChOutcome drawBy: #insufficientMaterial ].
	hasMove ifFalse: [ ^ ChOutcome drawBy: #stalemate ].
	halfmoveClock >= 150 ifTrue: [ ^ ChOutcome drawBy: #seventyFiveMoves ].
	self repetitions >= 5 ifTrue: [ ^ ChOutcome drawBy: #fivefoldRepetition ].
	^ ChOutcome ongoing
]

{ #category : 'ends of the game' }
ChPosition >> outcomeIfClaimed [
	"Answer the outcome when the side to move claims a draw as soon as the rules allow it."

	| outcome |
	outcome := self outcome.
	outcome isOver ifTrue: [ ^ outcome ].
	self canClaimFiftyMoves ifTrue: [ ^ ChOutcome drawBy: #fiftyMoves ].
	self canClaimThreefoldRepetition ifTrue: [ ^ ChOutcome drawBy: #threefoldRepetition ].
	^ outcome
]

{ #category : 'moves' }
ChPosition >> perft: depth [
	"Answer how many sequences of legal moves of this length start here. It is the usual test for a move generator."

	| moves |
	depth = 0 ifTrue: [ ^ 1 ].
	moves := self generateMoves.
	depth = 1 ifTrue: [ ^ moves size ].
	^ moves inject: 0 into: [ :sum :move | sum + ((self playUnchecked: move) perft: depth - 1) ]
]

{ #category : 'pieces' }
ChPosition >> pieceAt: square [
	"Answer the piece on a square, given as an integer, or nil."

	| code |
	code := board at: square.
	^ code = 0 ifFalse: [ ChPiece code: code ]
]

{ #category : 'pieces' }
ChPosition >> piecesDo: aBlock [
	"Evaluate the block with each piece and its square."

	board doWithIndex: [ :code :square | code = 0 ifFalse: [ aBlock value: (ChPiece code: code) value: square ] ]
]

{ #category : 'moves' }
ChPosition >> play: aMove [
	"Answer the position after the move. Signal ChIllegalMove when it is not legal. The null move passes the turn, unless the king is in check."

	self checkLegal: aMove.
	^ self playUnchecked: aMove
]

{ #category : 'private' }
ChPosition >> playAll: aString with: aBlock [

	| stream position start text |
	stream := aString readStream.
	position := self.
	[
	stream skipSeparators.
	stream atEnd ] whileFalse: [
		start := stream position.
		text := stream upToAnyOf: Character separators.
		position := [ aBlock value: position value: text ]
			            on: ChNotationError
			            do: [ :error | ChNotationError new signal: error problem column: start + error column ] ].
	^ position
]

{ #category : 'notations' }
ChPosition >> playAllSan: aString [
	"Answer the position after several moves, separated by spaces. The column of an error is its place in the whole text."

	^ self playAll: aString with: [ :position :text | position playSan: text ]
]

{ #category : 'notations' }
ChPosition >> playAllUci: aString [
	"Answer the position after several moves, separated by spaces. The column of an error is its place in the whole text."

	^ self playAll: aString with: [ :position :text | position playUci: text ]
]

{ #category : 'notations' }
ChPosition >> playSan: aString [

	^ self playUnchecked: (self moveFromSan: aString)
]

{ #category : 'notations' }
ChPosition >> playUci: aString [

	^ self playUnchecked: (self moveFromUci: aString)
]

{ #category : 'moves' }
ChPosition >> playUnchecked: aMove [
	"Answer the position after a move that is known to be legal."

	^ self shallowCopy advance: aMove from: self
]

{ #category : 'accessing' }
ChPosition >> previous [
	"Answer the position before the last move, or nil when no move was played."

	^ previous
]

{ #category : 'printing' }
ChPosition >> printOn: aStream [

	aStream << 'a ChPosition (' << self fen << ')'
]

{ #category : 'ends of the game' }
ChPosition >> repetitions [
	"Answer how often I occurred in my game, this time included."

	| count position |
	count := 1.
	position := self.
	halfmoveClock // 2 timesRepeat: [
		position := position previous ifNotNil: [ :before | before previous ].
		position ifNil: [ ^ count ].
		(self isRepetitionOf: position) ifTrue: [ count := count + 1 ] ].
	^ count
]

{ #category : 'notations' }
ChPosition >> sanOf: aMove [
	"Answer the move as people write it, such as 'Nf3'. Signal ChIllegalMove when it is not legal."

	self checkLegal: aMove.
	^ ChSanWriter sanOf: aMove in: self
]

{ #category : 'initialization' }
ChPosition >> setBoard: aByteArray isWhiteToMove: aBoolean castlingRooks: rookSquares enPassantSquare: square halfmoveClock: clock fullmoveNumber: number [

	board := aByteArray.
	isWhiteToMove := aBoolean.
	castlingRooks := rookSquares.
	enPassantSquare := square.
	halfmoveClock := clock.
	fullmoveNumber := number.
	whiteKing := board indexOf: White + King.
	blackKing := board indexOf: Black + King.
	isChess960 := self hasChess960Castling
]

{ #category : 'private' }
ChPosition >> setChess960 [

	isChess960 := true
]

{ #category : 'accessing' }
ChPosition >> sideToMove [
	"Answer #white or #black."

	^ isWhiteToMove
		  ifTrue: [ #white ]
		  ifFalse: [ #black ]
]

{ #category : 'notations' }
ChPosition >> uciOf: aMove [
	"Answer the move as engines write it, such as 'g1f3'. Castling is 'e1g1' in standard chess, and 'e1h1' in Chess960."

	^ (isChess960 not and: [ self isCastling: aMove ])
		  ifTrue: [ (ChMove fromSquare: aMove from toSquare: (self kingTargetOf: aMove)) uci ]
		  ifFalse: [ aMove uci ]
]

{ #category : 'accessing' }
ChPosition >> whiteKing [

	^ whiteKing
]
