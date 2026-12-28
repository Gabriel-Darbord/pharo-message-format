"
I am one line that `checks/ReadingCases.java` wrote: a random text, right or wrong, with three readings of ICU4J.

- `strict` is the one that this library must agree with. ICU must have read the whole text.
- `lenient` forgives a wrong place of the sign or the currency, and wrong groups of digits too.
- `digits` is the strict reading of the part from the first to the last digit, so it says whether the groups are right.
"
Class {
	#name : 'MFRandomReadingCase',
	#superclass : 'MFReadingCase',
	#instVars : [
		'actual'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFRandomReadingCase class >> reasonSelectors [

	^ #( #hasFreePlace #hasOwnName #hasShorterName #hasSignsOfRegion #hasOtherRupee #hasSharedSymbol #hasBracketsInPattern
	     #hasTwoSystems #hasOtherGroupSign #hasZeroBeforeGroup #hasLargeExponent #hasExponentAfterSign #hasTwoSpaces #hasLatinExponent
	     #hasSignsOfAsciiDigits )
]

{ #category : 'accessing' }
MFRandomReadingCase >> actual [
	"The number and its currency, or the error."

	^ actual ifNil: [ actual := self answerFor: self text in: format ]
]

{ #category : 'testing' }
MFRandomReadingCase >> agrees [

	^ self isRead
		  ifTrue: [ self actual = self expected ]
		  ifFalse: [ self expected isNil ]
]

{ #category : 'private' }
MFRandomReadingCase >> answerFor: aString in: aFormat [

	^ [
		  self isAmount
			  ifTrue: [
					  | amount |
					  amount := aFormat readAmount: aString.
					  {
						  amount number.
						  amount currency } ]
			  ifFalse: [
					  {
						  (aFormat read: aString).
						  nil } ] ]
		  on: MFReadError
		  do: [ :error | error ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> currencies [
	"What the language says about each currency."

	^ format locale sectionAt: 'currencies'
]

{ #category : 'testing' }
MFRandomReadingCase >> endsWithNumber: aString [
	"Whether there are digits before an exponent, and not the name of a currency. Their groups must be the ones that this library writes, because a wrong group is no habit of ICU."

	| decimals groups number integer sizes written |
	decimals := self signsFor: [ :each | each decimalSign ].
	groups := self signsFor: [ :each | each groupSign ].
	number := aString allButFirst:
		          (aString findLast: [ :each | (Unicode isDecimalDigit: each) not and: [ (decimals , groups includes: each) not ] ]).
	integer := number first: (number detectIndex: [ :each | decimals includes: each ] ifNone: [ number size + 1 ]) - 1.
	sizes := self sizesOfGroupsIn: integer.
	sizes size < 2 ifTrue: [ ^ number anySatisfy: [ :each | Unicode isDecimalDigit: each ] ].
	written := (MFNumberFormat locale: format locale)
		           grouping: #always;
		           format: (10 raisedTo: sizes sum - 1).
	^ sizes = (self sizesOfGroupsIn: written)
]

{ #category : 'accessing' }
MFRandomReadingCase >> expected [
	"What the strict mode reads, or nil."

	^ self readingAt: 'strict'
]

{ #category : 'private' }
MFRandomReadingCase >> formatFor: aLocale [

	| result |
	self isAmount ifTrue: [ ^ MFCurrencyFormat locale: aLocale ].
	self kind = 'percent' ifTrue: [ ^ MFPercentFormat locale: aLocale ].
	result := MFNumberFormat locale: aLocale.
	self kind = 'scientific' ifTrue: [ result notation: MFScientificNotation new ].
	^ result
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasBracketsInPattern [

	<reason:
	'The pattern for scientific numbers has brackets in some languages of India, as [#E0]. ICU4J writes them and reads them. This library writes none, as Intl.NumberFormat, and so reads none'>
	^ self kind = 'scientific' and: [
			  self isOnlyIcus and: [
					  (self text includesAny: '[]') and: [
						  (self answerFor: (self textWithOwnDigits reject: [ :each | '[]' includes: each ]) in: format) = self expected ] ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasExponentAfterSign [

	<reason: 'ICU reads an exponent after the currency or the percent sign, as in 37 JPYe2'>
	| index answer |
	self isOnlyIcus ifFalse: [ ^ false ].
	index := self text findLast: [ :each | 'eE' includes: each ].
	index > 0 ifFalse: [ ^ false ].
	answer := self answerFor: (self text first: index - 1) in: format.
	^ answer isArray and: [
		  (MFDecimal readFrom: '1' , (self text allButFirst: index - 1)) asNumber * answer first = self expected first ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasFreePlace [

	<reason:
	'The strict mode of ICU takes a sign, a currency and a space only where the pattern has them. Its lenient mode reads the same as this library, and the digits alone are right for the strict mode'>
	^ self isOnlyOurs and: [ (self readingAt: 'lenient') = self actual ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasLargeExponent [

	<reason: 'This library reads no exponent over 1000, because the exact number would fill the memory'>
	^ self isOnlyIcus and: [ self actual kind = #exponent ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasLatinExponent [

	<reason:
	'Where the language has its own sign for the exponent, ICU does not take an E, nor the 10 of the sign in the digits 0 to 9'>
	| own text |
	(self isRead and: [ self expected isNil ]) ifFalse: [ ^ false ].
	own := self signAt: 'exponential'.
	(#( 'E' 'e' ) includes: own) ifTrue: [ ^ false ].
	text := (MFFoldedText from: self text) characters.
	^ ({
		   'E'.
		   'e'.
		   (own collect: [ :each |
				    (Unicode isDecimalDigit: each)
					    ifTrue: [ Character digitValue: each digitValue ]
					    ifFalse: [ each ] ]) } copyWithout: own) anySatisfy: [ :sign |
			  (text allRangesOfSubstring: sign) anySatisfy: [ :range |
				  (self startsWithInteger: (text allButFirst: range last)) and: [ self endsWithNumber: (text first: range first - 1) ] ] ]
]

{ #category : 'private' }
MFRandomReadingCase >> hasName: aString [
	"Not as a part of a longer word."

	| start end |
	start := self text findString: aString.
	start = 0 ifTrue: [ ^ false ].
	end := start + aString size.
	^ (start > 1 and: [ (self text at: start - 1) isLetter ]) not and: [
		  (end <= self text size and: [ (self text at: end) isLetter ]) not ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasOtherGroupSign [

	<reason: 'ICU takes spaces, apostrophes and the Arabic group sign for one another'>
	^ self isOnlyIcus and: [ (self answerFor: self textWithOwnGroups in: format) = self expected ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasOtherRupee [

	<reason:
	'ICU takes the signs of all rupees and of the rupiah for one another, so it finds the currency of the region where this library finds another rupee, or two of them'>
	| reading rupees |
	self isAmount ifFalse: [ ^ false ].
	reading := (self expected ifNil: [ self readingAt: 'lenient' ]) ifNil: [ ^ false ].
	rupees := #( 'IDR' 'INR' 'LKR' 'MUR' 'NPR' 'PKR' 'SCR' ).
	(rupees includes: reading second) ifFalse: [ ^ false ].
	self isRead ifTrue: [
		^ self actual first = reading first and: [ self actual second ~= reading second and: [ rupees includes: self actual second ] ] ].
	^ self actual kind = #ambiguous and: [
			  rupees anySatisfy: [ :code |
					  (self answerFor: self text in: (format copy
							    currency: code;
							    yourself)) = {
						  reading first.
						  code } ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasOwnName [

	<reason:
	'ICU does not know the name of the currency as the text has it. It needs the special spaces, marks and apostrophes of the data, takes no narrow symbol and no word before the name, as in 20 de euro, and knows the code of a currency only when the language has a name or a symbol for it'>
	^ self isAmount and: [
		  self isOnlyOurs and: [ self hasWordBeforeName or: [ self knownNames noneSatisfy: [ :name | self hasName: name ] ] ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasRightDigits [

	^ (self readingAt: 'digits') ifNil: [ false ] ifNotNil: [ :reading |
			  reading first = (self actual first abs * (self kind = 'percent'
				    ifTrue: [ 100 ]
				    ifFalse: [ 1 ])) ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasSharedSymbol [

	<reason:
	'Several currencies have the symbol. ICU takes the one of the region, and this library says that the text has two meanings'>
	^ self isOnlyIcus and: [
			  self actual kind = #ambiguous and: [
					  (self answerFor: self text in: (format copy
							    currency: self expected second;
							    yourself)) = self expected ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasShorterName [

	<reason:
	'ICU finds a shorter name at the start of the name of the currency, and stops there: the code EUR in euros, or the symbol R in R$. The rest of the name is then an error'>
	(self isAmount and: [ self isOnlyOurs ]) ifFalse: [ ^ false ].
	^ self knownNames anySatisfy: [ :name |
			  (self hasName: name) and: [
				  self shortNames anySatisfy: [ :short | short size < name size and: [ name asUppercase beginsWith: short asUppercase ] ] ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasSignsOfAsciiDigits [

	<reason:
	'The language has its own digits. For 0 to 9, CLDR has other signs, as in 1,234.5, and this library reads these. ICU takes only the signs of the own digits, and a comma for the decimal one'>
	| decimal group |
	(format symbols system = 'latn' or: [ (self text includesAny: ',.') not ]) ifTrue: [ ^ false ].
	decimal := self signAt: 'decimal'.
	group := self signAt: 'group'.
	({
		 self text.
		 self textWithOwnGroups } anySatisfy: [ :each |
		 (self answerFor: (self replace: ',' by: decimal in: each) in: format) = self expected ]) ifTrue: [ ^ true ].
	^ self isRead and: [
			  {
				  ('.' -> ',').
				  (',' -> '.') } anySatisfy: [ :signs |
					  | text |
					  text := self replace: signs key by: decimal in: self text.
					  (self answerFor: (text copyReplaceAll: signs value with: group) in: format) = self actual ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasSignsOfRegion [

	<reason:
	'ICU reads and writes the amounts of all currencies with the signs of the currency of the region, such as the ones of the euro in the English of Europe. This library uses them for this currency only, as the data asks'>
	| reading answer |
	(self isAmount and: [ (settings at: 'decimal') ~= format decimalSign or: [ (settings at: 'group') ~= format groupSign ] ])
		ifFalse: [ ^ false ].
	reading := self expected ifNil: [ self readingAt: 'lenient' ].
	answer := self answerFor: self textWithSignsOfRegion in: format.
	^ answer = reading or: [ self expected isNil and: [ answer ~= self actual ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasTwoSpaces [

	<reason:
	'ICU needs the same space between all groups. This library takes any space each time, because people cannot see the difference'>
	| spaces |
	spaces := (self text select: [ :each | each codePoint = 32 or: [ each codePoint > 127 and: [ Unicode isSpaceSeparator: each ] ] ])
		          asSet.
	^ self isRead and: [
			  self expected isNil and: [
				  spaces size > 1 and: [ (Unicode isSpaceSeparator: (self signAt: 'group') first) and: [ (self readingAt: 'digits') isNil ] ] ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasTwoSystems [

	<reason: 'The digits come from two numbering systems. ICU takes them, and this library refuses them'>
	| own |
	own := self textWithOwnDigits.
	^ self isOnlyIcus and: [ own ~= self text and: [ (self answerFor: own in: format) = self expected ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasWordBeforeName [
	"As the `de` of Romanian."

	| text |
	text := (MFFoldedText from: self text) characters.
	^ (MFReadingNames wordsBeforeCurrenciesOf: format locale) anySatisfy: [ :each |
		  text includesSubstring: (' {1} ' format: { each }) ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasZeroBeforeGroup [

	<reason:
	'The first group starts with a zero, as in 0,182. No language writes this, and in many countries it is a decimal number, so this library refuses it. With another first digit it reads the text'>
	| texts |
	self isOnlyIcus ifFalse: [ ^ false ].
	texts := OrderedCollection with: self textWithOwnGroups.
	self isAmount ifTrue: [ texts add: self textWithSignsOfRegion ].
	^ texts anySatisfy: [ :text |
			  | index |
			  index := text findFirst: [ :each | Unicode isDecimalDigit: each ].
			  (text at: index) digitValue = 0 and: [
					  text at: index put: (Character codePoint: (text at: index) codePoint + 1).
					  self isExpectedWithOne: (self answerFor: text in: format) ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> isAmount [

	^ self kind = 'currency'
]

{ #category : 'private' }
MFRandomReadingCase >> isExpectedWithOne: anAnswer [
	"Whether the answer is the expected one with a 1 before it."

	| difference |
	anAnswer isArray ifFalse: [ ^ false ].
	difference := anAnswer first abs - self expected first abs.
	^ anAnswer second = self expected second and: [ difference > 0 and: [ difference = (10 raisedTo: (difference log: 10) rounded) ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> isOnlyIcus [

	^ self isRead not and: [ self expected isNotNil ]
]

{ #category : 'testing' }
MFRandomReadingCase >> isOnlyOurs [
	"ICU agrees about the digits, and refuses what stands around them."

	^ self isRead and: [ self expected isNil and: [ self hasRightDigits ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> isRead [
	"By this library."

	^ self actual isArray
]

{ #category : 'accessing' }
MFRandomReadingCase >> kind [

	^ settings at: 'kind'
]

{ #category : 'accessing' }
MFRandomReadingCase >> knownNames [
	"The texts that ICU takes for the currency that this library read. It takes the code only when the language has a name or a symbol for the currency, and never the narrow symbol or the unknown currency. A symbol with a mark for the direction does not count, because the text for the lenient mode has no marks."

	| code data |
	code := self actual second.
	code = 'XXX' ifTrue: [ ^ #(  ) ].
	data := (self currencies at: code ifAbsent: [ ^ #(  ) ]) copy.
	#( 'narrow' 'pattern' 'decimal' 'group' ) do: [ :key | data removeKey: key ifAbsent: [ nil ] ].
	data ifEmpty: [ ^ #(  ) ].
	^ (data values copyWith: code) reject: [ :name |
		  name anySatisfy: [ :each | #( 16r200E 16r200F 16r61C ) includes: each codePoint ] ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> numberIn: aDictionary [

	^ (MFDecimal readFrom: ((aDictionary at: 'number') copyWithout: $+)) ifNotNil: [ :decimal | decimal asNumber ]
]

{ #category : 'printing' }
MFRandomReadingCase >> printOn: aStream [

	aStream << (settings at: 'locale') << ' ' << self kind << ' <' << self text << '>: '.
	self isRead
		ifTrue: [ aStream print: self actual ]
		ifFalse: [ aStream << self actual description ].
	aStream << ', and ICU reads '.
	self expected ifNil: [ aStream << 'nothing' ] ifNotNil: [ :reading | aStream print: reading ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> readingAt: aName [
	"The number and its currency, or nil when ICU left a part of the text, or read no exact number."

	| reading |
	reading := (settings at: aName) ifNil: [ ^ nil ].
	(reading at: 'rest') = 0 ifFalse: [ ^ nil ].
	^ (self numberIn: reading) ifNotNil: [ :number |
			  {
				  number.
				  (reading at: 'currency' ifAbsent: [ nil ]) } ]
]

{ #category : 'private' }
MFRandomReadingCase >> replace: aString by: anotherString in: aText [
	"The first place counts."

	| index |
	index := aText findString: aString.
	index = 0 ifTrue: [ ^ aText ].
	^ (aText first: index - 1) , anotherString , (aText allButFirst: index + aString size - 1)
]

{ #category : 'initialization' }
MFRandomReadingCase >> settings: aDictionary locale: aLocale [

	settings := aDictionary.
	format := self formatFor: aLocale
]

{ #category : 'accessing' }
MFRandomReadingCase >> shortNames [
	"What ICU can find inside a longer name."

	| names |
	names := Set with: self actual second.
	self currencies do: [ :data | data at: 'symbol' ifPresent: [ :symbol | names add: symbol ] ].
	^ names
]

{ #category : 'private' }
MFRandomReadingCase >> signAt: aName [

	^ format symbols symbolAt: aName
]

{ #category : 'private' }
MFRandomReadingCase >> signFor: aString besideDigits: anInteger [
	"The number says how many digits stand next to the sign. A space at the end belongs to the currency."

	| isGroup |
	anInteger = 0 ifTrue: [ ^ aString ].
	aString = (settings at: 'decimal') ifTrue: [ ^ format decimalSign ].
	isGroup := aString = (settings at: 'group').
	(isGroup and: [ anInteger = 2 ]) ifTrue: [ ^ format groupSign ].
	(Unicode isSpaceSeparator: aString first) ifTrue: [ ^ aString ].
	^ (isGroup or: [ aString = format decimalSign or: [ aString = format groupSign ] ])
		  ifTrue: [ 'x' ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
MFRandomReadingCase >> signsFor: aBlock [
	"For the digits of the format, and for the digits 0 to 9."

	^ (MFFoldedText from: (aBlock value: format) , (aBlock value: (format copy
				     numberingSystem: 'latn';
				     yourself))) characters
]

{ #category : 'private' }
MFRandomReadingCase >> sizesOfGroupsIn: aString [
	"How many digits stand together, each time."

	^ ((aString collect: [ :each |
			    (Unicode isDecimalDigit: each)
				    ifTrue: [ $0 ]
				    ifFalse: [ Character space ] ]) substrings: ' ') collect: [ :each | each size ] as: Array
]

{ #category : 'testing' }
MFRandomReadingCase >> startsWithInteger: aString [

	| digits |
	digits := (aString withoutPrefix: '-') withoutPrefix: '+'.
	^ digits isNotEmpty and: [ Unicode isDecimalDigit: digits first ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> text [

	^ settings at: 'text'
]

{ #category : 'private' }
MFRandomReadingCase >> textWithOwnDigits [

	^ String streamContents: [ :stream |
			  self text do: [ :each |
					  (Unicode isDecimalDigit: each)
						  ifTrue: [ stream nextPutAll: (format symbols digitsFor: each digitValue printString) ]
						  ifFalse: [ stream nextPut: each ] ] ]
]

{ #category : 'private' }
MFRandomReadingCase >> textWithOwnGroups [
	"With my own digits, and with my group sign between digits where the text has one that ICU takes for it."

	| text group signs |
	text := self textWithOwnDigits.
	group := (self signAt: 'group') first.
	signs := #( 16r20 16rA0 16r202F 16r27 16r2019 16r66C ) collect: [ :each | Character codePoint: each ].
	(signs includes: group) ifFalse: [ ^ text ].
	2 to: text size - 1 do: [ :index |
			((signs includes: (text at: index)) and: [
				 (Unicode isDecimalDigit: (text at: index - 1)) and: [ Unicode isDecimalDigit: (text at: index + 1) ] ]) ifTrue: [
				text at: index put: group ] ].
	^ text
]

{ #category : 'private' }
MFRandomReadingCase >> textWithSignsOfRegion [
	"With my signs in the place of the ones that ICU has for the amount. A sign that ICU does not have becomes a letter, and so does a group sign at the start or the end of the digits."

	| text |
	text := self text.
	^ String streamContents: [ :stream |
			  text withIndexDo: [ :each :index |
					  | sides |
					  sides := {
						           (index - 1).
						           (index + 1) } count: [ :side | (side between: 1 and: text size) and: [ Unicode isDecimalDigit: (text at: side) ] ].
					  stream nextPutAll: (self signFor: (String with: each) besideDigits: sides) ] ]
]
