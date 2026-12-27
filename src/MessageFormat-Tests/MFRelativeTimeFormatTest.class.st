"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFRelativeTimeFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testNegativeZeroIsPast [

	| format |
	format := MFRelativeTimeFormat locale: 'en'.
	self assert: (self textOf: (format partsFor: (MFDecimal readFrom: '-0') unit: 'day')) equals: '0 days ago'.
	self assert: (format format: 0 unit: 'day') equals: 'in 0 days'
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testNumberingSystem [

	| format |
	format := (MFRelativeTimeFormat locale: 'en')
		          numberingSystem: 'arab';
		          yourself.
	self assert: (format format: 3 unit: 'day') equals: (self unescaped: 'in \u0663 days')
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testNumbersThatAreNoDistance [

	{
		Float nan.
		Float infinity.
		Float infinity negated } do: [ :each |
			self
				should: [ (MFRelativeTimeFormat locale: 'en') format: each unit: 'day' ]
				raise: MFError
				whoseDescriptionIncludes: 'distance'
				description: each printString ]
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testParts [

	self assert: ((MFRelativeTimeFormat locale: 'en') partsFor: (MFDecimal from: -1.5) unit: 'hour') asArray equals: {
			(#integer -> '1').
			(#decimal -> '.').
			(#fraction -> '5').
			(#literal -> ' hours ago') }
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testPlural [

	| format |
	format := MFRelativeTimeFormat locale: 'pl'.
	self
		assert: (#( 1 2 5 1.5 ) collect: [ :each | format format: each unit: 'month' ])
		equals: (#( 'za 1 miesi\u0105c' 'za 2 miesi\u0105ce' 'za 5 miesi\u0119cy' 'za 1,5 miesi\u0105ca' ) collect: [ :each |
				 self unescaped: each ])
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testUnknownUnit [

	self
		should: [ (MFRelativeTimeFormat locale: 'en') format: 1 unit: 'parsec' ]
		raise: MFError
		whoseDescriptionIncludes: 'parsec'
		description: 'The error names the unit'
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testWidths [

	self
		assert: (#( 'long' 'short' 'narrow' ) collect: [ :each |
					 (MFRelativeTimeFormat locale: 'en')
						 width: each;
						 format: 2 unit: 'week' ])
		equals: #( 'in 2 weeks' 'in 2 wk.' 'in 2w' )
]

{ #category : 'tests' }
MFRelativeTimeFormatTest >> testWords [
	"Only for whole numbers, and only when the language has one: German has a word for the day after tomorrow, English has none."

	| format |
	format := (MFRelativeTimeFormat locale: 'en')
		          numeric: #auto;
		          yourself.
	self
		assert: (#( -2 -1 0 1 1.5 2 ) collect: [ :each | format format: each unit: 'day' ])
		equals: #( '2 days ago' 'yesterday' 'today' 'tomorrow' 'in 1.5 days' 'in 2 days' ).
	self
		assert: ((MFRelativeTimeFormat locale: 'de')
				 numeric: #auto;
				 format: 2 unit: 'day')
		equals: (self unescaped: '\u00FCbermorgen')
]

{ #category : 'private' }
MFRelativeTimeFormatTest >> textOf: parts [

	^ String streamContents: [ :stream | parts do: [ :each | stream nextPutAll: each value ] ]
]
