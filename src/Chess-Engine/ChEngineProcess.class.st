"
I run the program of an engine on this computer, and talk to it through pipes that never block.

	(ChEngineProcess command: '/usr/games/stockfish' arguments: #(  ))
		open;
		send: 'uci';
		nextLines

I use OSSubprocess, which works on macOS and Linux. I remove the handler that it sets for the signal SIGCHLD, because this handler can block the VM. So `isAlive` can answer true for one more second after the program has ended.

`close` answers only when the program has ended. A program that does not end by itself is killed. The program also ends with the image: it is asked to when the image quits, and its input closes if the image crashes.

Internal representation: `session` is the run of the image in which I started the program. An image that was saved and starts again has no program any more. `partialLine` is the start of a line that has not come to its end yet.
"
Class {
	#name : 'ChEngineProcess',
	#superclass : 'ChEngineConnection',
	#instVars : [
		'command',
		'arguments',
		'process',
		'session',
		'partialLine'
	],
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}

{ #category : 'instance creation' }
ChEngineProcess class >> command: aString arguments: aCollection [
	"The command is a path, or the name of a program that the shell would find."

	^ self new setCommand: aString arguments: aCollection
]

{ #category : 'running' }
ChEngineProcess >> close [
	"The end of its input ends most programs, even when they do not listen to orders."

	self isCurrentSession ifFalse: [ ^ self ].
	self ignoreErrorsIn: [ process closeStdinStream ].
	(self waitForEnd: 2 seconds) ifFalse: [
			self ignoreErrorsIn: [ process sigkill ].
			self waitForEnd: 10 seconds ].
	self closeStreams
]

{ #category : 'private' }
ChEngineProcess >> closeStreams [

	self ignoreErrorsIn: [ process closeAndCleanStreams ]
]

{ #category : 'private' }
ChEngineProcess >> decode: aLine [
	"UCI names no encoding, and engines write UTF-8. A line that is no UTF-8 keeps one character for each byte."

	^ [ aLine asByteArray utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [ aLine ]
]

{ #category : 'private' }
ChEngineProcess >> failWith: aReason [

	ChEngineError signal: ('{1} does not start: {2}' format: {
			 command printString.
			 aReason })
]

{ #category : 'private' }
ChEngineProcess >> ignoreErrorsIn: aBlock [
	"A pipe signals an error when the program at its other end has ended. This is no error here: `isAlive` tells it."

	aBlock on: Error do: [ :error | error return ]
]

{ #category : 'testing' }
ChEngineProcess >> isAlive [

	^ self isCurrentSession and: [ process isRunning ]
]

{ #category : 'private' }
ChEngineProcess >> isCurrentSession [

	^ session == Smalltalk session
]

{ #category : 'private' }
ChEngineProcess >> lookForEnd [
	"Wake the process of OSSubprocess that looks for programs that have ended, as the signal SIGCHLD would do."

	OSSVMProcess vmProcess sigChldSemaphore signal
]

{ #category : 'talking' }
ChEngineProcess >> nextLines [
	"The end of a line can still be missing, and with it a part of a character. So only whole lines are decoded."

	| lines |
	self isCurrentSession ifFalse: [ ^ #(  ) ].
	lines := partialLine , process stdoutStream reader upToEnd splitOn: Character lf.
	partialLine := lines last.
	^ lines allButLast collect: [ :line | (self decode: line) trimRight ]
]

{ #category : 'running' }
ChEngineProcess >> open [

	OSPlatform current isWindows ifTrue: [ ChEngineError signal: 'OSSubprocess runs no programs on Windows' ].
	self removeSignalHandler.
	process := OSSUnixSubprocess new.
	process
		command: command;
		arguments: arguments;
		redirectStdin;
		redirectStdout;
		terminateOnShutdown.
	session := Smalltalk session.
	[ process run ]
		on: Error
		do: [ :error |
				self closeStreams.
				self failWith: error messageText ]
]

{ #category : 'accessing' }
ChEngineProcess >> pid [
	"Answer the number of the process of the program."

	^ process pid
]

{ #category : 'private' }
ChEngineProcess >> removeSignalHandler [
	"OSSubprocess asks the VM to handle SIGCHLD, the signal that tells that a program has ended. When it arrives while the VM reads its own events, the VM waits for a lock that it holds itself, and the whole image stops for ever (seen on Linux, in `aioInterruptPoll`). Without the signal, OSSubprocess still looks for ended programs once each second. Each new session of the image sets the handler again."

	OSSVMProcess vmProcess systemAccessor restoreSigChld
]

{ #category : 'talking' }
ChEngineProcess >> send: aLine [

	self ignoreErrorsIn: [
		process stdinStream
			nextPutAll: aLine utf8Encoded asString;
			nextPut: Character lf;
			flush ]
]

{ #category : 'initialization' }
ChEngineProcess >> setCommand: aString arguments: aCollection [

	command := aString.
	arguments := aCollection.
	partialLine := ''
]

{ #category : 'private' }
ChEngineProcess >> waitForEnd: aDuration [
	"Answer whether the program ended in time. Read what it still writes, because a full pipe would stop it."

	| end |
	end := DateAndTime now + aDuration.
	[ process isRunning ] whileTrue: [
			DateAndTime now > end ifTrue: [ ^ false ].
			process stdoutStream reader upToEnd.
			self lookForEnd.
			50 milliSeconds wait ].
	^ true
]
