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
	#classInstVars : [
		'sourceUrl'
	],
	#category : 'BaselineOfMessageFormat',
	#package : 'BaselineOfMessageFormat'
}

{ #category : 'accessing' }
BaselineOfMessageFormat class >> dataDirectory [
	"The directory `data` next to `src`, or nil when the packages do not come from a directory. Iceberg then knows the place."

	| directory |
	(sourceUrl isNotNil and: [ sourceUrl beginsWith: 'tonel://' ]) ifFalse: [ ^ nil ].
	directory := (sourceUrl allButFirst: 'tonel://' size) asFileReference parent / 'data'.
	^ directory exists ifTrue: [ directory ]
]

{ #category : 'accessing' }
BaselineOfMessageFormat class >> sourceUrl: aString [
	"Where the packages come from. The files of the data are next to them, and loading the packages does not load the files."

	sourceUrl := aString
]

{ #category : 'baselines' }
BaselineOfMessageFormat >> baseline: spec [

	<baseline>
	self class sourceUrl: (self packageRepositoryURLForSpec: spec).
	spec for: #common do: [
		spec postLoadDoIt: #loadDefaultLanguages.
		self unicodeSegmentation: spec.
		spec
			package: 'MessageFormat-Locales';
			package: 'MessageFormat-Numbers' with: [ spec requires: #( 'MessageFormat-Locales' ) ];
			package: 'MessageFormat-Dates' with: [ spec requires: #( 'MessageFormat-Numbers' ) ];
			package: 'MessageFormat-Core' with: [ spec requires: #( 'MessageFormat-Numbers' 'MessageFormat-Dates' 'UnicodeSegmentation' ) ];
			package: 'MessageFormat-Catalogs' with: [ spec requires: #( 'MessageFormat-Core' ) ];
			package: 'MessageFormat-Inspector' with: [ spec requires: #( 'MessageFormat-Catalogs' ) ];
			package: 'MessageFormat-DataBuilder' with: [ spec requires: #( 'MessageFormat-Locales' ) ];
			package: 'MessageFormat-Tests' with: [ spec requires: #( 'MessageFormat-Inspector' 'MessageFormat-DataBuilder' ) ];
			package: 'MessageFormat-Conformance' with: [ spec requires: #( 'MessageFormat-Tests' ) ].
		spec
			group: 'Core' with: #( 'MessageFormat-Locales' 'MessageFormat-Numbers' 'MessageFormat-Dates' 'MessageFormat-Core' 'MessageFormat-Catalogs' );
			group: 'UI' with: #( 'Core' 'MessageFormat-Inspector' );
			group: 'Tools' with: #( 'MessageFormat-DataBuilder' );
			group: 'Tests' with: #( 'UI' 'Tools' 'MessageFormat-Tests' 'MessageFormat-Conformance' );
			group: 'default' with: #( 'UI' );
			group: 'all' with: #( 'Tests' ) ]
]

{ #category : 'actions' }
BaselineOfMessageFormat >> loadDefaultLanguages [
	"Read the root and English, so that a message works right after the loading. The other languages are for the program to choose."

	| data |
	data := self class environment at: #MFLocaleData.
	data
		defaultDirectory: self class dataDirectory;
		current: nil;
		current
]

{ #category : 'baselines' }
BaselineOfMessageFormat >> unicodeSegmentation: spec [
	"It puts names and keys in the normal form C. Pinned to a commit: the project has no release yet."

	spec baseline: 'UnicodeSegmentation' with: [
		spec
			repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:17a861810000a7e0b3ff252dc3c63a12c82d96fb/src';
			loads: #( 'Normalization' ) ]
]
