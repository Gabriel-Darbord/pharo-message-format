"
I say which packages of MessageFormat to load, and in which order.

- `Core` formats messages, numbers and dates, and reads catalogues of messages.
- `UI` adds the panes of the inspector.
- `Tests` adds the tests, `Tools` the code that makes the data from a release of CLDR.
- `default` is `Core` and `UI`; `all` is everything.
"
Class {
	#name : 'BaselineOfMessageFormat',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMessageFormat',
	#package : 'BaselineOfMessageFormat'
}

{ #category : 'baselines' }
BaselineOfMessageFormat >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'MessageFormat-Locales';
			package: 'MessageFormat-Core' with: [ spec requires: #( 'MessageFormat-Locales' ) ];
			package: 'MessageFormat-Tests' with: [ spec requires: #( 'MessageFormat-Core' ) ].
		spec
			group: 'Core' with: #( 'MessageFormat-Locales' 'MessageFormat-Core' );
			group: 'Tests' with: #( 'Core' 'MessageFormat-Tests' );
			group: 'default' with: #( 'Core' );
			group: 'all' with: #( 'Tests' ) ]
]
