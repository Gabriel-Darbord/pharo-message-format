"
I convert dates between the calendar of Pharo, which is the Gregorian one, and another calendar. My names are the ones of CLDR and of the extension `-u-ca-` of a language: `hebrew`, `islamic-civil`, `japanese`. `MFCalendar names` lists them.

```
((MFCalendar named: 'persian') dateOf: (Date year: 2026 month: 3 day: 21)) year
"">>> 1405""
```

```
((MFCalendar named: 'hebrew') year: 5784 monthCode: 'M05L' day: 14) asDate printString
"">>> '23 February 2024'""
```

A day is counted by its Julian day number, as `Date>>julianDayNumber` does. A subclass answers the first day of a year and the months of it (`firstDayOfYear:` and `monthsOfYear:`), and I do the rest.

I convert dates without any data of a language. To write them, the names must be loaded first, see `MFLocaleData>>loadCalendar:`.
"
Class {
	#name : 'MFCalendar',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFCalendar class >> aliases [
	"Older names that CLDR replaced."

	^ {
		  ('gregorian' -> 'gregory').
		  ('islamicc' -> 'islamic-civil').
		  ('ethiopic-amete-alem' -> 'ethioaa') } asDictionary
]

{ #category : 'instance creation' }
MFCalendar class >> for: aLocale [
	"The calendar that the language asks for in its name, such as `ar-u-ca-islamic-umalqura`. It is the Gregorian one when the name asks for none, also in the countries where another one is usual."

	^ aLocale at: #calendar ifAbsentPut: [ self named: ((aLocale id keywordAt: 'ca') ifNil: [ 'gregory' ]) ]
]

{ #category : 'instance creation' }
MFCalendar class >> gregorian [

	^ self named: 'gregory'
]

{ #category : 'instance creation' }
MFCalendar class >> named: aString [
	"Signal an error when I cannot compute the calendar."

	| key |
	key := self aliases at: aString ifAbsent: [ aString ].
	^ (self allSubclasses detect: [ :each | each ownNames includes: key ] ifNone: [ ^ self refuse: aString ]) new
		  setName: key;
		  yourself
]

{ #category : 'accessing' }
MFCalendar class >> names [
	"The calendars that I can compute."

	^ (self allSubclasses flatCollect: [ :each | each ownNames ]) sorted
]

{ #category : 'accessing' }
MFCalendar class >> ownNames [
	"The calendars that one class serves."

	^ #(  )
]

{ #category : 'private' }
MFCalendar class >> refuse: aString [
	"The month of `islamic` and `islamic-rgsa` starts when people see the moon, which no rule can say."

	MFUnsupportedCalendar signal: (((aString beginsWith: 'islamic')
			  ifTrue: [
				  'The calendar {1} depends on who sees the new moon, and cannot be computed. Choose islamic-umalqura, islamic-civil or islamic-tbla' ]
			  ifFalse: [ 'The calendar {1} is not supported. MFCalendar names lists the ones that are' ]) format: { aString })
]

{ #category : 'testing' }
MFCalendar >> checkDataOf: aLocale [
	"Signal an error when my names and patterns are not loaded."

	name = 'gregory' ifFalse: [ aLocale data checkCalendar: (aLocale data dataNameOfCalendar: name) ]
]

{ #category : 'converting' }
MFCalendar >> dateAtJulianDay: aNumber [

	^ (self year: (self yearAtJulianDay: aNumber)) dateAtJulianDay: aNumber
]

{ #category : 'converting' }
MFCalendar >> dateOf: aDate [
	"The same day in my calendar. aDate is one of Pharo."

	^ self dateAtJulianDay: aDate julianDayNumber
]

{ #category : 'private' }
MFCalendar >> dateYear: aYear month: aMonth day: aDay [

	(aDay isInteger and: [ aDay between: 1 and: aMonth length ]) ifFalse: [
			MFError signal: ('The month {1} of the year {2} in the calendar {3} has no day {4}' format: {
						 aMonth code.
						 aYear.
						 name.
						 aDay }) ].
	^ MFCalendarDate
		  calendar: self
		  year: aYear
		  month: aMonth
		  day: aDay
]

{ #category : 'accessing' }
MFCalendar >> eraOf: aCalendarDate [
	"Most calendars have one era."

	^ '0'
]

{ #category : 'computing' }
MFCalendar >> firstDayOfYear: aYear [
	"The Julian day number."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MFCalendar >> lengthsOfYear: aYear [
	"The days of each month, for a calendar whose months have the same numbers in all years."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MFCalendar >> monthsOfYear: aYear [
	"MFCalendarMonths in their order."

	| firstDay |
	firstDay := self firstDayOfYear: aYear.
	^ (self lengthsOfYear: aYear) withIndexCollect: [ :length :index |
			  | month |
			  month := MFCalendarMonth number: index firstDay: firstDay length: length.
			  firstDay := firstDay + length.
			  month ]
]

{ #category : 'accessing' }
MFCalendar >> name [

	^ name
]

{ #category : 'accessing' }
MFCalendar >> ownSkeletonsIn: aLocale [
	"The skeletons for which the language has patterns that are only mine. The others come from the calendar that CLDR calls generic. The Gregorian calendar shares none, so it has no need to tell."

	| section |
	name = 'gregory' ifTrue: [ ^ #(  ) ].
	section := aLocale sectionAt: 'calendar-' , (aLocale data dataNameOfCalendar: name).
	^ ((section at: 'dates' ifAbsent: [ ^ #(  ) ]) at: 'available' ifAbsent: [ ^ #(  ) ]) keys
]

{ #category : 'printing' }
MFCalendar >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'accessing' }
MFCalendar >> sectionAt: aName in: aLocale [
	"The part of the data of a language that is about me: `dates` or `dateRanges`. Signal an error when my names are not loaded."

	^ aLocale sectionAt: aName in: (aLocale data dataNameOfCalendar: name)
]

{ #category : 'initialization' }
MFCalendar >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
MFCalendar >> year: aNumber [
	"The year with its months."

	aNumber isInteger ifFalse: [ MFError signal: ('{1} is not a year' format: { aNumber }) ].
	^ MFCalendarYear calendar: self number: aNumber months: (self monthsOfYear: aNumber)
]

{ #category : 'converting' }
MFCalendar >> year: aYear month: aNumber day: aDay [
	"The date for a month given by its place in the year. After a leap month the places are one higher than the numbers that people use, so `year:monthCode:day:` is often easier. Signal an error for a day that does not exist."

	^ self dateYear: aYear month: ((self year: aYear) monthAt: aNumber) day: aDay
]

{ #category : 'converting' }
MFCalendar >> year: aYear monthCode: aString day: aDay [
	"The date for a month given by its code: `M05`, or `M05L` for the leap month that follows it."

	^ self dateYear: aYear month: ((self year: aYear) monthWithCode: aString) day: aDay
]

{ #category : 'computing' }
MFCalendar >> yearAtJulianDay: aNumber [
	"The first guess is wrong by one year at most."

	| year |
	year := self yearNear: aNumber.
	(self firstDayOfYear: year) > aNumber ifTrue: [ ^ year - 1 ].
	^ (self firstDayOfYear: year + 1) <= aNumber
		  ifTrue: [ year + 1 ]
		  ifFalse: [ year ]
]

{ #category : 'computing' }
MFCalendar >> yearNear: aNumber [
	"The year of a Julian day number, or the one before or after it."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFCalendar >> yearOfEraOf: aCalendarDate [
	"The year that is written with the era."

	^ aCalendarDate year
]
