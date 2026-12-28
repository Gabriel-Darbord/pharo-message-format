"
I am one line of `numberformattestspecification.txt` that reads a number. My settings come from the head of its suite and from the columns of the line: the locale, the pattern, the text in `parse`, and the answer in `output`.

ICU reads the beginning of a text and forgets the rest, and has a lenient mode that forgives much. Most of my reasons come from these two habits.
"
Class {
	#name : 'MFIcuParseCase',
	#superclass : 'MFReadingCase',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIcuParseCase class >> reasonSelectors [

	^ #( #hasNoExactNumber #hasMissingSetting #hasRest #hasOtherScript #hasSymbolOfRoot #hasTwoMeanings #hasFreeForm #hasOtherAnswerInIcu
	     #hasFreeGroups #hasFreeAffixes )
]

{ #category : 'accessing' }
MFIcuParseCase >> actual [

	^ self answerFor: self text
]

{ #category : 'private' }
MFIcuParseCase >> affixTextOf: parts [

	^ '' join: (parts collect: [ :each | each value ])
]

{ #category : 'accessing' }
MFIcuParseCase >> answerFor: aString [

	^ [
		  self isAmount
			  ifTrue: [
					  | amount |
					  amount := self format readAmount: aString.
					  self textOf: amount number currency: amount currency ]
			  ifFalse: [ self textOf: (self format read: aString) currency: '' ] ]
		  on: MFReadError
		  do: [ 'fail' ]
]

{ #category : 'accessing' }
MFIcuParseCase >> at: aName [

	^ settings at: aName ifAbsent: [ '' ]
]

{ #category : 'private' }
MFIcuParseCase >> beginningsOf: aString include: anAnswer [

	^ (1 to: aString size - 1) anySatisfy: [ :size | (self answerFor: (aString first: size)) = anAnswer ]
]

{ #category : 'accessing' }
MFIcuParseCase >> error [
	"The error for my text, or nil."

	^ [
		  self isAmount
			  ifTrue: [ self format readAmount: self text ]
			  ifFalse: [ self format read: self text ].
		  nil ]
		  on: MFReadError
		  do: [ :error | error ]
]

{ #category : 'accessing' }
MFIcuParseCase >> expected [
	"The answer of the file: the number and its currency, or the word that stands there in the place of a number. A number with a huge exponent also stays as it is."

	| output |
	output := self at: 'output'.
	^ (MFDecimal readFrom: (output copyWithout: $+)) ifNil: [ output ] ifNotNil: [ :decimal |
			  self textOf: decimal asNumber currency: (self isAmount
					   ifTrue: [ self at: 'outputCurrency' ]
					   ifFalse: [ '' ]) ]
]

{ #category : 'accessing' }
MFIcuParseCase >> format [

	^ format ifNil: [ format := self makeFormat ]
]

{ #category : 'testing' }
MFIcuParseCase >> has: aName [

	^ (self at: aName) = '1'
]

{ #category : 'reasons' }
MFIcuParseCase >> hasFreeAffixes [

	<reason: 'The lenient mode of ICU does not need the whole text that the pattern has around the number'>
	| bare |
	(self isLenient and: [ self actual = 'fail' ]) ifFalse: [ ^ false ].
	bare := self textWithoutGroups.
	^ #( 1 -1 ) anySatisfy: [ :sign |
			  | before number |
			  before := self withoutGroups: (self affixTextOf: (self format pattern prefixFor: (sign min: 0))).
			  number := (bare beginsWith: before)
				            ifTrue: [ bare allButFirst: before size ]
				            ifFalse: [ bare ].
			  (1 to: number size) anySatisfy: [ :size | (self plainAnswerFor: (number first: size) sign: sign) = self expected ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasFreeForm [

	<reason: 'The strict mode of ICU takes the sign, the currency and the spaces only where the pattern has them'>
	| digits |
	(self isLenient not and: [ self expected = 'fail' and: [ (self text includesAny: ',') not ] ]) ifFalse: [ ^ false ].
	digits := self text select: [ :each | each isDigit or: [ each = $. ] ].
	^ (self actual copyWithout: $-) = ((self isAmount
		    ifTrue: [ self textOf: (MFDecimal readFrom: digits) asNumber currency: (self at: 'outputCurrency') ]
		    ifFalse: [ self textOf: (MFDecimal readFrom: digits) asNumber currency: '' ]) copyWithout: $-)
]

{ #category : 'reasons' }
MFIcuParseCase >> hasFreeGroups [

	<reason: 'The lenient mode of ICU takes group signs and spaces at any place'>
	^ self isLenient and: [ self actual = 'fail' and: [ self beginningsOf: self textWithoutGroups include: self expected ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasMissingSetting [

	<reason:
	'The case has a setting that this library does not have: only integers, no exponent, a decimal sign exactly when the pattern has one, capital letters as different ones, or no group signs'>
	^ (self at: 'useGrouping') = '0' or: [
		  #( 'parseIntegerOnly' 'parseNoExponent' 'decimalPatternMatchRequired' 'parseCaseSensitive' ) anySatisfy: [ :each |
			  self has: each ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasNoExactNumber [

	<reason: 'The answer is infinity, no number, or has an exponent over the limit of 1000. This library reads exact numbers only'>
	^ self actual = 'fail' and: [ (#( 'NaN' 'Inf' '-Inf' ) includes: self expected) or: [ self error kind = #exponent ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasOtherAnswerInIcu [

	<reason: 'ICU itself has another answer than its file, which says so in the column breaks'>
	^ (self at: 'breaks') includesAll: 'CJP'
]

{ #category : 'reasons' }
MFIcuParseCase >> hasOtherScript [

	<reason: 'ICU takes the digits of all scripts. This library takes the ones of the language and 0 to 9'>
	| latin |
	latin := self text collect: [ :each |
			         (Unicode isDecimalDigit: each)
				         ifTrue: [ Character digitValue: each digitValue ]
				         ifFalse: [ each ] ].
	^ latin ~= self text and: [
		  self actual = 'fail' and: [ self beginningsOf: (self withoutGroups: latin) , 'x' include: self expected ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasRest [

	<reason: 'ICU reads the beginning of a text and forgets the rest. Here the whole text must be a number'>
	^ self actual = 'fail' and: [ self beginningsOf: self text include: self expected ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasSymbolOfRoot [

	<reason:
	'ICU does not always take the symbols of the root, such as US$ in English, or takes them in capital letters only. This library knows them as another form'>
	| text |
	text := self text asUppercase.
	^ (text includesSubstring: 'US$') and: [
		  self expected = 'fail' and: [ self actual = (self answerFor: (text copyReplaceAll: 'US$' with: 'USD')) ] ]
]

{ #category : 'reasons' }
MFIcuParseCase >> hasTwoMeanings [

	<reason: 'The symbol belongs to several currencies in this language, and ICU takes one of them'>
	^ self actual = 'fail' and: [ self isAmount and: [ self error kind = #ambiguous ] ]
]

{ #category : 'testing' }
MFIcuParseCase >> isAmount [

	^ settings includesKey: 'outputCurrency'
]

{ #category : 'testing' }
MFIcuParseCase >> isLenient [
	"The lenient mode is the default one."

	^ (self at: 'lenient') ~= '0'
]

{ #category : 'accessing' }
MFIcuParseCase >> localeName [

	^ ((settings at: 'locale' ifAbsent: [ 'en' ]) copyReplaceAll: '_' with: '-') asString
]

{ #category : 'accessing' }
MFIcuParseCase >> makeFormat [
	"Without a currency in the settings, ICU takes the one of the region: the dollar for English."

	| result hasCurrency |
	hasCurrency := (self pattern includes: (Character codePoint: 16rA4)) or: [ self isAmount ].
	result := (hasCurrency
		           ifTrue: [ MFCurrencyFormat ]
		           ifFalse: [ MFNumberFormat ]) pattern: self pattern locale: (MFLocaleData current localeNamed: self localeName).
	result scale: self scale.
	(hasCurrency and: [ self isAmount not ]) ifTrue: [ result currency: (settings at: 'currency' ifAbsent: [ 'USD' ]) ].
	(self at: 'useGrouping') = '0' ifTrue: [ result grouping: #never ].
	(self has: 'signAlwaysShown') ifTrue: [ result signDisplay: #always ].
	^ result
]

{ #category : 'accessing' }
MFIcuParseCase >> pattern [
	"With the texts around the number that the settings give on their own."

	| texts |
	texts := #( 'positivePrefix' 'positiveSuffix' 'negativePrefix' 'negativeSuffix' ) collect: [ :name |
		         self quoted: (self at: name) ].
	(texts allSatisfy: #isEmpty) ifTrue: [ ^ settings at: 'pattern' ifAbsent: [ '#,##0.###' ] ].
	^ (settings includesKey: 'pattern')
		  ifTrue: [
				  '{1};{2}#{3}' format: {
						  (self at: 'pattern').
						  (texts at: 3).
						  (texts at: 4) } ]
		  ifFalse: [ '{1}#{2};{3}#{4}' format: texts ]
]

{ #category : 'private' }
MFIcuParseCase >> plainAnswerFor: aString sign: anInteger [
	"What a format without a text around the number reads."

	^ [ self textOf: ((MFNumberFormat locale: self format locale) read: aString) * anInteger / self scale currency: '' ]
		  on: MFReadError
		  do: [ nil ]
]

{ #category : 'accessing' }
MFIcuParseCase >> quoted: aString [

	^ aString ifNotEmpty: [ '''' , aString , '''' ]
]

{ #category : 'accessing' }
MFIcuParseCase >> scale [

	^ (self pattern includes: $%)
		  ifTrue: [ 100 ]
		  ifFalse: [ 1 ]
]

{ #category : 'accessing' }
MFIcuParseCase >> settings [

	^ settings
]

{ #category : 'initialization' }
MFIcuParseCase >> settings: aDictionary [

	settings := aDictionary
]

{ #category : 'accessing' }
MFIcuParseCase >> text [

	^ settings at: 'parse'
]

{ #category : 'accessing' }
MFIcuParseCase >> textOf: aNumber currency: aString [

	^ '{1} {2}' format: {
			  aNumber printString.
			  aString }
]

{ #category : 'private' }
MFIcuParseCase >> textWithoutGroups [
	"With an x after it, so that its beginnings include all of it."

	^ (self withoutGroups: self text) , 'x'
]

{ #category : 'private' }
MFIcuParseCase >> withoutGroups: aString [

	^ (MFFoldedText from: aString) characters reject: [ :each | each = Character space or: [ each asString = self format groupSign ] ]
]
