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

{ #category : 'private' }
MFRandomReadingCase >> asciiDigitsIn: aString [

	^ (MFFoldedText from: aString) characters collect: [ :each |
			  (Unicode isDecimalDigit: each)
				  ifTrue: [ Character digitValue: each digitValue ]
				  ifFalse: [ each ] ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> currencies [
	"What the language says about each currency."

	^ format locale sectionAt: 'currencies'
]

{ #category : 'private' }
MFRandomReadingCase >> digitsIn: aString signs: signs [
	"From the first to the last digit, and the same with the sign that stands directly before or after them. A space there belongs to no number."

	| isSign start end result |
	isSign := [ :index |
	          (index between: 1 and: aString size) and: [
		          (aString at: index) ~= Character space and: [ signs includes: (aString at: index) ] ] ].
	start := aString findFirst: [ :each | each isDigit ].
	start = 0 ifTrue: [ ^ #(  ) ].
	end := aString findLast: [ :each | each isDigit ].
	(isSign value: end + 1) ifTrue: [ end := end + 1 ].
	result := OrderedCollection new.
	(isSign value: start - 1) ifTrue: [ result add: (aString copyFrom: start - 1 to: end) ].
	(result isEmpty or: [ start > 2 and: [ (aString at: start - 2) isLetter ] ]) ifTrue: [
		result add: (aString copyFrom: start to: end) ].
	^ result
]

{ #category : 'testing' }
MFRandomReadingCase >> endsWithNumber: aString [
	"Whether there are digits before an exponent, and not the name of a currency. Their groups must be right, because a wrong group is no habit of ICU."

	| decimals groups number integer |
	decimals := self signsFor: [ :each | each decimalSign ].
	groups := self signsFor: [ :each | each groupSign ].
	number := aString allButFirst:
		          (aString findLast: [ :each | (Unicode isDecimalDigit: each) not and: [ (decimals , groups includes: each) not ] ]).
	integer := number first: (number detectIndex: [ :each | decimals includes: each ] ifNone: [ number size + 1 ]) - 1.
	^ (number anySatisfy: [ :each | Unicode isDecimalDigit: each ]) and: [ self hasRightGroups: integer ]
]

{ #category : 'private' }
MFRandomReadingCase >> entriesOf: aCode [
	"What the language and its parents say about the currency."

	^ format locale parentNames collect: [ :parent |
		  ((format locale data recordNamed: parent) sectionAt: 'currencies') at: aCode ifAbsent: [ Dictionary new ] ]
]

{ #category : 'accessing' }
MFRandomReadingCase >> expected [
	"What the strict mode reads, or nil."

	^ self readingAt: 'strict'
]

{ #category : 'explaining' }
MFRandomReadingCase >> explanation [
	"A number or a currency that the text does not say is a fault, whatever ICU does."

	^ (self isRead not or: [ self hasRightNumber and: [ self hasCurrencyOfAnswer ] ]) ifTrue: [ super explanation ]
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

{ #category : 'private' }
MFRandomReadingCase >> formatOfAnswer [
	"With the currency that this library read, which can have signs of its own."

	^ (self isAmount and: [ self isRead ])
		  ifTrue: [
				  format copy
					  currency: self actual second;
					  yourself ]
		  ifFalse: [ format ]
]

{ #category : 'private' }
MFRandomReadingCase >> formatsForDigits [
	"The digits 0 to 9 can have the signs that the language has for them, and the ones of its own digits."

	| own |
	own := self formatOfAnswer.
	^ self hasAsciiDigits
		  ifTrue: [
				  {
					  own.
					  (own copy
						   numberingSystem: 'latn';
						   yourself) } ]
		  ifFalse: [ { own } ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasAsciiDigits [

	^ self text anySatisfy: [ :each | each between: $0 and: $9 ]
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

{ #category : 'testing' }
MFRandomReadingCase >> hasCurrencyOfAnswer [
	"Whether the text has the code, a symbol or a name of the currency that this library read, in capital letters or not. This does not ask the reader, so it finds its faults."

	| code text fold |
	self isAmount ifFalse: [ ^ true ].
	code := self actual second.
	fold := [ :string | (MFFoldedText from: string) characters asLowercase ].
	text := fold value: self text.
	^ (self hasName: code asLowercase in: text) or: [
			  (self entriesOf: code) anySatisfy: [ :names |
					  names associations anySatisfy: [ :each |
						  (#( 'pattern' 'decimal' 'group' ) includes: each key) not and: [ self hasName: (fold value: each value) in: text ] ] ] ]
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
MFRandomReadingCase >> hasMinusSign: aString [
	"A name can have a hyphen inside. Brackets around everything say the same as a sign."

	| isInName |
	((aString beginsWith: '(') and: [ aString endsWith: ')' ]) ifTrue: [ ^ true ].
	isInName := [ :index | (index between: 1 and: aString size) and: [ ('0123456789., ' includes: (aString at: index)) not ] ].
	^ (1 to: aString size) anySatisfy: [ :index |
		  (aString at: index) = $- and: [ ((isInName value: index - 1) and: [ isInName value: index + 1 ]) not ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasName: aString [
	"Not as a part of a longer word."

	^ self hasName: aString in: self text
]

{ #category : 'testing' }
MFRandomReadingCase >> hasName: aString in: aText [

	| start end |
	start := aText findString: aString.
	start = 0 ifTrue: [ ^ false ].
	end := start + aString size.
	^ (start > 1 and: [ (aText at: start - 1) isLetter ]) not and: [ (end <= aText size and: [ (aText at: end) isLetter ]) not ]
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
			| code |
			code := self actual second.
			^ self actual first = reading first and: [
					  code ~= reading second and: [
						  (rupees includes: code) and: [ (self hasSymbolOf: code) and: [ (self hasSymbolOf: reading second) not ] ] ] ] ].
	^ self actual kind = #ambiguous and: [
			  rupees anySatisfy: [ :code |
					  (self hasSymbolOf: code) and: [
							  (self answerFor: self text in: (format copy
									    currency: code;
									    yourself)) = {
								  reading first.
								  code } ] ] ]
]

{ #category : 'reasons' }
MFRandomReadingCase >> hasOwnName [

	<reason:
	'ICU does not know the name of the currency as the text has it. It needs the special spaces, marks and apostrophes of the data, takes no narrow symbol and no word before the name, as in 20 de euro, and knows the code of a currency only when the language has a name or a symbol for it'>
	^ self isAmount and: [
		  self isOnlyOurs and: [ self hasWordBeforeName or: [ self knownNames noneSatisfy: [ :name | self hasName: name ] ] ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasRightCurrency [
	"Whether the text has a name of the currency that this library read."

	^ self isAmount not or: [ self knownNames anySatisfy: [ :name | self hasName: name ] ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasRightDigits [

	^ (self readingAt: 'digits') ifNil: [ false ] ifNotNil: [ :reading |
			  reading first = (self actual first abs * (self kind = 'percent'
				    ifTrue: [ 100 ]
				    ifFalse: [ 1 ])) ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasRightGroups: aString [
	"Whether the digits stand together as the language writes them, or all together. No language writes a zero before the first group sign, and a number with an exponent has no groups. An amount with the name of its currency has the groups of a plain number."

	| sizes formats |
	sizes := self sizesOfGroupsIn: aString.
	sizes size < 2 ifTrue: [ ^ true ].
	(self kind = 'scientific' or: [ (aString detect: [ :each | Unicode isDecimalDigit: each ]) digitValue = 0 ]) ifTrue: [ ^ false ].
	formats := self isAmount
		           ifTrue: [
				           {
					           (self formatOfAnswer copy
						            display: #never;
						            yourself).
					           (MFNumberFormat locale: format locale) } ]
		           ifFalse: [ { format copy } ].
	^ formats anySatisfy: [ :each |
			  each
				  grouping: #always;
				  maximumFractionDigits: 0.
			  sizes = (self sizesOfGroupsIn: (each format: (10 raisedTo: sizes sum - 1) / (self kind = 'percent'
						     ifTrue: [ 100 ]
						     ifFalse: [ 1 ]))) ]
]

{ #category : 'testing' }
MFRandomReadingCase >> hasRightNumber [

	^ self isRead not or: [ self numbersInText includes: self actual first ]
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
	| decimal |
	(format symbols system = 'latn' or: [ (self text includesAny: ',.') not ]) ifTrue: [ ^ false ].
	(self isRead
		 ifTrue: [ self hasAsciiDigits ]
		 ifFalse: [ self numbersInText isEmpty ]) ifFalse: [ ^ false ].
	self expected ifNil: [ ^ self isRead and: [ self hasRightCurrency ] ].
	decimal := self signAt: 'decimal'.
	^ {
		  self text.
		  self textWithOwnGroups } anySatisfy: [ :each |
		  (self answerFor: (self replace: ',' by: decimal in: each) in: format) = self expected ]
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

{ #category : 'testing' }
MFRandomReadingCase >> hasSymbolOf: aCode [
	"Whether the text has a symbol of the currency, and not its code or its name."

	^ (self entriesOf: aCode) anySatisfy: [ :names |
			  #( 'symbol' 'narrow' ) anySatisfy: [ :key |
				  names at: key ifPresent: [ :symbol | symbol ~= aCode and: [ self hasName: symbol ] ] ifAbsent: [ false ] ] ]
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

{ #category : 'private' }
MFRandomReadingCase >> integerIn: aString [
	"The digits can have signs between them."

	| result |
	result := aString inject: 0 into: [ :sum :each |
			          (Unicode isDecimalDigit: each)
				          ifTrue: [ sum * 10 + each digitValue ]
				          ifFalse: [ sum ] ].
	^ (aString beginsWith: '-')
		  ifTrue: [ result negated ]
		  ifFalse: [ result ]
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

{ #category : 'private' }
MFRandomReadingCase >> mantissaAndExponent [
	"The digits become the ones of ASCII, also in a sign for the exponent that has some."

	| text |
	text := self asciiDigitsIn: self text.
	{
		(self asciiDigitsIn: (self signAt: 'exponential')).
		'E'.
		'e' } do: [ :sign |
			(text allRangesOfSubstring: sign) do: [ :range |
					| before after |
					before := text first: range first - 1.
					after := text allButFirst: range last.
					((self endsWithNumber: before) and: [ self startsWithInteger: after ]) ifTrue: [
							^ {
								  before.
								  after } ] ] ].
	^ {
		  text.
		  '0' }
]

{ #category : 'accessing' }
MFRandomReadingCase >> numberIn: aDictionary [

	^ (MFDecimal readFrom: ((aDictionary at: 'number') copyWithout: $+)) ifNotNil: [ :decimal | decimal asNumber ]
]

{ #category : 'private' }
MFRandomReadingCase >> numberIn: digits decimal: decimal group: group [
	"nil when this is no number with these signs."

	| integer fraction |
	integer := digits copyUpTo: decimal first.
	fraction := digits copyAfter: decimal first.
	^ ((integer allSatisfy: [ :each | each isDigit or: [ group includes: each ] ]) and: [
			   (fraction allSatisfy: [ :each | each isDigit ]) and: [
				   (integer isEmpty or: [ integer first isDigit and: [ integer last isDigit ] ]) and: [ self hasRightGroups: integer ] ] ])
		  ifTrue: [ (self integerIn: integer , fraction) / (10 raisedTo: fraction size) ]
]

{ #category : 'private' }
MFRandomReadingCase >> numbersIn: aString [
	"Each decimal sign can come with each group sign."

	| formats decimals groups numbers |
	formats := self formatsForDigits.
	decimals := formats collect: [ :each | (MFFoldedText from: each decimalSign) characters ] as: Set.
	groups := formats collect: [ :each | (MFFoldedText from: each groupSign) characters ] as: Set.
	numbers := Set new.
	decimals do: [ :decimal |
			groups do: [ :group |
					(self digitsIn: aString signs: ',.' , decimal , group) do: [ :digits |
						(self numberIn: digits decimal: decimal group: group) ifNotNil: [ :number | numbers add: number ] ] ] ].
	^ numbers
]

{ #category : 'private' }
MFRandomReadingCase >> numbersInText [
	"What the text says with the signs of the language. This does not ask the reader, so it finds its faults."

	| parts factor |
	parts := self mantissaAndExponent.
	factor := 10 raisedTo: (self integerIn: parts second).
	self kind = 'percent' ifTrue: [ factor := factor / 100 ].
	(self hasMinusSign: parts first) ifTrue: [ factor := factor negated ].
	^ (self numbersIn: parts first) collect: [ :each | each * factor ]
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
