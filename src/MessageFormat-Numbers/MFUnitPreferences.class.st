"
I say which unit fits a reader. That depends on the usage, such as `road` or `person-height`, on the amount and on the region of the language:

```
| kilometer |
kilometer := MFUnitTable current unitNamed: 'kilometer'.
((MFUnitPreferences on: (MFLocale named: 'en-US')) preferenceFor: 100 of: kilometer usage: 'road') units first name
"""">>> 'mile'""""
```

The reader can have a choice of their own, in the name of the locale. The first of these that says something counts:

- `-u-mu-celsius` asks for a scale of temperature.
- `-u-ms-metric`, `-u-ms-ussystem` and `-u-ms-uksystem` ask for a system. It replaces the units of the region when one of them does not belong to it.
- `-u-rg-gbzzzz` asks for the units of another region.

The rules are the ones of LDML, part 6.
"
Class {
	#name : 'MFUnitPreferences',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'table'
	],
	#category : 'MessageFormat-Numbers-Units',
	#package : 'MessageFormat-Numbers',
	#tag : 'Units'
}

{ #category : 'instance creation' }
MFUnitPreferences class >> on: aLocale [

	^ self new
		  locale: aLocale;
		  yourself
]

{ #category : 'private' }
MFUnitPreferences >> currentNameFor: aUsage [

	^ (locale data supplementalAt: 'unitUsageAliases') at: aUsage ifAbsent: [ aUsage ]
]

{ #category : 'testing' }
MFUnitPreferences >> knowsUsage: aUsage [
	"Whether CLDR has the usage, or a wider one, for any quantity."

	^ (locale data supplementalAt: 'unitPreferences') anySatisfy: [ :usages | self usages: usages include: aUsage ]
]

{ #category : 'testing' }
MFUnitPreferences >> knowsUsage: aUsage for: aUnit [
	"Whether the usage makes sense for what the unit measures. A road has a length, and no volume."

	| usages |
	usages := (locale data supplementalAt: 'unitPreferences') at: (table quantityOf: aUnit) ifAbsent: [ ^ aUsage = 'default' ].
	^ self usages: usages include: aUsage
]

{ #category : 'accessing' }
MFUnitPreferences >> locale: aLocale [

	locale := aLocale.
	table := MFUnitTable on: aLocale data
]

{ #category : 'private' }
MFUnitPreferences >> onlyUnit: aUnit [

	^ MFUnitPreference new
		  units: { aUnit };
		  yourself
]

{ #category : 'accessing' }
MFUnitPreferences >> preferenceFor: aNumber of: aUnit usage: aUsage [
	"The units for an amount. A number that is not finite has the largest units, except where infinity becomes zero: liters per kilometer in miles per gallon."

	| ranked |
	ranked := self preferencesFor: aUnit usage: aUsage.
	(aNumber isNaN or: [ aNumber isInfinite and: [ (aUnit isInverseOf: ranked first units first) not ] ]) ifTrue: [ ^ ranked first ].
	^ ranked detect: [ :each | each fits: aNumber of: aUnit ] ifNone: [ ranked last ]
]

{ #category : 'accessing' }
MFUnitPreferences >> preferencesFor: aUnit usage: aUsage [
	"The preferences for all amounts, the largest units first. A quantity without preferences has its base unit."

	| regions |
	self temperatureUnit ifNotNil: [ :own | (aUnit isConvertibleTo: own) ifTrue: [ ^ { (self onlyUnit: own) } ] ].
	regions := self regionsFor: (table quantityOf: aUnit) usage: aUsage.
	^ regions ifEmpty: [ { (self onlyUnit: (table baseUnitOf: aUnit)) } ] ifNotEmpty: [ self rankedIn: regions ]
]

{ #category : 'private' }
MFUnitPreferences >> rankedFor: aRegion in: regions [
	"Without a limit a unit serves from one on, and the last one for all that is less."

	| lines |
	lines := regions at: aRegion ifAbsent: [ regions at: '001' ].
	^ lines withIndexCollect: [ :line :index |
			  MFUnitPreference new
				  units: (table unitsNamed: line first);
				  least: (line second
						   ifNil: [
								   index = lines size
									   ifTrue: [ 0 ]
									   ifFalse: [ 1 ] ]
						   ifNotNil: [ :text | table numberFrom: text ]);
				  step: line third;
				  yourself ]
]

{ #category : 'private' }
MFUnitPreferences >> rankedIn: regions [
	"What the region of the reader has, or the system that the reader asks for."

	| ranked |
	ranked := self rankedFor: self region in: regions.
	self systemAndRegion ifNotNil: [ :pair |
		(ranked allSatisfy: [ :each | each belongsTo: pair first ]) ifFalse: [ ranked := self rankedFor: pair second in: regions ] ].
	^ ranked
]

{ #category : 'private' }
MFUnitPreferences >> region [
	"The region whose units count. Of the extension `rg` only the first two letters matter here: the rest names a part of the country."

	| override |
	override := ((locale id keywordAt: 'rg') ifNil: [ '' ]) asUppercase.
	(override size > 2 and: [ (locale data supplementalAt: 'hours') includesKey: (override first: 2) ]) ifTrue: [
		^ override first: 2 ].
	^ locale fullId region ifNil: [ '001' ]
]

{ #category : 'private' }
MFUnitPreferences >> regionsFor: aQuantity usage: aUsage [
	"The preferences by region. A usage that CLDR does not have is part of a wider one: `road-sign` of `road`, and all of `default`."

	| usages usage |
	usages := (locale data supplementalAt: 'unitPreferences') at: aQuantity ifAbsent: [ ^ Dictionary new ].
	usage := self currentNameFor: aUsage.
	[ usages includesKey: usage ] whileFalse: [
			usage := (usage includes: $-)
				         ifTrue: [ usage copyUpToLast: $- ]
				         ifFalse: [ 'default' ] ].
	^ usages at: usage
]

{ #category : 'private' }
MFUnitPreferences >> systemAndRegion [
	"The system of the extension `ms`, and the region that stands for it. Or nil."

	| system |
	system := (locale id keywordAt: 'ms') ifNil: [ ^ nil ].
	^ {
		  #( 'metric' '001' ).
		  #( 'ussystem' 'US' ).
		  #( 'uksystem' 'GB' ) } detect: [ :each | each first = system ] ifNone: [ nil ]
]

{ #category : 'accessing' }
MFUnitPreferences >> table [

	^ table
]

{ #category : 'private' }
MFUnitPreferences >> temperatureUnit [
	"The unit of the locale extension `mu`, or nil. Its values have at most 8 letters."

	| name |
	name := (locale id keywordAt: 'mu') ifNil: [ ^ nil ].
	name = 'fahrenhe' ifTrue: [ name := 'fahrenheit' ].
	^ (#( 'celsius' 'fahrenheit' 'kelvin' ) includes: name)
		  ifTrue: [ table unitNamed: name ]
		  ifFalse: [ nil ]
]

{ #category : 'private' }
MFUnitPreferences >> usages: aDictionary include: aUsage [

	| usage |
	usage := self currentNameFor: aUsage.
	^ aDictionary keys anySatisfy: [ :each | usage = each or: [ each ~= 'default' and: [ usage beginsWith: each , '-' ] ] ]
]
