"
I read what the library needs for one locale from the files of cldr-json, and give it shorter names. What no function of a message can use stays out: intervals, names of cities, grammatical cases of units, forms for other software.
"
Class {
	#name : 'MFLocaleDataReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'name',
		'rootSystems'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'reading' }
MFLocaleDataReader >> appendNames [
	"The words for the place `{2}` of the append patterns: `2026 (day: 3)`. No format can lack the other fields that have such a pattern."

	| fields |
	fields := (self read: 'dateFields.json' in: 'cldr-dates-full') at: 'dates' at: 'fields'.
	^ {
		  ('Day' -> (fields at: 'day' at: 'displayName')).
		  ('Month' -> (fields at: 'month' at: 'displayName')) } asDictionary
]

{ #category : 'private' }
MFLocaleDataReader >> at: keys in: aDictionary [
	"Follow keys down into nested dictionaries."

	^ keys inject: aDictionary into: [ :dictionary :key | dictionary at: key ]
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> availableFormats: aDictionary [
	"Skeletons with a plural (`yw-count-one`), and the ones that write the day as an ordinal, serve no function of a message."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			((key includes: $-) or: [ (key includesSubstring: 'ddd') or: [ key includes: $Q ] ]) ifFalse: [
				result at: key put: (self patternIn: value) ] ].
	^ result
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> compact: aDictionary [
	"The key `1000-count-one` becomes `1000-one`."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
		result at: ((key copyReplaceAll: '-count' with: '') copyReplaceAll: '-alt-alphaNextToNumber' with: '-alpha') put: value ].
	^ result
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> contexts: aDictionary keys: keys [
	"Names of months, days or parts of the day, for each context and width. With keys, the names are an array in their order."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :context :widths |
			| own |
			own := Dictionary new.
			widths keysAndValuesDo: [ :width :names |
					own at: width put: (keys
							 ifNil: [ (names associations reject: [ :each | each key includes: $- ]) asDictionary ]
							 ifNotNil: [ keys collect: [ :key | names at: key ] as: Array ]) ].
			result at: context put: own ].
	^ result
]

{ #category : 'private' }
MFLocaleDataReader >> copy: keys of: aDictionary [
	"Pick keys, given as pairs of the name in the release and the name in our files."

	| result |
	result := Dictionary new.
	keys do: [ :pair | aDictionary at: pair first ifPresent: [ :value | result at: pair second put: value ] ].
	^ result
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> currencies [
	"The symbol of a currency is left out when it is the code of the currency."

	| result |
	result := Dictionary new.
	((self read: 'currencies.json' in: 'cldr-numbers-full') at: 'numbers' at: 'currencies') keysAndValuesDo: [ :code :currency |
			| own |
			own := self pluralForms: 'displayName-count-' of: currency.
			own addAll: (self
					 copy: #( #( 'symbol' 'symbol' ) #( 'symbol-alt-narrow' 'narrow' ) #( 'displayName' 'name' ) #( 'pattern' 'pattern' )
						    #( 'decimal' 'decimal' ) #( 'group' 'group' ) )
					 of: currency).
			(own at: 'symbol' ifAbsent: [ nil ]) = code ifTrue: [ own removeKey: 'symbol' ].
			own ifNotEmpty: [ result at: code put: own ] ].
	^ result
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> currency: aDictionary [

	| result |
	result := self
		          copy: #( #( 'standard' 'standard' ) #( 'standard-alphaNextToNumber' 'standard-alpha' )
			             #( 'standard-noCurrency' 'standard-none' ) #( 'accounting' 'accounting' ) #( 'accounting-alphaNextToNumber'
			                'accounting-alpha' ) #( 'accounting-noCurrency' 'accounting-none' )
			             #( 'currencyPatternAppendISO' 'iso' ) )
		          of: aDictionary.
	aDictionary at: 'short' ifPresent: [ :short | result at: 'short' put: (self compact: (short at: 'standard')) ].
	result at: 'names' put: (self pluralForms: 'unitPattern-count-' of: aDictionary).
	#( #( 'beforeCurrency' 'before' ) #( 'afterCurrency' 'after' ) ) do: [ :pair |
			| spacing |
			spacing := aDictionary at: 'currencySpacing' at: pair first.
			result at: pair second put: {
					(spacing at: 'currencyMatch').
					(spacing at: 'surroundingMatch').
					(spacing at: 'insertBetween') } ].
	^ result
]

{ #category : 'reading' }
MFLocaleDataReader >> dateRanges [
	"How two dates are joined, and the patterns of a range under a skeleton and the letter of the greatest difference. The patterns called intervalFormatRanges are left out: LDML says that they serve to make examples only."

	| formats patterns |
	formats := self
		           at: #( 'dates' 'calendars' 'gregorian' 'dateTimeFormats' 'intervalFormats' )
		           in: (self read: 'ca-gregorian.json' in: 'cldr-dates-full').
	patterns := Dictionary new.
	formats keysAndValuesDo: [ :key :value |
			(key beginsWith: 'intervalFormat') ifFalse: [
				patterns at: key put: ((value associations reject: [ :each | each key includes: $- ]) as: Dictionary) ] ].
	^ Dictionary new
		  at: 'fallback' put: (formats at: 'intervalFormatFallback');
		  at: 'patterns' put: patterns;
		  yourself
]

{ #category : 'reading' }
MFLocaleDataReader >> dates [

	| calendar formats |
	calendar := self at: #( 'dates' 'calendars' 'gregorian' ) in: (self read: 'ca-gregorian.json' in: 'cldr-dates-full').
	formats := calendar at: 'dateTimeFormats'.
	^ Dictionary new
		  at: 'months' put: (self contexts: (calendar at: 'months') keys: ((1 to: 12) collect: [ :each | each asString ]));
		  at: 'days' put: (self contexts: (calendar at: 'days') keys: #( 'sun' 'mon' 'tue' 'wed' 'thu' 'fri' 'sat' ));
		  at: 'periods' put: (self contexts: (calendar at: 'dayPeriods') keys: nil);
		  at: 'eras' put: (self eras: (calendar at: 'eras'));
		  at: 'date' put: (self lengths: (calendar at: 'dateFormats'));
		  at: 'dateSkeletons' put: (self lengths: (calendar at: 'dateSkeletons'));
		  at: 'time' put: (self lengths: (calendar at: 'timeFormats'));
		  at: 'both' put: (self lengths: formats);
		  at: 'atTime' put: (self lengths: (calendar at: 'dateTimeFormats-atTime' at: 'standard'));
		  at: 'available' put: (self availableFormats: (formats at: 'availableFormats'));
		  at: 'append' put: (formats at: 'appendItems');
		  at: 'appendNames' put: self appendNames;
		  yourself
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> eras: aDictionary [

	| result |
	result := Dictionary new.
	#( #( 'eraNames' 'wide' ) #( 'eraAbbr' 'abbreviated' ) #( 'eraNarrow' 'narrow' ) ) do: [ :pair |
			result at: pair second put: {
					(aDictionary at: pair first at: '0').
					(aDictionary at: pair first at: '1') } ].
	^ result
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> lengths: aDictionary [
	"The four lengths. In old releases a value can be a dictionary with the pattern and its digits."

	| result |
	result := Dictionary new.
	#( 'full' 'long' 'medium' 'short' ) do: [ :length | result at: length put: (self patternIn: (aDictionary at: length)) ].
	^ result
]

{ #category : 'reading' }
MFLocaleDataReader >> lists [
	"By type and width. In CLDR the list with `and` is called standard."

	| patterns result |
	patterns := (self read: 'listPatterns.json' in: 'cldr-misc-full') at: 'listPatterns'.
	result := Dictionary new.
	#( #( 'and' 'standard' ) #( 'or' 'or' ) #( 'unit' 'unit' ) ) do: [ :type |
			result
				at: type first
				put: (Dictionary newFromPairs: (#( #( 'long' '' ) #( 'short' '-short' ) #( 'narrow' '-narrow' ) ) flatCollect: [ :width |
								  {
									  width first.
									  (patterns at: 'listPattern-type-' , type second , width second) } ])) ].
	^ result
]

{ #category : 'accessing' }
MFLocaleDataReader >> name: aString [

	name := aString
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> namesOfZones: aDictionary prefix: aString [
	"The identifiers of zones are nested: `America`, `Argentina`, `Ushuaia`."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
		value isDictionary ifTrue: [
			| names |
			names := self widthsOf: value.
			names
				ifNotEmpty: [ result at: aString , key put: names ]
				ifEmpty: [
					result addAll: (self namesOfZones: value prefix: ('{1}{2}/' format: {
									 aString.
									 key })) ] ] ].
	^ result
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> numbers [

	| numbers result |
	numbers := (self read: 'numbers.json' in: 'cldr-numbers-full') at: 'numbers'.
	result := Dictionary new.
	result
		at: 'system' put: (numbers at: 'defaultNumberingSystem');
		at: 'minimumGroupingDigits' put: (numbers at: 'minimumGroupingDigits') asInteger;
		at: 'otherSystems' put: (numbers at: 'otherNumberingSystems').
	result addAll: rootSystems.
	numbers keys select: [ :key | key beginsWith: 'symbols-numberSystem-' ] thenDo: [ :key |
			| system |
			system := key allButFirst: 'symbols-numberSystem-' size.
			result at: system put: (self system: system of: numbers) ].
	^ result
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> patternIn: aValue [

	^ aValue isDictionary
		  ifTrue: [ aValue at: '_value' ]
		  ifFalse: [ aValue ]
]

{ #category : 'private' }
MFLocaleDataReader >> pluralForms: aPrefix of: aDictionary [
	"The values of the keys that are aPrefix and a plural category, without grammatical cases."

	| result |
	result := Dictionary new.
	#( 'zero' 'one' 'two' 'few' 'many' 'other' '0' '1' ) do: [ :category |
		aDictionary at: aPrefix , category ifPresent: [ :value | result at: category put: value ] ].
	^ result
]

{ #category : 'private' }
MFLocaleDataReader >> read: aFileName in: aPackageName [

	^ (source / aPackageName / 'main' / name / aFileName readStreamDo: [ :stream | STONJSON fromStream: stream ]) at: 'main' at: name
]

{ #category : 'reading - relative times' }
MFLocaleDataReader >> relativeForms: aDictionary [
	"`-1`, `0` and `1` are the words, such as yesterday. `past` and `future` have the patterns by plural category."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			(key beginsWith: 'relative-type-') ifTrue: [ result at: (key allButFirst: 'relative-type-' size) put: value ].
			(key beginsWith: 'relativeTime-type-') ifTrue: [
				result at: (key allButFirst: 'relativeTime-type-' size) put: (self pluralForms: 'relativeTimePattern-count-' of: value) ] ].
	^ result
]

{ #category : 'reading - relative times' }
MFLocaleDataReader >> relativeTimes [
	"By width and unit. The files also have days of the week, such as last Monday, which no function asks for."

	| fields result |
	fields := (self read: 'dateFields.json' in: 'cldr-dates-full') at: 'dates' at: 'fields'.
	result := Dictionary new.
	#( #( 'long' '' ) #( 'short' '-short' ) #( 'narrow' '-narrow' ) ) do: [ :width |
			| own |
			own := Dictionary new.
			#( 'year' 'quarter' 'month' 'week' 'day' 'hour' 'minute' 'second' ) do: [ :unit |
				own at: unit put: (self relativeForms: (fields at: unit , width second)) ].
			result at: width first put: own ].
	^ result
]

{ #category : 'accessing' }
MFLocaleDataReader >> rootSystems: aDictionary [
	"The numbering systems of the root, for a locale whose files do not have them."

	rootSystems := aDictionary
]

{ #category : 'reading' }
MFLocaleDataReader >> sections [

	^ Dictionary new
		  at: 'numbers' put: self numbers;
		  at: 'currencies' put: self currencies;
		  at: 'dates' put: self dates;
		  at: 'dateRanges' put: self dateRanges;
		  at: 'zones' put: self zones;
		  at: 'units' put: self units;
		  at: 'relativeTimes' put: self relativeTimes;
		  at: 'lists' put: self lists;
		  yourself
]

{ #category : 'accessing' }
MFLocaleDataReader >> source: aFileReference [

	source := aFileReference
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> symbols: aDictionary [

	^ (aDictionary associations
		  reject: [ :each | (each key includesSubstring: '-alt-') or: [ #( 'list' 'timeSeparator' ) includes: each key ] ]
		  thenCollect: [ :each | each ]) asDictionary
]

{ #category : 'reading - numbers' }
MFLocaleDataReader >> system: aString of: numbers [

	| currency decimal |
	currency := numbers at: 'currencyFormats-numberSystem-' , aString.
	decimal := numbers at: 'decimalFormats-numberSystem-' , aString.
	^ Dictionary new
		  at: 'symbols' put: (self symbols: (numbers at: 'symbols-numberSystem-' , aString));
		  at: 'decimal' put: (decimal at: 'standard');
		  at: 'long' put: (self compact: (decimal at: 'long' at: 'decimalFormat'));
		  at: 'short' put: (self compact: (decimal at: 'short' at: 'decimalFormat'));
		  at: 'percent' put: (numbers at: 'percentFormats-numberSystem-' , aString at: 'standard');
		  at: 'scientific' put: (numbers at: 'scientificFormats-numberSystem-' , aString at: 'standard');
		  at: 'currency' put: (self currency: currency);
		  at: 'range' put: (numbers at: 'miscPatterns-numberSystem-' , aString at: 'range');
		  yourself
]

{ #category : 'reading - units' }
MFLocaleDataReader >> units [
	"The kind of a unit is a part of its name in the release: `length-meter`. No name needs it."

	| units result |
	units := (self read: 'units.json' in: 'cldr-units-full') at: 'units'.
	result := Dictionary new.
	#( 'long' 'short' 'narrow' ) do: [ :width |
			| own |
			own := Dictionary new.
			(units at: width) keysAndValuesDo: [ :key :unit |
					| forms |
					forms := self pluralForms: 'unitPattern-count-' of: unit.
					forms ifNotEmpty: [
							unit at: 'perUnitPattern' ifPresent: [ :pattern | forms at: 'per' put: pattern ].
							own at: (key copyAfter: $-) put: forms ] ].
			own at: 'per' put: (self at: { width. 'per'. 'compoundUnitPattern' } in: units).
			result at: width put: own ].
	^ result
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> widthsOf: aZone [
	"The names for standard time and for daylight time. No function of a message writes the generic name."

	| result |
	result := Dictionary new.
	#( 'long' 'short' ) do: [ :width |
		aZone at: width ifPresent: [ :names |
			| own |
			own := self copy: #( #( 'standard' 'standard' ) #( 'daylight' 'daylight' ) ) of: names.
			own ifNotEmpty: [ result at: width put: own ] ] ].
	^ result
]

{ #category : 'reading - dates' }
MFLocaleDataReader >> zones [
	"The names of zones that have one of their own, and of the groups of zones that CLDR calls metazones."

	| names result |
	names := (self read: 'timeZoneNames.json' in: 'cldr-dates-full') at: 'dates' at: 'timeZoneNames'.
	result := self copy: #( #( 'hourFormat' 'hours' ) #( 'gmtFormat' 'gmt' ) #( 'gmtZeroFormat' 'gmtZero' ) ) of: names.
	result
		at: 'groups' put: (self namesOfZones: (names at: 'metazone' ifAbsent: [ Dictionary new ]) prefix: '');
		at: 'zones' put: (self namesOfZones: (names at: 'zone' ifAbsent: [ Dictionary new ]) prefix: '').
	^ result
]
