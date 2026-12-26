"
I read what does not belong to one locale: the tree of the locales, plural rules, digits, currencies, hour cycles, time zones, and the tables of Unicode for the normal form C.
"
Class {
	#name : 'MFSupplementalDataReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'unicode',
		'names'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'reading - locales' }
MFSupplementalDataReader >> aliases [

	| all result |
	all := (self supplemental: 'aliases') at: 'metadata' at: 'alias'.
	result := Dictionary new.
	#( 'language' 'script' 'territory' ) do: [ :kind |
		result at: kind put: ((all at: kind , 'Alias') collect: [ :each | each at: '_replacement' ]) ].
	^ result
]

{ #category : 'private' }
MFSupplementalDataReader >> at: keys in: aDictionary [
	"Follow keys down into nested dictionaries."

	^ keys inject: aDictionary into: [ :dictionary :key | dictionary at: key ]
]

{ #category : 'reading' }
MFSupplementalDataReader >> calendarFilesDo: aBlock [
	"Evaluate aBlock with each calendar of the release and the name of its package."

	source directories do: [ :each |
			(each basename beginsWith: 'cldr-cal-') ifTrue: [
					(each / 'main' / 'und') files do: [ :file |
							aBlock
								value: (file basenameWithoutExtension allButFirst: 'ca-' size)
								value: ((each basename allButFirst: 'cldr-cal-' size) allButLast: '-full' size) ] ] ]
]

{ #category : 'reading' }
MFSupplementalDataReader >> calendarWithAlias: aName in: aDictionary [
	"The name in BCP 47 of the calendar that CLDR calls aName."

	^ aDictionary keys detect: [ :each |
		  (aDictionary at: each) isDictionary and: [ ((aDictionary at: each) at: '_alias' ifAbsent: [ nil ]) = aName ] ]
]

{ #category : 'reading' }
MFSupplementalDataReader >> calendars [
	"For each name of a calendar the one under which its data stand. The names are the ones of BCP 47: `gregory` for `gregorian`."

	| types result |
	result := { ('gregory' -> 'gregorian') } asDictionary.
	types := self at: #( 'keyword' 'u' 'ca' ) in: (self json: source / 'cldr-bcp47' / 'bcp47' / 'calendar.json').
	self calendarFilesDo: [ :type :name |
			result
				at: ((types includesKey: type)
						 ifTrue: [ type ]
						 ifFalse: [ self calendarWithAlias: type in: types ])
				put: name ].
	^ result
]

{ #category : 'private' }
MFSupplementalDataReader >> characters: aString [
	"A text from code points in hexadecimal, with spaces between them."

	^ (aString substrings: ' ') collect: [ :each | Character codePoint: (Integer readFrom: each base: 16) ] as: String
]

{ #category : 'reading - normal form' }
MFSupplementalDataReader >> combiningClasses [
	"For each class the characters that are in it."

	| result |
	result := Dictionary new.
	self unicodeDataDo: [ :fields |
			fields fourth = '0' ifFalse: [
				result at: fields fourth put: (result at: fields fourth ifAbsent: [ '' ]) , (self characters: fields first) ] ].
	^ result
]

{ #category : 'reading - normal form' }
MFSupplementalDataReader >> compositionExclusions [

	^ String streamContents: [ :stream |
			  (unicode / 'CompositionExclusions.txt') contents linesDo: [ :line |
					  | code |
					  code := (line copyUpTo: $#) trimBoth.
					  code ifNotEmpty: [ stream nextPutAll: (self characters: code) ] ] ]
]

{ #category : 'reading - numbers' }
MFSupplementalDataReader >> currencies [
	"For each currency: the fraction digits, the step of rounding, and the same two for cash."

	| result |
	result := Dictionary new.
	((self supplemental: 'currencyData') at: 'currencyData' at: 'fractions') keysAndValuesDo: [ :code :data |
			| digits rounding |
			digits := (data at: '_digits') asInteger.
			rounding := (data at: '_rounding') asInteger.
			result at: code put: {
					digits.
					rounding.
					(data at: '_cashDigits' ifPresent: [ :each | each asInteger ] ifAbsent: [ digits ]).
					(data at: '_cashRounding' ifPresent: [ :each | each asInteger ] ifAbsent: [ rounding ]) } ].
	^ result
]

{ #category : 'reading - normal form' }
MFSupplementalDataReader >> decompositions [
	"The canonical ones. The others have a word in angle brackets."

	| result |
	result := Dictionary new.
	self unicodeDataDo: [ :fields |
			((fields at: 6) isEmpty or: [ (fields at: 6) beginsWith: '<' ]) ifFalse: [
				result at: (self characters: fields first) put: (self characters: (fields at: 6)) ] ].
	^ result
]

{ #category : 'reading - numbers' }
MFSupplementalDataReader >> digits [

	^ (((self supplemental: 'numberingSystems') at: 'numberingSystems') associations
		  select: [ :each | (each value at: '_type') = 'numeric' ]
		  thenCollect: [ :each | each key -> (each value at: '_digits') ]) asDictionary
]

{ #category : 'reading' }
MFSupplementalDataReader >> eras [
	"The eras of Japan: the number under which CLDR has the name, the name for programs, and the first day as year, month and day. Old releases have no names for programs."

	| eras |
	eras := self at: #( 'calendarData' 'japanese' 'eras' ) in: (self supplemental: 'calendarData').
	^ (eras keys sorted: [ :a :b | a asInteger < b asInteger ]) collect: [ :key |
			  | era |
			  era := eras at: key.
			  {
				  key.
				  (era at: '_code' ifAbsent: [ nil ]) } , (((era at: '_start') substrings: '-') collect: [ :each | each asInteger ]) ]
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> firstWeekdays [
	"The day with which the week starts, where 1 is Sunday: the one of the world, and the ones of the regions that have another."

	| days world |
	days := self at: #( 'weekData' 'firstDay' ) in: (self supplemental: 'weekData').
	world := days at: '001'.
	^ (days associations
		   select: [ :each | (each key = '001' or: [ each value ~= world ]) and: [ (each key includes: $-) not ] ]
		   thenCollect: [ :each | each key -> (#( 'sun' 'mon' 'tue' 'wed' 'thu' 'fri' 'sat' ) indexOf: each value) ]) asDictionary
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> groupsIn: aDictionary prefix: aString [
	"For each zone the groups (metazones) that it was in: name, begin and end in UTC. A group without an end has a nil."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			value isDictionary
				ifTrue: [ result addAll: (self groupsIn: value prefix: ('{1}{2}/' format: { aString. key })) ]
				ifFalse: [
						result at: aString , key put: (value collect: [ :each |
									 | use |
									 use := each at: 'usesMetazone'.
									 {
										 (use at: '_mzone').
										 (use at: '_from' ifAbsent: [ nil ]).
										 (use at: '_to' ifAbsent: [ nil ]) } ]) ] ].
	^ result
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> hours [
	"For each region, or locale with a region: the preferred hour cycle, then all that are in use."

	| result |
	result := Dictionary new.
	((self supplemental: 'timeData') at: 'timeData') keysAndValuesDo: [ :key :data |
		result at: (key copyReplaceAll: '_' with: '-') put: { (data at: '_preferred') } , ((data at: '_allowed') substrings: ' ') ].
	^ result
]

{ #category : 'private' }
MFSupplementalDataReader >> json: aFileReference [

	^ aFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ]
]

{ #category : 'reading - locales' }
MFSupplementalDataReader >> likely [
	"Only for the languages that have data: for another one the root serves in any case."

	| languages |
	languages := names collect: [ :each | each copyUpTo: $- ] as: Set.
	^ (((self supplemental: 'likelySubtags') at: 'likelySubtags') associations
		  select: [ :each | languages includes: (each key copyUpTo: $-) ]
		  thenCollect: [ :each | each ]) asDictionary
]

{ #category : 'reading' }
MFSupplementalDataReader >> monthsOfUmmAlQura [
	"The lengths of the months of the Umm al-Qura calendar, which CLDR does not have. They come from the source of ICU, which the script fetches at a pinned version. There is a number for each year, and the first day is a Julian day number. The highest of 12 bits is the first month, and says that this month has 30 days. The comments between the numbers have braces too."

	| text textAfter |
	text := String lf join: ((self textOf: 'islamcal.cpp') lines reject: [ :each | each trimLeft beginsWith: '//' ]).
	textAfter := [ :prefix | text copyFrom: (text findString: prefix) + prefix size to: text size ].
	^ Dictionary new
		  at: 'firstYear' put: (textAfter value: 'UMALQURA_YEAR_START = ') asInteger;
		  at: 'firstDay'
		  put: (textAfter value: 'CIVIL_EPOC = ') asInteger + (textAfter value: 'static_cast<double>(year)) + ') asInteger;
		  at: 'years'
		  put:
			  ((((textAfter value: 'UMALQURA_MONTHLENGTH[] = {') copyUpTo: $}) allRegexMatches: '0x[0-9A-F]+') asArray collect: [ :each |
					   Integer readFrom: (each allButFirst: 2) base: 16 ]);
		  yourself
]

{ #category : 'accessing' }
MFSupplementalDataReader >> names: aCollection [

	names := aCollection
]

{ #category : 'reading - locales' }
MFSupplementalDataReader >> parents [

	^ (((self supplemental: 'parentLocales') at: 'parentLocales' at: 'parentLocale') associations
		  reject: [ :each | each key beginsWith: '_' ]
		  thenCollect: [ :each |
				  each key -> (each value = 'und'
					   ifTrue: [ 'root' ]
					   ifFalse: [ each value ]) ]) asDictionary
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> periods [
	"For each language the parts of the day: name, first hour and the hour after the last one. Noon and midnight have one hour."

	| result |
	result := Dictionary new.
	((self supplemental: 'dayPeriods') at: 'dayPeriodRuleSet') keysAndValuesDo: [ :locale :rules |
			| own |
			own := Dictionary new.
			rules keysAndValuesDo: [ :period :rule |
					own at: period put: (rule at: '_at' ifPresent: [ :at | { (at copyUpTo: $:) asInteger } ] ifAbsent: [
								 {
									 ((rule at: '_from') copyUpTo: $:) asInteger.
									 ((rule at: '_before') copyUpTo: $:) asInteger } ]) ].
			result
				at: (locale = 'und'
						 ifTrue: [ 'root' ]
						 ifFalse: [ locale ])
				put: own ].
	^ result
]

{ #category : 'reading' }
MFSupplementalDataReader >> pluralRanges [
	"For each language the plural categories of ranges, by a key such as `one-two`."

	| result |
	result := Dictionary new.
	((self supplemental: 'pluralRanges') at: 'plurals') keysAndValuesDo: [ :locale :ranges |
			result at: locale put: ((ranges associations collect: [ :each |
					  ((each key allButFirst: 'pluralRange-start-' size) copyReplaceAll: '-end-' with: '-') -> each value ]) as: Dictionary) ].
	^ result
]

{ #category : 'reading - locales' }
MFSupplementalDataReader >> rightToLeft [

	| scripts |
	scripts := (self json: source / 'cldr-core' / 'scriptMetadata.json') at: 'scriptMetadata'.
	^ (scripts keys select: [ :each | (scripts at: each at: 'rtl') = 'YES' ]) asArray sorted
]

{ #category : 'reading - numbers' }
MFSupplementalDataReader >> rulesOf: aFileName type: aType [
	"The rules without their samples. The category `other` has no rule."

	| result |
	result := Dictionary new.
	((self supplemental: aFileName) at: 'plurals-type-' , aType) keysAndValuesDo: [ :locale :rules |
			| own |
			own := Dictionary new.
			rules keysAndValuesDo: [ :key :rule |
					| category |
					category := key allButFirst: 'pluralRule-count-' size.
					category = 'other' ifFalse: [ own at: category put: (rule copyUpTo: $@) trimBoth ] ].
			result
				at: (locale = 'und'
						 ifTrue: [ 'root' ]
						 ifFalse: [ locale ])
				put: own ].
	^ result
]

{ #category : 'reading' }
MFSupplementalDataReader >> sections [

	| units |
	units := self unitsReader.
	^ Dictionary new
		  at: 'version' put: self version;
		  at: 'locales' put: names asArray;
		  at: 'parents' put: self parents;
		  at: 'likely' put: self likely;
		  at: 'aliases' put: self aliases;
		  at: 'rightToLeft' put: self rightToLeft;
		  at: 'plurals' put: (self rulesOf: 'plurals' type: 'cardinal');
		  at: 'pluralRanges' put: self pluralRanges;
		  at: 'ordinals' put: (self rulesOf: 'ordinals' type: 'ordinal');
		  at: 'digits' put: self digits;
		  at: 'currencies' put: self currencies;
		  at: 'hours' put: self hours;
		  at: 'firstWeekdays' put: self firstWeekdays;
		  at: 'periods' put: self periods;
		  at: 'zoneGroups' put: self zoneGroups;
		  at: 'zoneAliases' put: self zoneAliases;
		  at: 'decompositions' put: self decompositions;
		  at: 'combiningClasses' put: self combiningClasses;
		  at: 'compositionExclusions' put: self compositionExclusions;
		  at: 'calendars' put: self calendars;
		  at: 'japaneseEras' put: self eras;
		  at: 'ummAlQura' put: self monthsOfUmmAlQura;
		  at: 'unitConversions' put: units conversions;
		  at: 'unitPreferences' put: units preferences;
		  at: 'unitUsageAliases' put: units usageAliases;
		  yourself
]

{ #category : 'accessing' }
MFSupplementalDataReader >> source: aFileReference [

	source := aFileReference
]

{ #category : 'private' }
MFSupplementalDataReader >> supplemental: aString [

	^ (self json: source / 'cldr-core' / 'supplemental' / (aString , '.json')) at: 'supplemental'
]

{ #category : 'private' }
MFSupplementalDataReader >> textOf: aFileName [

	^ source / aFileName readStreamEncoded: 'utf8' do: [ :stream | stream upToEnd ]
]

{ #category : 'accessing' }
MFSupplementalDataReader >> unicode: aFileReference [

	unicode := aFileReference
]

{ #category : 'private' }
MFSupplementalDataReader >> unicodeDataDo: aBlock [
	"Evaluate aBlock with the fields of each line of UnicodeData.txt."

	(unicode / 'UnicodeData.txt') contents linesDo: [ :line | line ifNotEmpty: [ aBlock value: (line splitOn: $;) ] ]
]

{ #category : 'reading' }
MFSupplementalDataReader >> unicodeVersion [
	"The first line of the file names the version: `# CompositionExclusions-17.0.0.txt`."

	| line |
	line := (unicode / 'CompositionExclusions.txt') contents lines first.
	^ (line copyAfter: $-) copyUpToLast: $.
]

{ #category : 'reading' }
MFSupplementalDataReader >> unitsReader [

	^ MFUnitsReader new
		  source: (self textOf: 'common/supplemental/units.xml');
		  rootSource: (self textOf: 'common/main/root.xml');
		  scaleSource: (self textOf: 'units_converter.cpp');
		  yourself
]

{ #category : 'reading' }
MFSupplementalDataReader >> version [

	^ Dictionary new
		  at: 'cldr' put: ((self json: source / 'cldr-core' / 'package.json') at: 'version');
		  at: 'unicode' put: self unicodeVersion;
		  yourself
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> zoneAliases [
	"CLDR keeps the first name of a zone, such as `Asia/Calcutta`. The other names lead to it."

	| result |
	result := Dictionary new.
	(self
		 at: #( 'keyword' 'u' 'tz' )
		 in: (self json: source / 'cldr-bcp47' / 'bcp47' / 'timezone.json')) do: [ :each |
			(each isDictionary and: [ each includesKey: '_alias' ]) ifTrue: [
					| zones |
					zones := (each at: '_alias') substrings: ' '.
					zones allButFirst do: [ :zone | result at: zone put: zones first ] ] ].
	^ result
]

{ #category : 'reading - dates' }
MFSupplementalDataReader >> zoneGroups [

	^ self groupsIn: (self at: #( 'metaZones' 'metazoneInfo' 'timezone' ) in: (self supplemental: 'metaZones')) prefix: ''
]
