"
I write numbers as a language does. My settings have the names and the meaning of the options of messages and of ECMAScript.

```
(MFNumberFormat locale: 'en') format: 1234567.891
"""">>> '1,234,567.891'""""

(MFNumberFormat locale: 'en')
	minimumFractionDigits: 2;
	signDisplay: #always;
	format: 3
"""">>> '+3.00'""""
```

I am for plain numbers. My subclasses add a percent sign, a currency or a unit. All settings come before the first number: after that I keep what I found in the data.
"
Class {
	#name : 'MFNumberFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'numberingSystem',
		'notation',
		'scale',
		'minimumInteger',
		'maximumInteger',
		'minimumFraction',
		'maximumFraction',
		'minimumSignificant',
		'maximumSignificant',
		'roundingIncrement',
		'roundingPriority',
		'roundingMode',
		'stripsZeros',
		'grouping',
		'signDisplay',
		'alwaysShowsDecimal',
		'symbols',
		'precision',
		'pattern',
		'patternPrecision',
		'reader'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MFNumberFormat class >> locale: aNameOrLocale [

	^ self new
		  locale: (aNameOrLocale isString
				   ifTrue: [ MFLocale named: aNameOrLocale ]
				   ifFalse: [ aNameOrLocale ]);
		  yourself
]

{ #category : 'instance creation' }
MFNumberFormat class >> pattern: aString locale: aNameOrLocale [
	"Write numbers with a pattern of your own, such as `00.0`. The signs and digits are still the ones of the language."

	^ (self locale: aNameOrLocale)
		  usePattern: (MFNumberPattern from: aString);
		  yourself
]

{ #category : 'private - reading' }
MFNumberFormat >> addNamesTo: aLayout [
	"What stands around the number with its sign: nothing."

	aLayout addNames: MFReadingNames none
]

{ #category : 'private - reading' }
MFNumberFormat >> addSignsTo: aNumberSigns [
	"The sign of an exponent can have digits too, such as the 10 of Swedish. They are typed in the same digits as the number."

	aNumberSigns
		addDecimal: self decimalSign group: self groupSign;
		addExponent: (aNumberSigns inOwnDigits: (self symbols symbolAt: 'exponential'))
]

{ #category : 'private' }
MFNumberFormat >> addText: aString kind: aKind to: parts [
	"White space around a word is a part of its own, of the kind #literal."

	| start end |
	start := (1 to: aString size) detect: [ :each | (self isSpace: (aString at: each)) not ] ifNone: [
			         aString ifNotEmpty: [ parts add: #literal -> aString ].
			         ^ self ].
	end := (aString size to: 1 by: -1) detect: [ :each | (self isSpace: (aString at: each)) not ].
	start > 1 ifTrue: [ parts add: #literal -> (aString first: start - 1) ].
	parts add: aKind -> (aString copyFrom: start to: end).
	end < aString size ifTrue: [ parts add: #literal -> (aString allButFirst: end) ]
]

{ #category : 'private' }
MFNumberFormat >> affix: someParts [
	"The parts before or after the digits, with the signs of the language."

	| result |
	result := OrderedCollection new.
	someParts do: [ :each |
			each key = #literal
				ifTrue: [ self addText: each value kind: self literalKind to: result ]
				ifFalse: [ result add: each key -> (self textFor: each key) ] ].
	^ result
]

{ #category : 'settings' }
MFNumberFormat >> alwaysShowsDecimal: aBoolean [
	"Write the decimal sign also without a fraction: `3.`"

	alwaysShowsDecimal := aBoolean
]

{ #category : 'formatting' }
MFNumberFormat >> approximatePiecesFor: aDecimal [
	"The number with the sign that says that it is not exact, such as `~`."

	^ self piecesFor: aDecimal with: [ :numberPattern :sign |
			  {
				  (numberPattern approximatePrefixFor: sign).
				  (numberPattern approximateSuffixFor: sign) } ]
]

{ #category : 'private' }
MFNumberFormat >> basicPrecision [
	"Limits that are not set come from the language, but a limit that is set moves the other one when they contradict."

	| hasSignificant hasFraction |
	patternPrecision ifNotNil: [ ^ patternPrecision precision ].
	hasSignificant := minimumSignificant isNotNil or: [ maximumSignificant isNotNil ].
	hasFraction := minimumFraction isNotNil or: [ maximumFraction isNotNil ].
	roundingPriority = #auto ifTrue: [
			hasSignificant ifTrue: [
					^ MFPrecision new
						  setSignificant: self leastSignificant to: self mostSignificant;
						  yourself ].
			(self isCompact and: [ hasFraction not ]) ifTrue: [ ^ MFPrecision compact ].
			^ MFPrecision fraction: self leastFraction to: self mostFraction ].
	(self isCompact and: [ hasFraction not and: [ hasSignificant not ] ]) ifTrue: [ ^ MFPrecision compact ].
	^ MFPrecision new
		  setSignificant: self leastSignificant to: self mostSignificant;
		  setFraction: self leastFraction to: self mostFraction;
		  priority: roundingPriority;
		  yourself
]

{ #category : 'formatting' }
MFNumberFormat >> categoryFrom: aDecimal to: anotherDecimal [
	"The plural category of a range."

	^ (MFNumberRangeFormat on: self) categoryFrom: aDecimal to: anotherDecimal
]

{ #category : 'accessing' }
MFNumberFormat >> categoryOf: aRoundedNumber [
	"The plural category of the digits that are written. In a compact or scientific form the whole number counts, as in ICU: 1E6 is a million, and not one."

	^ locale cardinalRules categoryOf: aRoundedNumber pluralOperands
]

{ #category : 'private' }
MFNumberFormat >> categoryOrOtherOf: aRoundedNumberOrNil [
	"Infinity has no digits, and so no rule finds its category."

	^ aRoundedNumberOrNil ifNil: [ 'other' ] ifNotNil: [ :number | self categoryOf: number ]
]

{ #category : 'settings' }
MFNumberFormat >> compact: aWidth [
	"`short` for 1.2M, `long` for 1.2 million."

	self notation: (MFCompactNotation new
			 width: aWidth;
			 yourself)
]

{ #category : 'accessing' }
MFNumberFormat >> compactPatterns [

	^ self symbols compactPatternsAt: { notation width }
]

{ #category : 'private - reading' }
MFNumberFormat >> decimalOf: aNumberMeaning [
	"The number before my scale: 25% is a quarter."

	(scale isFloat or: [ scale <= 0 ]) ifTrue: [ MFError signal: 'Only a format with a scale greater than zero reads numbers' ].
	^ aNumberMeaning decimal * (1 / scale)
]

{ #category : 'private' }
MFNumberFormat >> decimalSign [

	^ self symbols symbolAt: 'decimal'
]

{ #category : 'private' }
MFNumberFormat >> defaultMaximumFraction [

	^ self pattern maximumFraction
]

{ #category : 'private' }
MFNumberFormat >> defaultMinimumFraction [

	^ self pattern minimumFraction
]

{ #category : 'private' }
MFNumberFormat >> digitsOf: aRoundedNumber [

	| parts integer fraction |
	parts := OrderedCollection new.
	integer := self integerDigitsOf: aRoundedNumber.
	fraction := aRoundedNumber fractionDigits.
	(integer isEmpty and: [ fraction isEmpty ]) ifTrue: [ integer := '0' ].
	self group: integer on: parts.
	(alwaysShowsDecimal or: [ fraction isNotEmpty ]) ifTrue: [ parts add: #decimal -> self decimalSign ].
	fraction ifNotEmpty: [ parts add: #fraction -> (self symbols digitsFor: fraction) ].
	notation writeExponentOf: aRoundedNumber on: parts in: self.
	^ parts
]

{ #category : 'private - reading' }
MFNumberFormat >> expectedName [
	"The currency or unit that a text must have, or nil."

	^ nil
]

{ #category : 'private - reading' }
MFNumberFormat >> fillLayout: aLayout [
	"Say what a text of mine can look like."

	self addNamesTo: aLayout.
	notation addPatternsOf: self to: aLayout
]

{ #category : 'private' }
MFNumberFormat >> forgetPattern [
	"What was found for the options before counts no more. A pattern that the program gave stays."

	pattern := patternPrecision.
	reader := nil
]

{ #category : 'formatting' }
MFNumberFormat >> format: aNumber [
	"The text of a number."

	^ (self formatDecimal: (MFDecimal from: aNumber)) text
]

{ #category : 'formatting' }
MFNumberFormat >> formatDecimal: aDecimal [
	"The parts of the text, with the digits that were kept."

	| pieces |
	pieces := self piecesFor: aDecimal.
	^ MFFormattedNumber parts: (self wrap: (self joinPieces: pieces) for: pieces number) number: pieces number
]

{ #category : 'formatting' }
MFNumberFormat >> formatFrom: aNumber to: anotherNumber [
	"The text of a range."

	^ String streamContents: [ :stream |
		  (self partsFrom: (MFDecimal from: aNumber) to: (MFDecimal from: anotherNumber)) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'private' }
MFNumberFormat >> group: aString on: parts [
	"Add the integer digits with the group signs."

	| size sizes primary secondary start end sign |
	aString ifEmpty: [ ^ self ].
	size := aString size.
	sizes := self groupSizes.
	primary := sizes first.
	(primary = 0 or: [ size - primary < self minimumGroupingDigits ]) ifTrue: [
		^ parts add: #integer -> (self symbols digitsFor: aString) ].
	secondary := sizes last.
	sign := self groupSign.
	start := 1.
	end := size - primary \\ secondary.
	end = 0 ifTrue: [ end := secondary ].
	[ end < size ] whileTrue: [
			parts
				add: #integer -> (self symbols digitsFor: (aString copyFrom: start to: end));
				add: #group -> sign.
			start := end + 1.
			end := size - end <= primary
				       ifTrue: [ size ]
				       ifFalse: [ end + secondary ] ].
	parts add: #integer -> (self symbols digitsFor: (aString copyFrom: start to: size))
]

{ #category : 'private' }
MFNumberFormat >> groupSign [

	^ self symbols symbolAt: 'group'
]

{ #category : 'private' }
MFNumberFormat >> groupSizes [
	"How many digits the group next to the decimal sign has, and the other ones. Some patterns, such as `0%`, have no groups. When the program always asks for them, they have three digits."

	| primary |
	primary := self pattern primaryGroup.
	^ (primary = 0 and: [ grouping = #always ])
		  ifTrue: [ #( 3 3 ) ]
		  ifFalse: [
				  {
					  primary.
					  self pattern secondaryGroup } ]
]

{ #category : 'settings' }
MFNumberFormat >> grouping: aSymbol [
	"#auto as the language and the notation do, #always, #min2 for two digits at least before the first group sign, or #never."

	grouping := aSymbol
]

{ #category : 'private - reading' }
MFNumberFormat >> hasNameForPair: aNameOrNil [
	"Whether this is one unit per another, and the language has a name for both together. Only units have such names."

	^ false
]

{ #category : 'testing' }
MFNumberFormat >> hasSignIn: parts [

	^ parts anySatisfy: [ :each | #( #minusSign #plusSign ) includes: each key ]
]

{ #category : 'initialization' }
MFNumberFormat >> initialize [

	super initialize.
	notation := MFNotation new.
	scale := 1.
	grouping := #auto.
	roundingPriority := #auto.
	roundingMode := #halfExpand.
	stripsZeros := false.
	signDisplay := #auto.
	alwaysShowsDecimal := false
]

{ #category : 'private' }
MFNumberFormat >> integerDigitsOf: aRoundedNumber [

	| integer minimum digits |
	integer := aRoundedNumber integerPart.
	minimum := self leastInteger.
	digits := integer = 0
		          ifTrue: [ '' ]
		          ifFalse: [ integer printString ].
	(maximumInteger isNotNil and: [ digits size > maximumInteger ]) ifTrue: [ digits := digits last: maximumInteger ].
	^ digits size < minimum
		  ifTrue: [ digits padLeftTo: minimum with: $0 ]
		  ifFalse: [ digits ]
]

{ #category : 'testing' }
MFNumberFormat >> isCompact [
	"Whether I write large numbers with a word or a letter, such as `1.2K`."

	^ notation isCompact
]

{ #category : 'private' }
MFNumberFormat >> isSpace: aCharacter [

	^ aCharacter isSeparator or: [ Unicode isSpaceSeparator: aCharacter ]
]

{ #category : 'private' }
MFNumberFormat >> join: aPrefix with: digits with: aSuffix [

	^ aPrefix , digits , aSuffix
]

{ #category : 'private' }
MFNumberFormat >> joinPieces: aNumberPieces [

	^ self join: aNumberPieces prefix with: aNumberPieces digits with: aNumberPieces suffix
]

{ #category : 'private' }
MFNumberFormat >> leastFraction [

	^ minimumFraction ifNil: [
		  maximumFraction ifNil: [ self defaultMinimumFraction ] ifNotNil: [ self defaultMinimumFraction min: maximumFraction ] ]
]

{ #category : 'private' }
MFNumberFormat >> leastInteger [

	^ minimumInteger ifNil: [ self pattern minimumInteger ]
]

{ #category : 'private' }
MFNumberFormat >> leastSignificant [

	^ minimumSignificant ifNil: [ 1 ]
]

{ #category : 'private' }
MFNumberFormat >> literalKind [

	^ self isCompact
		  ifTrue: [ #compact ]
		  ifFalse: [ #literal ]
]

{ #category : 'accessing' }
MFNumberFormat >> locale [

	^ locale
]

{ #category : 'accessing' }
MFNumberFormat >> locale: aLocale [

	locale := aLocale
]

{ #category : 'settings' }
MFNumberFormat >> maximumFractionDigits: anInteger [

	maximumFraction := anInteger
]

{ #category : 'settings' }
MFNumberFormat >> maximumIntegerDigits: anInteger [
	"The digits further left are not written: 2026 with two digits is 26."

	maximumInteger := anInteger
]

{ #category : 'settings' }
MFNumberFormat >> maximumSignificantDigits: anInteger [

	maximumSignificant := anInteger
]

{ #category : 'settings' }
MFNumberFormat >> minimumFractionDigits: anInteger [

	minimumFraction := anInteger
]

{ #category : 'private' }
MFNumberFormat >> minimumGroupingDigits [
	"How many digits stand at least before the first group sign."

	| kind |
	kind := grouping = #auto
		        ifTrue: [ notation defaultGrouping ]
		        ifFalse: [ grouping ].
	kind = #always ifTrue: [ ^ 1 ].
	kind = #never ifTrue: [ ^ SmallInteger maxVal ].
	kind = #min2 ifTrue: [ ^ self symbols minimumGroupingDigits max: 2 ].
	^ self symbols minimumGroupingDigits
]

{ #category : 'settings' }
MFNumberFormat >> minimumIntegerDigits: anInteger [

	minimumInteger := anInteger
]

{ #category : 'settings' }
MFNumberFormat >> minimumSignificantDigits: anInteger [

	minimumSignificant := anInteger
]

{ #category : 'private' }
MFNumberFormat >> mostFraction [

	^ maximumFraction ifNil: [ self defaultMaximumFraction max: self leastFraction ]
]

{ #category : 'private' }
MFNumberFormat >> mostSignificant [
	"21 is the limit of ECMAScript."

	^ maximumSignificant ifNil: [ 21 max: self leastSignificant ]
]

{ #category : 'settings' }
MFNumberFormat >> notation: aNotation [

	notation := aNotation.
	reader := nil
]

{ #category : 'settings' }
MFNumberFormat >> numberingSystem: aString [
	"A name of CLDR such as `arab`. Without it the language decides."

	numberingSystem := aString.
	symbols := nil.
	self forgetPattern
]

{ #category : 'accessing' }
MFNumberFormat >> ordinalCategoryOf: aRoundedNumber [

	^ locale ordinalRules categoryOf: aRoundedNumber pluralOperands
]

{ #category : 'private' }
MFNumberFormat >> partForSpecial: aSymbol [

	^ aSymbol -> (self symbols symbolAt: aSymbol)
]

{ #category : 'formatting' }
MFNumberFormat >> partsFrom: aDecimal to: anotherDecimal [
	"The parts of the text of a range."

	^ (MFNumberRangeFormat on: self) partsFrom: aDecimal to: anotherDecimal
]

{ #category : 'accessing' }
MFNumberFormat >> pattern [

	^ pattern ifNil: [ pattern := self symbols patternAt: self patternPath ]
]

{ #category : 'private' }
MFNumberFormat >> patternPath [

	^ #( 'decimal' )
]

{ #category : 'formatting' }
MFNumberFormat >> piecesFor: aDecimal [

	^ self piecesFor: aDecimal with: [ :numberPattern :sign |
			  {
				  (numberPattern prefixFor: sign).
				  (numberPattern suffixFor: sign) } ]
]

{ #category : 'private' }
MFNumberFormat >> piecesFor: aDecimal with: aBlock [
	"The block has a pattern and a sign, and answers what stands before and after the digits."

	| scaled number sign numberPattern digits affixes |
	scaled := scale = 1
		          ifTrue: [ aDecimal ]
		          ifFalse: [ aDecimal * scale ].
	scaled isFinite ifTrue: [
			number := notation round: scaled for: self.
			number isNegative: scaled isNegative ].
	sign := self signOf: scaled isZero: (scaled special = #nan or: [ number isNotNil and: [ number isZero ] ]).
	numberPattern := number ifNil: [ self pattern ] ifNotNil: [ notation patternFor: number in: self ].
	digits := number ifNil: [ OrderedCollection with: (self partForSpecial: scaled special) ] ifNotNil: [
			          numberPattern hasDigits
				          ifTrue: [ self digitsOf: number ]
				          ifFalse: [ #(  ) ] ].
	affixes := (aBlock value: numberPattern value: sign) collect: [ :each | self affix: each ].
	^ (MFNumberPieces prefix: affixes first digits: digits suffix: affixes second)
		  decimal: scaled roundedTo: number;
		  yourself
]

{ #category : 'copying' }
MFNumberFormat >> postCopy [
	"A copy gets other settings, so it finds out itself what it can read."

	super postCopy.
	reader := nil
]

{ #category : 'accessing' }
MFNumberFormat >> precision [

	^ precision ifNil: [
			  precision := self basicPrecision.
			  roundingIncrement ifNotNil: [ precision increment: roundingIncrement ].
			  precision
				  mode: roundingMode;
				  stripsZeros: stripsZeros;
				  yourself ]
]

{ #category : 'printing' }
MFNumberFormat >> printOn: aStream [

	super printOn: aStream.
	locale ifNotNil: [
			aStream
				nextPut: $(;
				nextPutAll: locale name;
				nextPut: $) ]
]

{ #category : 'reading' }
MFNumberFormat >> read: aString [
	"The exact number that the text stands for: an integer or a fraction. Signal an MFReadError when it has no meaning here, or more than one."

	^ (self readDecimal: aString) asNumber
]

{ #category : 'reading' }
MFNumberFormat >> read: aString ifError: aBlock [
	"The block can take the MFReadError."

	^ [ self read: aString ]
		  on: MFReadError
		  do: [ :error | error return: (aBlock cull: error) ]
]

{ #category : 'reading' }
MFNumberFormat >> readDecimal: aString [
	"As read:, with the sign of -0."

	^ self decimalOf: (self reader meaningOf: aString)
]

{ #category : 'private - reading' }
MFNumberFormat >> readableGroupSizes [
	"As groupSizes. Where the language has no groups in a percentage, the ones of its other numbers count, but a pattern of the program is taken as it is. `4,394E7` has too few digits for a group: the comma is more likely the decimal sign of another country."

	| sizes |
	sizes := self groupSizes.
	(sizes first = 0 and: [ patternPrecision isNil ]) ifTrue: [ sizes := (MFNumberFormat locale: locale) groupSizes ].
	^ (notation mostIntegerDigits max: self leastInteger) > sizes first
		  ifTrue: [ sizes ]
		  ifFalse: [ #( 0 0 ) ]
]

{ #category : 'private' }
MFNumberFormat >> reader [

	^ reader ifNil: [ reader := MFNumberReader for: self ]
]

{ #category : 'private - reading' }
MFNumberFormat >> readsNames [
	"Whether the text must have a currency or a unit."

	^ false
]

{ #category : 'settings' }
MFNumberFormat >> roundingIncrement: anInteger [
	"Round to a multiple of this many units of the last fraction digit."

	roundingIncrement := anInteger
]

{ #category : 'settings' }
MFNumberFormat >> roundingMode: aSymbol [

	roundingMode := aSymbol
]

{ #category : 'settings' }
MFNumberFormat >> roundingPriority: aSymbol [
	"What decides when there are limits for fraction digits and for significant digits: #auto (the significant ones), #morePrecision or #lessPrecision."

	roundingPriority := aSymbol
]

{ #category : 'settings' }
MFNumberFormat >> scale: aNumber [
	"Multiply each number before the rounding. A float stands for its shortest decimal number, as in format:, so the digits stay exact."

	scale := (MFDecimal from: aNumber) asNumber
]

{ #category : 'settings' }
MFNumberFormat >> signDisplay: aSymbol [
	"#auto, #always, #never, #exceptZero or #negative, which writes no sign for a number that is rounded to zero."

	signDisplay := aSymbol
]

{ #category : 'private' }
MFNumberFormat >> signOf: aDecimal isZero: aBoolean [
	"1 for a plus, -1 for a minus and 0 for no sign. The flag says that the digits that are written are all zero."

	signDisplay = #never ifTrue: [ ^ 0 ].
	(aBoolean and: [ signDisplay = #exceptZero or: [ signDisplay = #negative ] ]) ifTrue: [ ^ 0 ].
	aDecimal isNegative ifTrue: [ ^ -1 ].
	^ (signDisplay = #always or: [ signDisplay = #exceptZero ])
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'settings' }
MFNumberFormat >> stripsZeros: aBoolean [
	"Whether 3.00 is written as 3, when 3.50 keeps its zero."

	stripsZeros := aBoolean
]

{ #category : 'accessing' }
MFNumberFormat >> symbols [

	^ symbols ifNil: [ symbols := MFNumberSymbols locale: locale system: numberingSystem ]
]

{ #category : 'private' }
MFNumberFormat >> textFor: aKind [

	^ self symbols textFor: aKind
]

{ #category : 'settings' }
MFNumberFormat >> usePattern: aNumberPattern [

	pattern := patternPrecision := aNumberPattern.
	notation := aNumberPattern notation
]

{ #category : 'private' }
MFNumberFormat >> wrap: parts category: aCategory [

	^ (self wrapperFor: aCategory) ifNil: [ parts ] ifNotNil: [ :text | self wrap: parts with: text kind: self wrapperKind ]
]

{ #category : 'private' }
MFNumberFormat >> wrap: parts for: aRoundedNumber [
	"Add what stands around the number with its sign, such as the name of a unit. A word that says the number, such as the Arabic for `two days`, has no place for the sign. So a number with a sign keeps its digits, and has the form for all other numbers."

	| category |
	category := self categoryOrOtherOf: aRoundedNumber.
	^ self wrap: parts category: (((self hasSignIn: parts) and: [ self wrapperHidesNumber: category ])
			   ifTrue: [ 'other' ]
			   ifFalse: [ category ])
]

{ #category : 'private' }
MFNumberFormat >> wrap: parts with: aString kind: aKind [
	"The text has {0} in the place of the number."

	| result index |
	index := aString findString: '{0}'.
	index = 0 ifTrue: [ ^ OrderedCollection with: aKind -> aString ].
	result := OrderedCollection new.
	self addText: (aString first: index - 1) kind: aKind to: result.
	result addAll: parts.
	self addText: (aString allButFirst: index + 2) kind: aKind to: result.
	^ result
]

{ #category : 'private' }
MFNumberFormat >> wrapperFor: aCategory [

	^ nil
]

{ #category : 'testing' }
MFNumberFormat >> wrapperHidesNumber: aCategory [
	"Whether the text around the number has no place for it, because its word says the number."

	^ (self wrapperFor: aCategory) ifNil: [ false ] ifNotNil: [ :text | (text includesSubstring: '{0}') not ]
]

{ #category : 'private' }
MFNumberFormat >> wrapperKind [

	^ #literal
]
