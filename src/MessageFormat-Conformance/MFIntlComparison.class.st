"
I compare random cases with the answers of `Intl` in Node. The program `checks/intl-cases.mjs` writes the cases, and `docs/conformance.md` says how to run both.

Numbers and plurals go through a whole message, such as `{$v :number minimumFractionDigits=2}`. Dates go through MFDateFormat with a skeleton, because `Intl` can ask for more combinations of fields than a message.

Give me the data of the CLDR version that `Intl` has, or I find what changed between two versions.
"
Class {
	#name : 'MFIntlComparison',
	#superclass : 'Object',
	#instVars : [
		'data',
		'locales',
		'counts',
		'differences',
		'explained',
		'reasons'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFIntlComparison >> categoryFor: aCase [
	"A message whose variants write the name of the category."

	^ self
		  format: (String streamContents: [ :stream |
					   stream << '.input {$v ' << (self functionOf: aCase named: 'number') << '} .match $v'.
					   #( 'zero' 'one' 'two' 'few' 'many' ) do: [ :each | stream << ' ' << each << ' {{' << each << '}}' ].
					   stream << ' * {{other}}' ])
		  for: aCase
]

{ #category : 'comparing' }
MFIntlComparison >> compare: aCase [

	| text |
	counts add: (aCase at: 'kind').
	text := [ self textFor: aCase ]
		        on: Error
		        do: [ :error | error description ].
	text = (aCase at: 'text') ifTrue: [ ^ self ].
	aCase at: 'ours' put: text.
	(self explanationOf: aCase)
		ifNil: [ differences add: aCase ]
		ifNotNil: [ :reason | (explained at: reason ifAbsentPut: [ OrderedCollection new ]) add: aCase ]
]

{ #category : 'comparing' }
MFIntlComparison >> compareFile: aFileReference [

	aFileReference readStreamDo: [ :stream | [ stream atEnd ] whileFalse: [ self compare: (STONJSON fromString: stream nextLine) ] ]
]

{ #category : 'accessing' }
MFIntlComparison >> counts [
	"How many cases of each kind were compared, a Bag."

	^ counts
]

{ #category : 'accessing' }
MFIntlComparison >> data: aLocaleData [
	"The data to write with, of the same version of CLDR as Intl."

	data := aLocaleData
]

{ #category : 'comparing' }
MFIntlComparison >> dateTextFor: aCase [

	^ (MFDateFormat locale: (self localeOf: aCase) skeleton: ((aCase at: 'options') at: 'skeleton')) textFor: (self momentOf: aCase)
]

{ #category : 'accessing' }
MFIntlComparison >> differences [
	"The cases with another answer. My answer is at the key `ours`."

	^ differences
]

{ #category : 'private' }
MFIntlComparison >> digitsIn: aString [

	^ aString select: [ :each | each isDigit ]
]

{ #category : 'accessing' }
MFIntlComparison >> explained [
	"The cases with another answer whose reason is known, by the reason."

	^ explained
]

{ #category : 'explaining' }
MFIntlComparison >> explanationOf: aCase [
	"The reason why Intl answers something else, or nil. Each method with the pragma `reason:kinds:` knows one."

	reasons do: [ :pragma |
		((pragma argumentAt: 2) includes: (aCase at: 'kind')) ifTrue: [
			(self perform: pragma methodSelector with: aCase) ifTrue: [ ^ pragma argumentAt: 1 ] ] ].
	^ nil
]

{ #category : 'private' }
MFIntlComparison >> format: aString for: aCase [

	| message result |
	message := MessageFormat locale: (self localeOf: aCase) source: aString.
	message isolatesDirections: false.
	result := message resultFor: (Dictionary with: 'v' -> (aCase at: 'value')).
	result errors ifNotEmpty: [ :errors | ^ errors first description ].
	^ result text
]

{ #category : 'private' }
MFIntlComparison >> functionOf: aCase named: aName [

	^ String streamContents: [ :stream |
			  stream << ':' << aName.
			  (aCase at: 'options') keysAndValuesDo: [ :name :value | stream << ' ' << name << '=' << value asString ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasDefaultDigits: aCase [
	"JavaScript then takes from 1 to 21 significant digits and no digits of a fraction as if they were asked for."

	<reason: 'JavaScript drops the rounding of compact forms when roundingPriority stands alone' kinds: #( 'number' )>
	| options |
	options := aCase at: 'options'.
	^ (options at: 'pharo:notation' ifAbsent: [ nil ]) = 'compact' and: [
		  (options includesKey: 'roundingPriority') and: [
			  options keys noneSatisfy: [ :each | (each endsWith: 'Digits') and: [ each ~= 'minimumIntegerDigits' ] ] ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasEuropeanEnglish: aCase [
	"CLDR gives the euro a pattern of its own in the English of Europe. ICU adds signs of its own to it, and takes both for other currencies too when the euro is the currency of the region."

	<reason: 'ICU keeps the signs of en-150 with the pattern of the euro' kinds: #( 'currency' )>
	| locale |
	locale := self localeOf: aCase.
	^ locale id language = 'en' and: [
		  (((locale sectionAt: 'currencies') at: 'EUR' ifAbsent: [ ^ false ]) includesKey: 'pattern') and: [
			  (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasLargeNumber: aCase [

	<reason: 'ICU chooses the plural of a number over 2^53 from a Float' kinds: #( 'unit' 'currency' )>
	^ (aCase at: 'value') asNumber abs > (2 raisedTo: 53) and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasLatinNames: aCase [

	<reason: 'ICU takes the names of sr-Cyrl-ME from sr-Latn-ME' kinds: #( 'unit' 'currency' 'date' )>
	^ (aCase at: 'locale') = 'sr-Cyrl-ME' and: [ (self digitsIn: (self simplified: (aCase at: 'ours'))) = (self digitsIn: (self simplified: (aCase at: 'text'))) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasNoLongForm: aCase [

	<reason: 'The files of ICU lack the long compact forms that a language gets from the root' kinds: #( 'number' )>
	^ (#( 'ast' 'ps' 'wo' ) includes: (self localeOf: aCase) id language) and: [
		  ((aCase at: 'options') at: 'pharo:compactDisplay' ifAbsent: [ nil ]) = 'long' ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOldZoneName: aCase [
	"A language can write the long name where the short one is asked for, as Greek does."

	<reason: 'ICU has no zone names before 1970' kinds: #( 'date' )>
	^ (self hasPlainSpaces: aCase) not and: [
		  #( true false ) anySatisfy: [ :isLong | (self simplified: (self textWithOldZoneFor: aCase isLong: isLong)) = (self simplified: (aCase at: 'text')) ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherHourLength: aCase [

	<reason: 'V8 gives the hour the length of its option, not the one of the language' kinds: #( 'date' )>
	^ (((aCase at: 'options') at: 'skeleton') includesAnyOf: 'hHj') and: [
		  (self hasPlainSpaces: aCase) not and: [ (self simplified: (aCase at: 'ours')) = (self simplified: (aCase at: 'text')) ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherJoin: aCase [

	<reason: 'The files of ICU for fr-ML lack the pattern that joins a date and a time' kinds: #( 'date' )>
	| skeleton |
	(aCase at: 'locale') = 'fr-ML' ifFalse: [ ^ false ].
	skeleton := (aCase at: 'options') at: 'skeleton'.
	^ (self simplified: ((self textWithOldZoneFor: aCase isLong: (skeleton endsWith: 'zzzz')) copyWithout: $,))
	  = (self simplified: ((aCase at: 'text') copyWithout: $,))
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherMidnight: aCase [

	<reason: 'JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese' kinds: #( 'date' )>
	^ (self localeOf: aCase) id language = 'ja' and: [
		  (((aCase at: 'options') at: 'skeleton') includes: $h) and: [
			  (aCase at: 'text') = ((aCase at: 'ours') copyReplaceAll: '0:' with: '12:') ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherNameOrder: aCase [

	<reason: 'ICU always writes the name of a currency after the amount in Burmese' kinds: #( 'currency' )>
	^ (self localeOf: aCase) id language = 'my' and: [
		  (self isCurrencyName: aCase) and: [ (aCase at: 'ours') sorted = (aCase at: 'text') sorted ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPercentPattern: aCase [

	<reason: 'ICU writes the unit percent as :percent does, not with the pattern of the unit' kinds: #( 'unit' )>
	^ ((aCase at: 'options') at: 'unit') = 'percent' and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPlainSpaces: aCase [

	<reason: 'V8 writes a plain space in the place of U+202F' kinds: #( 'date' )>
	^ (self plainSpacesIn: (aCase at: 'ours')) = (self plainSpacesIn: (aCase at: 'text'))
]

{ #category : 'explaining' }
MFIntlComparison >> hasRulesOfLanguage: aCase [
	"The parent of pt-AO is pt-PT and the one of hi-Latn is en-IN."

	<reason: 'ICU searches plural rules by cutting the name, not by the parents of CLDR' kinds: #( 'cardinal' 'ordinal' 'unit' 'currency' 'number' )>
	| locale |
	locale := self localeOf: aCase.
	(locale parentNames anySatisfy: [ :each |
		 each = 'pt-PT' or: [ each ~= 'root' and: [ (each copyUpTo: $-) ~= locale id language ] ] ]) ifFalse: [ ^ false ].
	^ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text'))
]

{ #category : 'explaining' }
MFIntlComparison >> hasSignsOfRegion: aCase [
	"The escudo of Cape Verde has the dollar sign as its decimal sign."

	<reason: 'ICU writes all currencies with the signs of the currency of the region' kinds: #( 'currency' )>
	^ (aCase at: 'locale') = 'pt-CV' and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasSymbolBesideName: aCase [

	<reason: 'ICU writes the symbol beside the name when the currency has a pattern of its own' kinds: #( 'currency' )>
	| currency |
	currency := ((self localeOf: aCase) sectionAt: 'currencies') at: ((aCase at: 'options') at: 'currency') ifAbsent: [ ^ false ].
	^ (self isCurrencyName: aCase) and: [
		  (currency includesKey: 'pattern') and: [
			  ((aCase at: 'text') copyReplaceAll: (currency at: 'symbol' ifAbsent: [ '' ]) with: '') = (aCase at: 'ours') ] ]
]

{ #category : 'initialization' }
MFIntlComparison >> initialize [

	super initialize.
	locales := Dictionary new.
	counts := Bag new.
	differences := OrderedCollection new.
	explained := Dictionary new.
	reasons := (Pragma allNamed: #reason:kinds: in: self class) sorted: [ :a :b | a methodSelector <= b methodSelector ]
]

{ #category : 'private' }
MFIntlComparison >> isCurrencyName: aCase [

	^ ((aCase at: 'options') at: 'currencyDisplay' ifAbsent: [ nil ]) = 'name'
]

{ #category : 'explaining' }
MFIntlComparison >> isZero: aCharacter [

	^ aCharacter isDigit and: [ (Unicode digitValueOf: aCharacter) = 0 ]
]

{ #category : 'private' }
MFIntlComparison >> localeOf: aCase [

	^ locales at: (aCase at: 'locale') ifAbsentPut: [ data localeNamed: (aCase at: 'locale') ]
]

{ #category : 'private' }
MFIntlComparison >> momentOf: aCase [

	^ (MFMoment readFrom: (aCase at: 'value')) inZone: (MFTimeZone named: ((aCase at: 'options') at: 'timeZone'))
]

{ #category : 'explaining' }
MFIntlComparison >> plainSpacesIn: aString [

	^ aString copyReplaceAll: (Character codePoint: 16r202F) asString with: ' '
]

{ #category : 'private' }
MFIntlComparison >> simplified: aString [
	"Plain spaces, and no zero before another digit at the start of a number."

	| previous |
	previous := Character space.
	^ String streamContents: [ :stream |
		  | text |
		  text := self plainSpacesIn: aString.
		  text withIndexDo: [ :each :index |
			  ((self isZero: each) and: [ previous isDigit not and: [ index < text size and: [ (text at: index + 1) isDigit ] ] ]) ifFalse: [ stream nextPut: each ].
			  previous := each ] ]
]

{ #category : 'private' }
MFIntlComparison >> textFor: aCase [

	| kind |
	kind := aCase at: 'kind'.
	kind = 'date' ifTrue: [ ^ self dateTextFor: aCase ].
	^ (#( 'cardinal' 'ordinal' ) includes: kind)
		  ifTrue: [ self categoryFor: aCase ]
		  ifFalse: [ self format: '{$v ' , (self functionOf: aCase named: kind) , '}' for: aCase ]
]

{ #category : 'private' }
MFIntlComparison >> textWithOldZoneFor: aCase isLong: aBoolean [
	"My text, before 1970 with the distance from UTC in the place of the name of the zone."

	| moment names |
	((aCase at: 'value') < '1970' and: [ ((aCase at: 'options') at: 'skeleton') includes: $z ]) ifFalse: [ ^ aCase at: 'ours' ].
	moment := self momentOf: aCase.
	names := MFZoneNames for: (self localeOf: aCase).
	^ (aCase at: 'ours')
		  copyReplaceAll: (names nameFor: moment isLong: aBoolean)
		  with: (names offsetTextFor: moment offset isLong: aBoolean)
]
