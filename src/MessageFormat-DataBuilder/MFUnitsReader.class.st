"
I read how units are converted, and which units a region prefers for a usage. Both are in `units.xml` of CLDR. cldr-json has them too, but without the steps of rounding of the preferences.

CLDR writes factors as expressions such as `ft_to_m*5280`. I compute them, and keep them as exact fractions:

```
(MFUnitsReader new source: '<unitConstant constant=""ft_to_m"" value=""0.3048""/>') fractionTextFor: 'ft_to_m/12'
"">>> '127/5000'""
```

The Beaufort scale has no factor, and `units.xml` only says that it is special. Its table is in the source of `UnitConverter`, a class of the tools of CLDR.
"
Class {
	#name : 'MFUnitsReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'scaleSource',
		'constants',
		'rootSource'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'private' }
MFUnitsReader >> attributesIn: aString [
	"The attributes of one element, such as `factor='1852' systems='si'`."

	| result stream name |
	result := Dictionary new.
	stream := aString readStream.
	[
		name := (stream upTo: $=) trimBoth.
		stream atEnd ] whileFalse: [ result at: name put: (stream upTo: stream next) ].
	^ result
]

{ #category : 'reading' }
MFUnitsReader >> beaufort [
	"The least wind of each degree, in meters per second. The last value closes the highest degree. A line is `Rational.of(""0.3""), // 1`."

	| stream |
	stream := scaleSource readStream.
	stream upToAll: 'minMetersPerSecForBeaufort = {'.
	^ (stream upTo: $}) lines
		  select: [ :each | each includesSubstring: 'Rational.of' ]
		  thenCollect: [ :each | (each copyAfter: $") copyUpTo: $" ]
]

{ #category : 'private' }
MFUnitsReader >> checkRegion: aString [
	"The library looks for the region of the reader, then for the world. A part of the world, such as 150 for Europe, would need the tree of the regions."

	(aString size = 2 or: [ aString = '001' ]) ifFalse: [
		MFError signal: ('The region {1} of the preferences is not read' format: { aString }) ].
	^ aString
]

{ #category : 'computing' }
MFUnitsReader >> constants [

	^ constants ifNil: [ constants := self valuesOf: 'unitConstant' at: 'constant' to: 'value' ]
]

{ #category : 'reading' }
MFUnitsReader >> conversions [

	^ Dictionary new
		  at: 'units' put: self units;
		  at: 'prefixes' put: self prefixes;
		  at: 'quantities' put: self quantities;
		  at: 'aliases' put: (self valuesOf: 'unitAlias' at: 'type' to: 'replacement');
		  at: 'names' put: self names;
		  at: 'scales' put: (Dictionary with: 'beaufort' -> (self beaufort collect: [ :each | self fractionTextFor: each ]));
		  yourself
]

{ #category : 'private' }
MFUnitsReader >> elementsNamed: aName do: aBlock [

	self elementsNamed: aName in: source do: aBlock
]

{ #category : 'private' }
MFUnitsReader >> elementsNamed: aName in: aString do: aBlock [
	"Evaluate aBlock with the attributes and the content of each element. An element that ends with `/>` has no content."

	| stream tag |
	stream := aString readStream.
	[
		stream upToAll: ('<{1} ' format: { aName }).
		stream atEnd ] whileFalse: [
			tag := stream upTo: $>.
			aBlock value: (self attributesIn: tag) value: (tag last = $/
					 ifTrue: [ '' ]
					 ifFalse: [ stream upToAll: ('</{1}>' format: { aName }) ]) ]
]

{ #category : 'computing' }
MFUnitsReader >> fractionTextFor: aString [
	"The exact value of an expression, such as `381/1250` or `1000`."

	| value |
	value := self valueOf: aString.
	^ value isInteger
		  ifTrue: [ value printString ]
		  ifFalse: [
				  '{1}/{2}' format: {
						  value numerator.
						  value denominator } ]
]

{ #category : 'reading' }
MFUnitsReader >> names [
	"The units that are written with the name of another one, such as `year-person` with the one of `year`. The root says so with an alias. The names there begin with a category: `duration-year`."

	| result |
	result := Dictionary new.
	self elementsNamed: 'unit' in: rootSource do: [ :unit :content |
			self elementsNamed: 'alias' in: content do: [ :alias :none |
					((alias at: 'path') beginsWith: '../unit[') ifTrue: [
						result at: ((unit at: 'type') copyAfter: $-) put: ((((alias at: 'path') copyAfter: $') copyUpTo: $') copyAfter: $-) ] ] ].
	^ result
]

{ #category : 'reading' }
MFUnitsReader >> preferences [
	"For each quantity, usage and region the units from the largest to the smallest: the name, the least amount for which it is used, and the step of rounding. The last two are nil when CLDR says nothing."

	| result |
	result := Dictionary new.
	self elementsNamed: 'unitPreferences' do: [ :each :content |
			| regions |
			regions := (result at: (each at: 'category') ifAbsentPut: [ Dictionary new ])
				           at: (each at: 'usage')
				           ifAbsentPut: [ Dictionary new ].
			self elementsNamed: 'unitPreference' in: content do: [ :preference :unit |
					((preference at: 'regions') substrings: ' ') do: [ :region |
							regions at: (self checkRegion: region) put: (regions at: region ifAbsent: [ #(  ) ]) , { {
									unit trimBoth.
									(preference at: 'geq' ifPresent: [ :text | self fractionTextFor: text ] ifAbsent: [ nil ]).
									(preference at: 'skeleton' ifPresent: [ :text | self stepIn: text ] ifAbsent: [ nil ]) } } ] ] ].
	^ result
]

{ #category : 'reading' }
MFUnitsReader >> prefixes [

	| result |
	result := Dictionary new.
	self elementsNamed: 'unitPrefix' do: [ :each :content |
			| power |
			power := each
				         at: 'power10'
				         ifPresent: [ :text | 10 raisedTo: text asInteger ]
				         ifAbsent: [ 2 raisedTo: (each at: 'power2') asInteger ].
			result at: (each at: 'type') put: (power isInteger
					 ifTrue: [ power printString ]
					 ifFalse: [ '1/{1}' format: { power denominator } ]) ].
	^ result
]

{ #category : 'reading' }
MFUnitsReader >> quantities [
	"Pairs of a base unit and a quantity, such as `meter` and `length`. The base units of a product are written in this order."

	| result |
	result := OrderedCollection new.
	self elementsNamed: 'unitQuantity' do: [ :each :content |
			result add: {
					(each at: 'baseUnit').
					(each at: 'quantity') } ].
	^ result asArray
]

{ #category : 'accessing' }
MFUnitsReader >> rootSource: aString [
	"The text of `root.xml`."

	rootSource := self withoutComments: aString
]

{ #category : 'accessing' }
MFUnitsReader >> scaleSource: aString [
	"The text of `UnitConverter.java` of the tools of CLDR."

	scaleSource := aString
]

{ #category : 'accessing' }
MFUnitsReader >> source: aString [
	"The text of `units.xml`."

	source := self withoutComments: aString
]

{ #category : 'private' }
MFUnitsReader >> stepIn: aString [
	"`precision-increment/50` rounds to a multiple of 50. CLDR has no other kind today."

	(aString beginsWith: 'precision-increment/') ifFalse: [
		MFError signal: ('The rounding {1} of the preferences is not read' format: { aString }) ].
	^ (aString allButFirst: 'precision-increment/' size) asInteger
]

{ #category : 'private' }
MFUnitsReader >> systemsIn: aString [
	"The systems of the locale extension `ms`. Its metric system has also the units that CLDR calls adjacent."

	| names |
	names := (aString substrings: ' ') collect: [ :each |
			         each = 'metric_adjacent'
				         ifTrue: [ 'metric' ]
				         ifFalse: [ each ] ].
	^ #( 'metric' 'uksystem' 'ussystem' ) select: [ :each | names includes: each ]
]

{ #category : 'reading' }
MFUnitsReader >> units [
	"For each unit: the base unit, the systems that a reader can ask for, and what is not usual among a factor, an offset and the name of a scale."

	| result |
	result := Dictionary new.
	self elementsNamed: 'convertUnit' do: [ :each :content |
			| unit |
			unit := Dictionary new.
			unit
				at: 'base' put: (each at: 'baseUnit');
				at: 'systems' put: (self systemsIn: (each at: 'systems')).
			#( 'factor' 'offset' ) do: [ :name | each at: name ifPresent: [ :text | unit at: name put: (self fractionTextFor: text) ] ].
			each at: 'special' ifPresent: [ :name | unit at: 'scale' put: name ].
			result at: (each at: 'source') put: unit ].
	^ result
]

{ #category : 'reading' }
MFUnitsReader >> usageAliases [

	^ self valuesOf: 'usageAlias' at: 'type' to: 'replacement'
]

{ #category : 'computing' }
MFUnitsReader >> valueOf: aString [
	"The product comes before the division: `a/b*c` is a divided by b*c."

	| products |
	products := (aString splitOn: $/) collect: [ :product |
		            (product splitOn: $*) inject: 1 into: [ :result :each | result * (self valueOfFactor: each trimBoth) ] ].
	^ products allButFirst inject: products first into: [ :result :each | result / each ]
]

{ #category : 'computing' }
MFUnitsReader >> valueOfFactor: aString [
	"A number such as `6.02E+23`, or the name of a constant."

	| parts digits |
	aString first isDigit ifFalse: [ ^ self valueOf: (self constants at: aString) ].
	parts := aString splitOn: $E.
	digits := parts first splitOn: $..
	^ (Integer readFrom: ('' join: digits)) * (10 raisedTo: (digits size > 1
			    ifTrue: [ digits second size negated ]
			    ifFalse: [ 0 ]) + (parts size > 1
			    ifTrue: [ (parts second copyWithout: $+) asInteger ]
			    ifFalse: [ 0 ]))
]

{ #category : 'private' }
MFUnitsReader >> valuesOf: anElementName at: aKey to: anAttribute [

	| result |
	result := Dictionary new.
	self elementsNamed: anElementName do: [ :each :content | result at: (each at: aKey) put: (each at: anAttribute) ].
	^ result
]

{ #category : 'private' }
MFUnitsReader >> withoutComments: aString [

	| stream |
	stream := aString readStream.
	^ String streamContents: [ :result |
			  [ stream atEnd ] whileFalse: [
					  result nextPutAll: (stream upToAll: '<!--').
					  stream upToAll: '-->' ] ]
]
