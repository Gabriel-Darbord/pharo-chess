"
I am signalled when an engine cannot be used: its program does not start, it ended, it did not answer in time, or it does not have what was asked.

	[ ChUciEngine start: 'no-such-program' ]
		on: ChEngineError
		do: [ :error | error messageText ]
"
Class {
	#name : 'ChEngineError',
	#superclass : 'ChError',
	#category : 'Chess-Engine',
	#package : 'Chess-Engine'
}
