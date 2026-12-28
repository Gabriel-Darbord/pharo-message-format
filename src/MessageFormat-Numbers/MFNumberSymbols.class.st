"
I know how a language writes numbers in one numbering system: the ten digits, the signs and the patterns. Where the language has nothing for the system, I use what it has for the digits 0 to 9.
"
Class {
	#name : 'MFNumberSymbols',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'system',
		'values',
		'digits'
	],
	#category : 'MessageFormat-Numbers-Patterns',
	#package : 'MessageFormat-Numbers',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFNumberSymbols class >> locale: aLocale system: aNameOrNil [
	"Without a name, the locale says which numbering system it uses. A system that does not write numbers digit by digit, such as the Roman one, is not known here, and the one of the locale takes its place."

	^ aLocale
		  at: {
				  #numberSymbols.
				  aNameOrNil }
		  ifAbsentPut: [
				  self new
					  setLocale: aLocale system: aNameOrNil;
					  yourself ]
]

{ #category : 'accessing' }
MFNumberSymbols >> at: aPath ifAbsent: aBlock [
	"A value of the numbers section, for a list of keys such as #(currency standard)."

	values do: [ :each |
			| value |
			value := aPath inject: each into: [ :parent :key | parent ifNotNil: [ parent at: key ifAbsent: [ nil ] ] ].
			value ifNotNil: [ ^ value ] ].
	^ aBlock value
]

{ #category : 'accessing' }
MFNumberSymbols >> compactPatternsAt: aPath [
	"The compact patterns of one width, or nil."

	| texts |
	texts := self at: aPath ifAbsent: [ ^ nil ].
	^ locale
		  at: {
				  #compactPatterns.
				  system.
				  aPath }
		  ifAbsentPut: [ MFCompactPatterns from: texts ]
]

{ #category : 'accessing' }
MFNumberSymbols >> digits [
	"The ten digits of my numbering system, from zero."

	^ digits
]

{ #category : 'writing' }
MFNumberSymbols >> digitsFor: aString [
	"The digits 0 to 9 in my numbering system."

	system = 'latn' ifTrue: [ ^ aString ].
	^ aString collect: [ :each | digits at: each digitValue + 1 ]
]

{ #category : 'accessing' }
MFNumberSymbols >> digitsFor: anInteger width: aSize [
	"The digits of an integer, with zeros in front up to the size, as clocks and dates need it."

	^ self digitsFor: (anInteger printPaddedWith: $0 to: aSize)
]

{ #category : 'testing' }
MFNumberSymbols >> isDigit: aCharacter [
	"Whether it is a digit of my numbering system, and Unicode calls it one: the numerals of Chinese are letters there. The digits of Unicode are ten characters in a row. The class Unicode of Pharo does not know the last ones."

	^ digits last codePoint - digits first codePoint = 9 and: [ digits includes: aCharacter ]
]

{ #category : 'accessing' }
MFNumberSymbols >> minimumGroupingDigits [
	"With 2, as in Spanish and Polish, 1234 has no group sign and 12 345 has one."

	^ (locale sectionAt: 'numbers') at: 'minimumGroupingDigits' ifAbsent: [ 1 ]
]

{ #category : 'accessing' }
MFNumberSymbols >> patternAt: aPath [
	"The pattern of the language, read once."

	^ self patternAt: aPath ifAbsent: [ MFError signal: ('There is no number pattern {1}' format: { aPath printString }) ]
]

{ #category : 'accessing' }
MFNumberSymbols >> patternAt: aPath ifAbsent: aBlock [

	| text |
	text := self at: aPath ifAbsent: [ ^ aBlock value ].
	^ locale
		  at: {
				  #numberPattern.
				  text }
		  ifAbsentPut: [ MFNumberPattern from: text ]
]

{ #category : 'accessing' }
MFNumberSymbols >> rangePattern [
	"The text with {0} and {1} in the places of the two numbers."

	^ self at: #( 'range' ) ifAbsent: [ '{0}-{1}' ]
]

{ #category : 'initialization' }
MFNumberSymbols >> setLocale: aLocale system: aNameOrNil [

	| section |
	locale := aLocale.
	section := locale sectionAt: 'numbers'.
	system := self systemFor: aNameOrNil in: section.
	digits := locale data digitsOf: system.
	values := {
		          (section at: system ifAbsent: [ Dictionary new ]).
		          (section at: 'latn') }
]

{ #category : 'accessing' }
MFNumberSymbols >> symbolAt: aName [

	^ self
		  at: {
				  'symbols'.
				  aName }
		  ifAbsent: [ '' ]
]

{ #category : 'accessing' }
MFNumberSymbols >> symbolAt: aName ifAbsent: aBlock [

	^ self
		  at: {
				  'symbols'.
				  aName }
		  ifAbsent: aBlock
]

{ #category : 'accessing' }
MFNumberSymbols >> system [
	"The name of the numbering system, such as `latn` or `arab`."

	^ system
]

{ #category : 'private' }
MFNumberSymbols >> systemFor: aNameOrNil in: aSection [
	"`native`, `traditio` and `finance` are names for another system, which depends on the language."

	| name others |
	name := aNameOrNil ifNil: [ locale id keywordAt: 'nu' ].
	name ifNil: [ ^ aSection at: 'system' ].
	others := aSection at: 'otherSystems' ifAbsent: [ Dictionary new ].
	name := (name beginsWith: 'traditio')
		        ifTrue: [ others at: 'traditional' ifAbsent: [ others at: 'native' ifAbsent: [ name ] ] ]
		        ifFalse: [ others at: name ifAbsent: [ name ] ].
	^ (locale data digitsOf: name) ifNil: [ aSection at: 'system' ] ifNotNil: [ name ]
]

{ #category : 'writing' }
MFNumberSymbols >> textFor: aKind [
	"The text of a sign in an affix."

	aKind = #perMilleSign ifTrue: [ ^ self symbolAt: 'perMille' ].
	^ self symbolAt: aKind
]
