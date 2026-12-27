"
I say what to load for chess.

	Metacello new
		baseline: 'Chess';
		repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
		load

My groups are:

- `Core`: the rules and the notations. It needs nothing but Pharo, and it is what `default` loads.
- `Conformance`: the comparison with published counts and with python-chess.
- `Tests`: the tests of `Core`.
- `all`: every group.
"
Class {
	#name : 'BaselineOfChess',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfChess',
	#package : 'BaselineOfChess'
}

{ #category : 'baselines' }
BaselineOfChess >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'Chess-Core';
			package: 'Chess-Conformance' with: [ spec requires: 'Chess-Core' ];
			package: 'Chess-Tests' with: [ spec requires: #( 'Chess-Core' 'Chess-Conformance' ) ].
		spec
			group: 'default' with: #( 'Core' );
			group: 'Core' with: #( 'Chess-Core' );
			group: 'Conformance' with: #( 'Chess-Conformance' );
			group: 'Tests' with: #( 'Chess-Tests' );
			group: 'all' with: #( 'Core' 'Conformance' 'Tests' ) ]
]
