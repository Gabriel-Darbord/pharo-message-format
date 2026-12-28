"
I test the class that my name starts with. The packages for conformance compare much more with ICU.
"
Class {
	#name : 'MFNumberFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'running' }
MFNumberFormatTest >> assert: aBlock writes: expected [
	"The pairs are a language and the text of 1234567.891."

	expected pairsDo: [ :name :text |
			self
				assert: name -> (aBlock value: (MFNumberFormat locale: name))
				equals: name -> (text copyReplaceAll: '_' with: Character nbsp asString) ]
]

{ #category : 'tests' }
MFNumberFormatTest >> testCompact [

	self
		assert: [ :format | (format compact: 'long') format: 1234567.891 ]
		writes: #( 'en' '1.2 million' 'fr' '1,2 million' 'de' '1,2 Millionen' 'ja' '123万' 'hi' '12 लाख' ).
	self assert: [ :format | (format compact: 'short') format: 999999 ] writes: #( 'en' '1M' 'fr' '1_M' )
]

{ #category : 'tests' }
MFNumberFormatTest >> testCompactWordForOneNumber [

	self assert: [ :format | (format compact: 'long') format: 1000 ] writes: #( 'fr' 'mille' 'en' '1 thousand' )
]

{ #category : 'tests' }
MFNumberFormatTest >> testExactNumbers [

	| format |
	format := (MFNumberFormat locale: 'en')
		          maximumFractionDigits: 20;
		          yourself.
	self assert: (format format: 12345678901234567890123) equals: '12,345,678,901,234,567,890,123'.
	self assert: (format format: 0.1s2 + 0.2s2) equals: '0.3'.
	self assert: (format format: 1 / 3) equals: '0.33333333333333333333'.
	self assert: (format format: 0.1) equals: '0.1'
]

{ #category : 'tests' }
MFNumberFormatTest >> testGrouping [

	| texts |
	texts := #( #auto #always #min2 #never ) collect: [ :each | ((MFNumberFormat locale: 'es') grouping: each) format: 1234 ].
	self assert: texts equals: #( '1234' '1.234' '1234' '1234' ).
	texts := #( #auto #always #min2 #never ) collect: [ :each | ((MFNumberFormat locale: 'en') grouping: each) format: 1234 ].
	self assert: texts equals: #( '1,234' '1,234' '1234' '1234' )
]

{ #category : 'tests' }
MFNumberFormatTest >> testGroupingWithoutGroupsInThePattern [
	"The pattern of a percentage is `0%` in Sindhi with the letters of Hindi and the digits of Persian. Groups that are always asked for have three digits then."

	| texts |
	texts := #( #auto #always #min2 #never ) collect: [ :each |
		         ((MFPercentFormat locale: 'sd-Deva-u-nu-arabext') grouping: each) format: 12345 ].
	self
		assert: texts
		equals: ({ '\u06F1\u06F2\u06F3\u06F4\u06F5\u06F0\u06F0\u066A'. '\u06F1\u066C\u06F2\u06F3\u06F4\u066C\u06F5\u06F0\u06F0\u066A'.
			 '\u06F1\u06F2\u06F3\u06F4\u06F5\u06F0\u06F0\u066A'. '\u06F1\u06F2\u06F3\u06F4\u06F5\u06F0\u06F0\u066A' } collect: [ :each |
				 self unescaped: each ])
]

{ #category : 'tests' }
MFNumberFormatTest >> testIntegerDigits [

	| format |
	format := (MFNumberFormat locale: 'en')
		          minimumIntegerDigits: 2;
		          maximumIntegerDigits: 2;
		          yourself.
	self assert: (format format: 2026) equals: '26'.
	self assert: (format format: 7) equals: '07'
]

{ #category : 'tests' }
MFNumberFormatTest >> testLanguages [

	self assert: [ :format | format format: 1234567.891 ] writes: {
			'en'.
			'1,234,567.891'.
			'de'.
			'1.234.567,891'.
			'fr'.
			('1 234 567,891' copyReplaceAll: ' ' with: (Character value: 16r202F) asString).
			'hi'.
			'12,34,567.891'.
			'de-CH'.
			'1''234''567.891'.
			'ar-EG'.
			'١٬٢٣٤٬٥٦٧٫٨٩١' }
]

{ #category : 'tests' }
MFNumberFormatTest >> testNumberingSystemOfTheName [

	self assert: ((MFNumberFormat locale: 'en-u-nu-deva') format: 123) equals: '१२३'.
	self assert: ((MFNumberFormat locale: 'hi-u-nu-native') format: 123) equals: '१२३'.
	self assert: ((MFNumberFormat locale: 'en-u-nu-unknown') format: 123) equals: '123'
]

{ #category : 'tests' }
MFNumberFormatTest >> testParts [

	| formatted |
	formatted := (MFNumberFormat locale: 'en') formatDecimal: (MFDecimal from: -1234.5).
	self assert: formatted parts asArray equals: {
			(#minusSign -> '-').
			(#integer -> '1').
			(#group -> ',').
			(#integer -> '234').
			(#decimal -> '.').
			(#fraction -> '5') }
]

{ #category : 'tests' }
MFNumberFormatTest >> testPercent [

	self assert: ((MFPercentFormat locale: 'en') format: 0.256) equals: '26%'.
	self assert: ((MFPercentFormat locale: 'fr') format: 1 / 4) equals: '25 %'.
	self assert: (((MFPercentFormat locale: 'en') compact: 'short') format: 12.5) equals: '1.3K%'.
	self assert: (((MFPercentFormat locale: 'en') compact: 'short') format: 0.4) equals: '40%'.
	self assert: (((MFPercentFormat locale: 'sw') compact: 'short') format: 0.4) equals: 'asilimia 40'
]

{ #category : 'tests' }
MFNumberFormatTest >> testScientific [

	| format |
	format := (MFNumberFormat locale: 'en') notation: MFScientificNotation new.
	self assert: (format format: 1234567) equals: '1.235E6'.
	self assert: (format format: 0.00012) equals: '1.2E-4'.
	self assert: (format format: 9999.9) equals: '1E4'.
	format := (MFNumberFormat locale: 'en') notation: (MFScientificNotation new interval: 3).
	self assert: (format format: 12345) equals: '12.345E3'
]

{ #category : 'tests' }
MFNumberFormatTest >> testSigns [

	#( #auto #( '-1' '-0' '0' '1' ) #always #( '-1' '-0' '+0' '+1' ) #never #( '1' '0' '0' '1' ) #exceptZero #( '-1' '0' '0' '+1' )
	   #negative #( '-1' '0' '0' '1' ) ) pairsDo: [ :display :expected |
			| format |
			format := (MFNumberFormat locale: 'en')
				          maximumFractionDigits: 0;
				          signDisplay: display;
				          yourself.
			self assert: display -> (#( -1 -0.1 0 1 ) collect: [ :each | format format: each ]) equals: display -> expected ]
]

{ #category : 'tests' }
MFNumberFormatTest >> testSignsOfOtherDigits [
	"Arabic and Persian digits have their own signs in every language. The percent sign and the minus have a mark of the direction beside them."

	| mark both |
	mark := (Character codePoint: 16r061C) asString.
	both := (Character codePoint: 16r200E) asString.
	self assert: ((MFNumberFormat locale: 'en-u-nu-arab') format: 1234.5) equals: '١٬٢٣٤٫٥'.
	self assert: ((MFNumberFormat locale: 'en-u-nu-arab') format: -5) equals: mark , '-٥'.
	self assert: ((MFPercentFormat locale: 'en-u-nu-arab') format: 0.5) equals: '٥٠٪' , mark.
	self assert: (((MFCurrencyFormat locale: 'en-u-nu-arab') currency: 'EUR') format: -5) equals: mark , '-٥٫٠٠' , Character nbsp asString , '€'.
	self assert: ((MFNumberFormat locale: 'ja-u-nu-arabext') format: -1234.5) equals: both , '-' , both , '۱٬۲۳۴٫۵'.
	self assert: ((MFPercentFormat locale: 'ja-u-nu-arabext') format: 0.5) equals: '۵۰٪'.
	self
		assert: ((MFNumberFormat locale: 'en-u-nu-arabext')
				 notation: MFScientificNotation new;
				 format: 1234.5)
		equals: '۱٫۲۳۵×۱۰^۳'
]

{ #category : 'tests' }
MFNumberFormatTest >> testSpecialNumbers [

	self assert: ((MFNumberFormat locale: 'en') format: Float nan) equals: 'NaN'.
	self assert: ((MFNumberFormat locale: 'en') format: Float infinity negated) equals: '-∞'.
	self assert: (((MFNumberFormat locale: 'en') compact: 'short') format: Float infinity) equals: '∞'
]
