"
I write a number with a unit of CLDR, such as `kilometer`, `degree`, or `liter-per-hour`. The display is `long`, `short` or `narrow`.

```
(MFUnitFormat locale: 'en') unit: 'kilometer'; display: 'long'; format: 3
"""">>> '3 kilometers'""""
```

With a usage I convert the number to the unit that people in the region of the reader have for it:

```
(MFUnitFormat locale: 'en-GB') unit: 'kilogram'; usage: 'person'; format: 80
"""">>> '12 st, 8.4 lb'""""
```
"
Class {
	#name : 'MFUnitFormat',
	#superclass : 'MFNumberFormat',
	#instVars : [
		'unit',
		'display',
		'wrappers',
		'usage',
		'step',
		'isFitted',
		'table'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'accessing' }
MFUnitFormat class >> textAfterPer: forms pattern: aString [
	"What stands around an amount for the second unit of `liter-per-hour`, such as `{0} per hour`. Many units have such a text, and for the other ones the pattern of the language joins two names. The space between a number and its unit, which can be a narrow one, is no part of the name."

	| wrapper second |
	forms at: 'per' ifPresent: [ :text | ^ text ].
	wrapper := forms at: 'one' ifAbsent: [ forms at: 'other' ].
	second := (wrapper copyReplaceAll: '{0}' with: '') trimBoth: [ :each | each isSeparator or: [ Unicode isSpaceSeparator: each ] ].
	^ aString copyReplaceAll: '{1}' with: second
]

{ #category : 'private - reading' }
MFUnitFormat >> addNamesTo: aLayout [

	aLayout addNames: (MFReadingNames unitsOf: locale display: display foldsCase: aLayout foldsCase).
	unit ifNotNil: [ aLayout addNames: (self ownNamesFoldingCase: aLayout foldsCase) ]
]

{ #category : 'private' }
MFUnitFormat >> basicPrecision [

	(isFitted and: [ self hasLimits not ]) ifFalse: [ ^ super basicPrecision ].
	^ step ifNil: [ MFPrecision compact ] ifNotNil: [ :size |
			  (MFPrecision fraction: 0 to: 0)
				  increment: size;
				  yourself ]
]

{ #category : 'accessing' }
MFUnitFormat >> display [

	^ display
]

{ #category : 'settings' }
MFUnitFormat >> display: aString [

	display := aString.
	self forgetPattern
]

{ #category : 'private - reading' }
MFUnitFormat >> expectedName [
	"Two names of the same unit, such as `foodcalorie` and `kilocalorie`, are read as one."

	^ unit ifNotNil: [ self table writtenNameFor: unit ]
]

{ #category : 'private' }
MFUnitFormat >> fittedFormat [

	^ MFUnitUsageFormat new
		  format: self usage: usage;
		  yourself
]

{ #category : 'private' }
MFUnitFormat >> forUnit: aString step: anIntegerOrNil [
	"Me for an amount that was converted, with all other settings."

	^ self copy
		  usage: nil;
		  unit: aString;
		  step: anIntegerOrNil;
		  yourself
]

{ #category : 'private' }
MFUnitFormat >> forWholeUnit: aString [
	"Me for an amount that is an integer, with a smaller unit after it."

	^ (self forUnit: aString step: 1)
		  withoutLimits;
		  yourself
]

{ #category : 'private' }
MFUnitFormat >> forgetPattern [

	super forgetPattern.
	wrappers := Dictionary new
]

{ #category : 'private' }
MFUnitFormat >> form: aCategory of: aDictionary [

	^ aDictionary at: aCategory ifAbsent: [ aDictionary at: 'other' ]
]

{ #category : 'formatting' }
MFUnitFormat >> formatDecimal: aDecimal [

	^ usage ifNil: [ super formatDecimal: aDecimal ] ifNotNil: [ self fittedFormat formatDecimal: aDecimal ]
]

{ #category : 'private - reading' }
MFUnitFormat >> forms [
	"The text around the number for each plural category."

	^ (locale cardinalRules categories collect: [ :each | each -> (self wrapperFor: each) ]) asDictionary
]

{ #category : 'private' }
MFUnitFormat >> formsOf: aUnit [
	"The names by plural category, or nil when the unit has none."

	| forms |
	forms := self textAt: aUnit.
	(forms isDictionary and: [ forms includesKey: 'other' ]) ifFalse: [ ^ nil ].
	^ forms
]

{ #category : 'private' }
MFUnitFormat >> hasLimits [
	"Whether the program said how many digits it wants."

	^ {
		  minimumFraction.
		  maximumFraction.
		  minimumSignificant.
		  maximumSignificant.
		  roundingIncrement } anySatisfy: [ :each | each isNotNil ]
]

{ #category : 'private - reading' }
MFUnitFormat >> hasNameForPair: aNameOrNil [

	^ aNameOrNil isNotNil and: [ (aNameOrNil includesSubstring: '-per-') and: [ (self formsOf: aNameOrNil) isNotNil ] ]
]

{ #category : 'initialization' }
MFUnitFormat >> initialize [

	super initialize.
	display := 'short'.
	isFitted := false.
	wrappers := Dictionary new
]

{ #category : 'testing' }
MFUnitFormat >> isKnown [
	"Whether the language or its parents have a name for the unit, or for the ones that fit the usage."

	usage ifNotNil: [ ^ self fittedFormat isKnown ].
	^ (self formsOf: unit) isNotNil or: [ self perParts isNotNil ]
]

{ #category : 'testing' }
MFUnitFormat >> isUnit: aString equalTo: anotherString [
	"Whether one of both is the same amount, as a knot and a nautical mile per hour. A scale such as `beaufort` is equal to nothing else."

	^ [
		  | unitA unitB |
		  unitA := self table unitNamed: aString.
		  unitB := self table unitNamed: anotherString.
		  unitA form = unitB form and: [ unitA factor = unitB factor and: [ unitA scale isNil and: [ unitB scale isNil ] ] ] ]
		  on: MFError
		  do: [ false ]
]

{ #category : 'accessing' }
MFUnitFormat >> keepDigitsOf: aNumber [
	"I write a number that was rounded before, together with larger units. To round it again could change it: of 160 seconds in steps of 50, 2 minutes and 40 seconds stay."

	precision := self precision exactFor: aNumber
]

{ #category : 'private' }
MFUnitFormat >> makeWrapperFor: aCategory [
	"A unit such as `liter-per-hour` often has no name of its own. The names of both parts are then put together."

	| parts top |
	(self formsOf: unit) ifNotNil: [ :forms | ^ self form: aCategory of: forms ].
	parts := self perParts ifNil: [ MFError signal: ('The unit {1} is not known' format: { unit }) ].
	top := self form: aCategory of: parts first.
	^ (self class textAfterPer: parts second pattern: (self textAt: 'per')) copyReplaceAll: '{0}' with: top
]

{ #category : 'private - reading' }
MFUnitFormat >> nameKind [

	^ 'unit'
]

{ #category : 'private - reading' }
MFUnitFormat >> ownNamesFoldingCase: aBoolean [
	"The names of my unit in each width. A unit such as `liter-per-hour` can have names only when both parts are put together."

	| names |
	names := MFReadingNames foldsCase: aBoolean.
	{
		display.
		'narrow'.
		'short'.
		'long' } withIndexDo: [ :width :index |
			| format |
			format := self copy
				          display: width;
				          yourself.
			(index = 1 or: [ format isKnown ]) ifTrue: [
					names
						addUnit: self expectedName
						forms: format forms
						rank: (index min: 2)
						rules: locale cardinalRules ] ].
	^ names
]

{ #category : 'formatting' }
MFUnitFormat >> partsFrom: aDecimal to: anotherDecimal [

	^ usage
		  ifNil: [ super partsFrom: aDecimal to: anotherDecimal ]
		  ifNotNil: [ self fittedFormat partsFrom: aDecimal to: anotherDecimal ]
]

{ #category : 'private' }
MFUnitFormat >> perParts [
	"The forms of both units of `a-per-b`, or nil. In `a-per-b-per-c` CLDR divides by b and by c. So the name of `b-per-c`, such as `mpg`, would say another unit."

	| index top below bottom |
	index := unit findString: '-per-'.
	index = 0 ifTrue: [ ^ nil ].
	below := unit allButFirst: index + 4.
	((self table writtenNameFor: below) includesSubstring: '-per-') ifTrue: [ ^ nil ].
	top := (self formsOf: (unit first: index - 1)) ifNil: [ ^ nil ].
	bottom := (self formsOf: below) ifNil: [ ^ nil ].
	^ {
		  top.
		  bottom }
]

{ #category : 'reading' }
MFUnitFormat >> readDecimal: aString [
	"A number without its unit says too little when nobody knows which unit it is."

	unit ifNil: [ MFError signal: 'Say which unit the text must have with unit:, or read it with readMeasure:' ].
	^ super readDecimal: aString
]

{ #category : 'reading' }
MFUnitFormat >> readMeasure: aString [
	"The number and its unit. Without a unit of my own I take each one that the language has a name for, as long as the text can mean one only."

	| meaning |
	meaning := self reader meaningOf: aString.
	^ MFMeasure number: (self decimalOf: meaning) asNumber unit: (unit ifNil: [ meaning name ])
]

{ #category : 'private' }
MFUnitFormat >> reader [
	"With a usage the text has the unit that fits the number, and not mine."

	usage ifNotNil: [ MFError signal: 'A format with a usage does not read numbers' ].
	^ super reader
]

{ #category : 'private - reading' }
MFUnitFormat >> readsNames [

	^ true
]

{ #category : 'settings' }
MFUnitFormat >> step: anIntegerOrNil [
	"I write an amount that was converted. Without limits from the program I round it to a multiple of the step. Without a step it is rounded to an integer, or to two digits when the integer has one."

	isFitted := true.
	step := anIntegerOrNil.
	precision := nil
]

{ #category : 'private' }
MFUnitFormat >> table [

	^ table ifNil: [ table := MFUnitTable on: locale data ]
]

{ #category : 'private' }
MFUnitFormat >> textAt: aName [
	"A wider form takes the place of one that is missing."

	| section |
	section := locale sectionAt: 'units'.
	{
		aName.
		(self table writtenNameFor: aName) } do: [ :name |
			(#( 'narrow' 'short' 'long' ) copyFrom: (#( 'narrow' 'short' 'long' ) indexOf: display) to: 3) do: [ :width |
				(section at: width ifAbsent: [ Dictionary new ]) at: name ifPresent: [ :found | ^ found ] ] ].
	^ nil
]

{ #category : 'accessing' }
MFUnitFormat >> unit [

	^ unit
]

{ #category : 'settings' }
MFUnitFormat >> unit: aString [
	"The name of CLDR without its category: `meter`, not `length-meter`."

	unit := aString.
	self forgetPattern
]

{ #category : 'settings' }
MFUnitFormat >> usage: aStringOrNil [
	"What the amount is for, such as `road` or `person-height`. A usage that CLDR does not have counts as `default`."

	usage := aStringOrNil
]

{ #category : 'private' }
MFUnitFormat >> withoutLimits [

	minimumFraction := maximumFraction := minimumSignificant := maximumSignificant := roundingIncrement := nil.
	roundingPriority := #auto
]

{ #category : 'private' }
MFUnitFormat >> wrapperFor: aCategory [

	^ wrappers at: aCategory ifAbsentPut: [ self makeWrapperFor: aCategory ]
]

{ #category : 'private' }
MFUnitFormat >> wrapperKind [

	^ #unit
]
