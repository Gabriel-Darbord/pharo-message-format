"
I understand the names of units, as CLDR writes them: `meter`, `square-foot`, `kilowatt-hour`, `liter-per-100-kilometer`. A name can put together all the units of the data, with prefixes and powers.

```
(MFUnitTable current unitNamed: 'megawatt-hour-per-square-foot') factor.
"""">>> (15625000000000000000/403225)""""
```

I also say what a unit measures:

```
MFUnitTable current quantityOf: (MFUnitTable current unitNamed: 'mile-per-gallon')
"""">>> 'consumption'""""
```
"
Class {
	#name : 'MFUnitTable',
	#superclass : 'Object',
	#instVars : [
		'data',
		'units',
		'quantities'
	],
	#category : 'MessageFormat-Numbers-Units',
	#package : 'MessageFormat-Numbers',
	#tag : 'Units'
}

{ #category : 'instance creation' }
MFUnitTable class >> current [
	"The units of the data that messages use."

	^ self on: MFLocaleData current
]

{ #category : 'instance creation' }
MFUnitTable class >> on: aLocaleData [

	^ self new
		  data: (aLocaleData supplementalAt: 'unitConversions');
		  yourself
]

{ #category : 'quantities' }
MFUnitTable >> baseUnitOf: aUnit [
	"The unit of the data that all units of this kind are converted with, such as `meter` for `mile`. A unit in which all base units cancel out, such as `meter-per-kilometer`, is answered as it is."

	| form |
	form := (self quantities includesKey: aUnit form)
		        ifTrue: [ aUnit form ]
		        ifFalse: [ aUnit reducedForm ].
	^ (form allSatisfy: [ :each | each isEmpty ])
		  ifTrue: [ aUnit ]
		  ifFalse: [ self unitNamed: (self nameOf: form) ]
]

{ #category : 'accessing' }
MFUnitTable >> currentNameFor: aString [
	"CLDR gave some units a better name, and keeps the old one."

	^ (data at: 'aliases') at: aString ifAbsent: [ aString ]
]

{ #category : 'accessing' }
MFUnitTable >> data: aDictionary [
	"The section `unitConversions` of the data."

	data := aDictionary
]

{ #category : 'reading' }
MFUnitTable >> factorNamed: aString [
	"A unit in a product, or nil. A scale has no factor, so it cannot stand there."

	| unit |
	unit := (self simpleUnitNamed: aString) ifNil: [ (self unitWithPrefixNamed: aString) ifNil: [ self numberNamed: aString ] ].
	^ (unit isNotNil and: [ unit scale isNil ])
		  ifTrue: [ unit ]
		  ifFalse: [ nil ]
]

{ #category : 'initialization' }
MFUnitTable >> initialize [

	super initialize.
	units := Dictionary new
]

{ #category : 'private' }
MFUnitTable >> nameOf: aForm [
	"The base units in the order in which CLDR lists them."

	| names |
	names := aForm collect: [ :powers |
			         '-' join: ((powers keys sorted: [ :a :b | (self rankOf: a) <= (self rankOf: b) ]) collect: [ :each |
					          (self prefixForPower: (powers at: each)) , each ]) ].
	^ names second ifEmpty: [ names first ] ifNotEmpty: [ :below |
			  names first ifEmpty: [ 'per-' , below ] ifNotEmpty: [ :above |
					  '{1}-per-{2}' format: {
							  above.
							  below } ] ]
]

{ #category : 'private' }
MFUnitTable >> numberFrom: aString [
	"A number of the data, such as `1000` or `381/1250`."

	| parts |
	parts := (aString splitOn: $/) collect: [ :each | each asInteger ].
	^ parts size = 1
		  ifTrue: [ parts first ]
		  ifFalse: [ parts first / parts second ]
]

{ #category : 'reading' }
MFUnitTable >> numberNamed: aString [
	"A number in a name, as in `liter-per-100-kilometer` and `part-per-1e6`, or nil."

	| number |
	number := MFDecimal readFrom: aString.
	(number isNil or: [ number isNegative or: [ number magnitude isZero ] ]) ifTrue: [ ^ nil ].
	^ MFUnit new
		  factor: number magnitude;
		  systems: #( 'metric' 'uksystem' 'ussystem' );
		  yourself
]

{ #category : 'reading' }
MFUnitTable >> powerNamed: aString [

	aString = 'square' ifTrue: [ ^ 2 ].
	aString = 'cubic' ifTrue: [ ^ 3 ].
	^ ((aString beginsWith: 'pow') and: [ aString size > 3 and: [ (aString allButFirst: 3) isAllDigits ] ])
		  ifTrue: [ (aString allButFirst: 3) asInteger max: 1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private' }
MFUnitTable >> prefixForPower: anInteger [

	anInteger = 1 ifTrue: [ ^ '' ].
	anInteger = 2 ifTrue: [ ^ 'square-' ].
	anInteger = 3 ifTrue: [ ^ 'cubic-' ].
	^ 'pow{1}-' format: { anInteger }
]

{ #category : 'quantities' }
MFUnitTable >> quantities [
	"What each combination of base units measures."

	^ quantities ifNil: [
			  quantities := Dictionary new.
			  (data at: 'quantities') do: [ :each | quantities at: (self readUnit: each first) form put: each second ].
			  quantities ]
]

{ #category : 'quantities' }
MFUnitTable >> quantityOf: aUnit [
	"What a unit measures, such as `length`, or nil when CLDR has no name for it. An inverse such as `mile-per-gallon` measures the same."

	| forms |
	forms := {
		         aUnit form.
		         aUnit reducedForm }.
	forms do: [ :each |
			self quantities at: each ifPresent: [ :found | ^ found ].
			self quantities at: each reversed ifPresent: [ :found | ^ found ] ].
	^ nil
]

{ #category : 'private' }
MFUnitTable >> rankOf: aString [

	^ (data at: 'quantities') detectIndex: [ :each | each first = aString ] ifNone: [ (data at: 'quantities') size + 1 ]
]

{ #category : 'reading' }
MFUnitTable >> readFrom: anInteger in: words do: aBlock [
	"Evaluate aBlock with the unit whose name begins at a word. Answer where the next one begins."

	words size to: anInteger by: -1 do: [ :end |
			(self factorNamed: ('-' join: (words copyFrom: anInteger to: end))) ifNotNil: [ :unit |
					aBlock value: unit.
					^ end + 1 ] ].
	^ self unknownUnit: ('-' join: words)
]

{ #category : 'reading' }
MFUnitTable >> readUnit: aString [
	"The parts of a name have hyphens between them, and a part can have hyphens too. So the longest name that is known comes first."

	| result words index sign |
	words := aString splitOn: $-.
	(self simpleUnitNamed: aString) ifNotNil: [ :unit | ^ unit ].
	result := MFUnit new.
	index := sign := 1.
	[ index <= words size ] whileTrue: [
			(words at: index) = 'per'
				ifTrue: [
						sign := -1.
						index := index + 1 ]
				ifFalse: [
						| power |
						power := self powerNamed: (words at: index).
						power > 1 ifTrue: [ index := index + 1 ].
						index := self readFrom: index in: words do: [ :unit | result multiplyBy: unit power: power * sign ] ] ].
	words last = 'per' ifTrue: [ self unknownUnit: aString ].
	^ result
]

{ #category : 'reading' }
MFUnitTable >> simpleUnitNamed: aString [
	"A unit that CLDR has under this name, or nil."

	| record unit |
	record := (data at: 'units') at: aString ifAbsent: [ ^ nil ].
	unit := MFUnit new.
	(record at: 'base') = aString
		ifTrue: [ unit numerator at: aString put: 1 ]
		ifFalse: [ unit multiplyBy: (self readUnit: (record at: 'base')) power: 1 ].
	record
		at: 'factor' ifPresent: [ :text | unit factor: (self numberFrom: text) ];
		at: 'offset' ifPresent: [ :text | unit offset: (self numberFrom: text) ];
		at: 'scale' ifPresent: [ :name | unit scale: (((data at: 'scales') at: name) collect: [ :text | self numberFrom: text ]) ].
	unit systems: (record at: 'systems').
	^ unit
]

{ #category : 'accessing' }
MFUnitTable >> unitNamed: aString [
	"Signal an error for a name that has an unknown part."

	^ units at: aString ifAbsentPut: [
			  | unit |
			  unit := self readUnit: (self currentNameFor: aString).
			  unit
				  name: aString;
				  quantity: (self quantityOf: unit);
				  yourself ]
]

{ #category : 'reading' }
MFUnitTable >> unitWithPrefixNamed: aString [
	"A unit such as `megawatt`, or nil."

	(data at: 'prefixes') keysAndValuesDo: [ :prefix :text |
			(aString beginsWith: prefix) ifTrue: [
					(self simpleUnitNamed: (aString allButFirst: prefix size)) ifNotNil: [ :unit |
							^ unit
								  factor: unit factor * (self numberFrom: text);
								  yourself ] ] ].
	^ nil
]

{ #category : 'accessing' }
MFUnitTable >> unitsNamed: aString [
	"The units of a name such as `foot-and-inch`, the largest first."

	^ (aString splitOn: '-and-') collect: [ :each | self unitNamed: each ] as: Array
]

{ #category : 'private' }
MFUnitTable >> unknownUnit: aString [

	^ MFError signal: ('The unit {1} is not known' format: { aString })
]

{ #category : 'accessing' }
MFUnitTable >> writtenNameFor: aString [
	"The name under which the languages have the unit. The age of a person is in years, as all other times."

	| name |
	name := self currentNameFor: aString.
	^ (data at: 'names') at: name ifAbsent: [ name ]
]
