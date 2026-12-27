"
I am a calendar with the patterns that ICU 78 has for it. The files of ICU are made from CLDR, but not all of CLDR reaches them for the calendars that are not the Gregorian one. MFIntlComparison uses me to say whether a difference comes from that. My habits are:

- `joins`: the root of ICU sends the `dateTimeFormats` of these calendars to the ones of the generic calendar, and forgets the ones with `type=""atTime""`. So ICU joins a date and a time with the ones of the Gregorian calendar. In a range it takes the `dateTimeFormats` of the Gregorian calendar for all calendars.
- `plainJoins`: when the language has none with this type in the Gregorian calendar either, ICU takes the `dateTimeFormats` without it. The files in JSON do not tell, because they repeat the patterns without the type then.
- `times` with the name of a locale: in CLDR the `timeFormats` of the generic calendar are an alias to the ones of the Gregorian calendar in the same language. The root of ICU has a copy in the place of the alias. So a language whose generic calendar has no patterns of its own gets the `timeFormats` of a parent or of the root.
- `styles` with the name of a locale: CLDR searches each of the four `dateFormats` of a calendar by itself, and ICU has one table for them. Chinese has only the full one for `ethiopic`, and CLDR takes the short one from the generic calendar in `zh-Hans-HK`. ICU stops at the table of `zh`.
- `shortMonths`: in CLDR the months of the Korean calendar `dangi` are an alias to the ones of `chinese`, and the short months of `chinese` an alias to its long ones. ICU follows the second alias inside `dangi`. So a language with long names for `dangi` alone, such as Czech, gets them as the short ones too.
- `leapYears`: ICU has a list of single years after 1501 in which the Persian calendar leaves the cycle of 33 years. CLDR has no such list.
- `oldEras`: `ethiopic-amete-alem` had `eras` of its own in CLDR 48 in Sardinian and Fula. In CLDR 49 they are the ones of `ethiopic`, and the builder of this repository takes these for both.

```smalltalk
(MFIntlCalendar on: (MFCalendar named: 'japanese') habits: #( joins )) name
"">>> 'japanese joins'""
```
"
Class {
	#name : 'MFIntlCalendar',
	#superclass : 'Object',
	#instVars : [
		'calendar',
		'habits'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlCalendar class >> gapsOf: aLocale [
	"The habits that can meet in this language."

	| names |
	names := aLocale parentNames copyWith: 'und'.
	^ #( joins plainJoins ) flatCollect: [ :join |
			  names collect: [ :each |
					  {
						  join.
						  (#times -> each) } ] ]
]

{ #category : 'accessing' }
MFIntlCalendar class >> habitsIn: symbols [
	"The ones that I know."

	^ symbols select: [ :each | (#( joins plainJoins shortMonths leapYears oldEras ) includes: each) or: [ each isAssociation ] ]
]

{ #category : 'private' }
MFIntlCalendar class >> oldErasIn: aLocale [
	"`eras` of `ethiopic-amete-alem` in CLDR 48, for the two languages in which they are not the ones of `ethiopic`."

	| short long |
	short := aLocale id language = 'sc'
		         ifTrue: [ 'a.m.' ]
		         ifFalse: [ 'AA' ].
	long := aLocale id language = 'sc'
		        ifTrue: [ 'annu de su mundu' ]
		        ifFalse: [ 'AA' ].
	^ {
		  ('wide' -> (Dictionary with: '0' -> long)).
		  ('abbreviated' -> (Dictionary with: '0' -> short)).
		  ('narrow' -> (Dictionary with: '0' -> short)) } asDictionary
]

{ #category : 'instance creation' }
MFIntlCalendar class >> on: aCalendar habits: symbols [

	^ self new
		  setCalendar: aCalendar habits: symbols;
		  yourself
]

{ #category : 'accessing' }
MFIntlCalendar class >> parentsOf: aLocale withStylesFor: aCalendar [
	"The names of the parents that have `dateFormats` for the calendar itself, not only for the generic one, and other ones than the language."

	| section styles |
	section := 'calendar-' , (aLocale data dataNameOfCalendar: aCalendar name).
	styles := (aCalendar sectionAt: 'dates' in: aLocale) at: 'date'.
	^ aLocale parentNames select: [ :each |
			  | parent own |
			  parent := aLocale data localeNamed: each.
			  own := (parent sectionAt: section) at: 'dates' ifAbsent: [ Dictionary new ].
			  (own includesKey: 'date') and: [ ((aCalendar sectionAt: 'dates' in: parent) at: 'date') ~= styles ] ]
]

{ #category : 'private' }
MFIntlCalendar class >> yearsWithoutLeapDay [
	"The start of `nonLeapYears` in `persncal.cpp` of ICU, up to the year 2321 of the Gregorian calendar."

	^ #( 1502 1601 1634 1667 1700 )
]

{ #category : 'converting' }
MFIntlCalendar >> correctedDateAtJulianDay: anInteger [
	"A year of the list has no leap day, and the next year has it. So this next year starts one day earlier, and all its days have a number that is higher by one."

	| date next |
	date := calendar dateAtJulianDay: anInteger.
	next := calendar dateAtJulianDay: anInteger + 1.
	(self class yearsWithoutLeapDay includes: next year - 1) ifTrue: [ ^ next ].
	(self class yearsWithoutLeapDay includes: date year - 1) ifFalse: [ ^ date ].
	^ MFCalendarDate
		  calendar: calendar
		  year: date year
		  month: date month
		  day: date day + 1
]

{ #category : 'converting' }
MFIntlCalendar >> dateAtJulianDay: anInteger [

	^ (habits includes: #leapYears)
		  ifTrue: [ self correctedDateAtJulianDay: anInteger ]
		  ifFalse: [ calendar dateAtJulianDay: anInteger ]
]

{ #category : 'accessing' }
MFIntlCalendar >> name [
	"A locale keeps patterns under the name of the calendar, so mine differs."

	^ String space join: { calendar name } , (habits collect: [ :each | each asString ])
]

{ #category : 'accessing' }
MFIntlCalendar >> ownSkeletonsIn: aLocale [

	^ calendar ownSkeletonsIn: aLocale
]

{ #category : 'accessing' }
MFIntlCalendar >> sectionAt: aName in: aLocale [

	| result gregorian |
	result := calendar sectionAt: aName in: aLocale.
	aName = 'dates' ifFalse: [ ^ result ].
	result := result copy.
	gregorian := aLocale sectionAt: 'dates'.
	(habits includes: #joins) ifTrue: [ result at: 'atTime' put: (gregorian at: 'atTime') ].
	(habits includes: #plainJoins) ifTrue: [ result at: 'atTime' put: (result at: 'both') ].
	(habits includesAny: #( joins plainJoins )) ifTrue: [ result at: 'both' put: (gregorian at: 'both') ].
	(habits includes: #shortMonths) ifTrue: [ result at: 'months' put: (self withShortMonthsIn: (result at: 'months')) ].
	(habits includes: #oldEras) ifTrue: [ result at: 'eras' put: (self class oldErasIn: aLocale) ].
	self withParentFor: #times in: aLocale do: [ :parent | result at: 'time' put: ((parent sectionAt: 'dates') at: 'time') ].
	self
		withParentFor: #styles
		in: aLocale
		do: [ :parent | result at: 'date' put: ((calendar sectionAt: 'dates' in: parent) at: 'date') ].
	^ result
]

{ #category : 'initialization' }
MFIntlCalendar >> setCalendar: aCalendar habits: symbols [

	calendar := aCalendar.
	habits := symbols
]

{ #category : 'private' }
MFIntlCalendar >> withParentFor: aSymbol in: aLocale do: aBlock [
	"Give the block the locale from which this habit takes its patterns, when I have the habit."

	habits
		detect: [ :each | each isAssociation and: [ each key = aSymbol ] ]
		ifFound: [ :each | aBlock value: (aLocale data localeNamed: each value) ]
]

{ #category : 'private' }
MFIntlCalendar >> withShortMonthsIn: months [
	"Months with the long names in the place of the short ones."

	^ months collect: [ :widths |
			  widths copy
				  at: 'abbreviated' put: (widths at: 'wide');
				  yourself ]
]
