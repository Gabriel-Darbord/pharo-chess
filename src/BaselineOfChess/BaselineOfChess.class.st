"
I say what to load for chess.

	Metacello new
		baseline: 'Chess';
		repository: 'github://Gabriel-Darbord/pharo-chess:main/src';
		load

My groups are:

- `Core`: the rules and the notations. It needs nothing but Pharo, and it is what `default` loads.
- `Engine`: the client for UCI engines. It loads OSSubprocess, which runs programs on macOS and Linux.
- `Opponent`: an opponent that plays in Pharo alone, at several levels.
- `Conformance`: the comparison with published counts and with python-chess, and matches between two players.
- `Tests`: the tests of `Core` and `Conformance`.
- `EngineTests`: the tests of `Engine`.
- `OpponentTests`: the tests of `Opponent`.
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
		self osSubprocess: spec.
		self bloc: spec.
		spec
			package: 'Chess-Core';
			package: 'Chess-Engine' with: [ spec requires: #( 'Chess-Core' 'OSSubprocess' ) ];
			package: 'Chess-Opponent' with: [ spec requires: 'Chess-Core' ];
			package: 'Chess-Board' with: [ spec requires: #( 'Chess-Core' 'Bloc' ) ];
			package: 'Chess-Conformance' with: [ spec requires: 'Chess-Core' ];
			package: 'Chess-Tests' with: [ spec requires: #( 'Chess-Core' 'Chess-Conformance' ) ];
			package: 'Chess-Engine-Tests' with: [ spec requires: 'Chess-Engine' ];
			package: 'Chess-Opponent-Tests' with: [ spec requires: #( 'Chess-Opponent' 'Chess-Conformance' ) ];
			package: 'Chess-Board-Tests' with: [ spec requires: #( 'Chess-Board' 'BlocForTests' ) ].
		spec
			group: 'default' with: #( 'Core' );
			group: 'Core' with: #( 'Chess-Core' );
			group: 'Engine' with: #( 'Chess-Engine' );
			group: 'Opponent' with: #( 'Chess-Opponent' );
			group: 'Board' with: #( 'Chess-Board' );
			group: 'Conformance' with: #( 'Chess-Conformance' );
			group: 'Tests' with: #( 'Chess-Tests' );
			group: 'EngineTests' with: #( 'Chess-Engine-Tests' );
			group: 'OpponentTests' with: #( 'Chess-Opponent-Tests' );
			group: 'BoardTests' with: #( 'Chess-Board-Tests' );
			group: 'all' with: #( 'Core' 'Engine' 'Opponent' 'Board' 'Conformance' 'Tests' 'EngineTests' 'OpponentTests' 'BoardTests' ) ]
]

{ #category : 'external projects' }
BaselineOfChess >> bloc: spec [
	"Bloc has no groups, and as a whole it brings demos, tests and an XML parser. The packages here are those that show a board in a window."

	spec
		baseline: 'Bloc' with: [
			spec
				repository: 'github://pharo-graphics/Bloc:v3.2.0/src';
				loads: #( 'Bloc-Alexandrie' 'Bloc-Layout' 'Bloc-Spec2' 'BlocHost-OSWindow-SDL2' ) ];
		project: 'BlocForTests' copyFrom: 'Bloc' with: [ spec loads: #( 'Bloc-Simulation' ) ]
]

{ #category : 'external projects' }
BaselineOfChess >> osSubprocess: spec [
	"The last release, v2.0.1, does not run a program on Pharo 14. This commit does."

	spec
		baseline: 'OSSubprocess'
		with: [
			spec
				repository: 'github://pharo-contributions/OSSubprocess:f5f72f8b69a23da47bdd49f884073c75f92c698c/repository';
				loads: #( 'Core' ) ]
]
