"
I am the superclass of the errors that this library signals, so that one handler can take them all:

	[ ChPosition fromFen: aString ]
		on: ChError
		do: [ :error | error messageText ]
"
Class {
	#name : 'ChError',
	#superclass : 'Error',
	#category : 'Chess-Core-Errors',
	#package : 'Chess-Core',
	#tag : 'Errors'
}
