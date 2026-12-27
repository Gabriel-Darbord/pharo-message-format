"
I say what a message wants to see of a date, in the words of the standard, and find the skeleton for a language. A language decides itself what a long or a short date is.

The fields are names joined with a hyphen, such as `year-month-day` or `weekday`; the length is #long, #medium or #short; the precision of the time is #hour, #minute or #second.

```
| options moment |
moment := MFMoment readFrom: '2026-01-02'.
options := MFDateOptions new.
options fields: 'month-day'; length: #long.
(options formatFor: moment in: (MFLocale named: 'en')) textFor: moment
"">>> 'January 2'""
```
"
Class {
	#name : 'MFDateOptions',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'length',
		'precision',
		'zoneStyle',
		'isTwelveHours',
		'calendar'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'accessing' }
MFDateOptions >> calendar: aCalendarOrNil [
	"A MFCalendar, or nil for the one in the name of the language."

	calendar := aCalendarOrNil
]

{ #category : 'private' }
MFDateOptions >> calendarIn: aLocale [

	^ calendar ifNil: [ MFCalendar for: aLocale ]
]

{ #category : 'accessing' }
MFDateOptions >> fields: aStringOrNil [
	"The parts of the date, such as `month-day-weekday`, or nil for a time alone."

	fields := aStringOrNil
]

{ #category : 'accessing' }
MFDateOptions >> formatFor: aMoment in: aLocale [
	"The format depends on the year: 26 is enough for 2026, but not for 1776."

	| skeleton used |
	skeleton := self skeletonFor: aMoment in: aLocale.
	used := self calendarIn: aLocale.
	^ aLocale
		  at: {
				  #dateFormat.
				  used name.
				  skeleton }
		  ifAbsentPut: [ MFDateFormat locale: aLocale skeleton: skeleton calendar: used ]
]

{ #category : 'private' }
MFDateOptions >> hourText [

	isTwelveHours ifNil: [ ^ 'C' ].
	^ isTwelveHours
		  ifTrue: [ 'h' ]
		  ifFalse: [ 'H' ]
]

{ #category : 'initialization' }
MFDateOptions >> initialize [

	super initialize.
	length := #medium
]

{ #category : 'accessing' }
MFDateOptions >> isTwelveHours: aBooleanOrNil [
	"Whether the hours go from 1 to 12 or from 0 to 23. nil leaves it to the language."

	isTwelveHours := aBooleanOrNil
]

{ #category : 'accessing' }
MFDateOptions >> length: aSymbol [
	"#long, #medium or #short."

	length := aSymbol
]

{ #category : 'accessing' }
MFDateOptions >> precision: aSymbolOrNil [
	"#hour, #minute or #second, or nil for a date without a time."

	precision := aSymbolOrNil
]

{ #category : 'accessing' }
MFDateOptions >> rangeFormatFrom: aMoment to: anotherMoment in: aLocale [
	"One way to write the year serves both dates. The year that is further from our time decides."

	| moments skeleton |
	moments := {
		           aMoment.
		           (aMoment isFloating
			            ifTrue: [ anotherMoment ]
			            ifFalse: [ anotherMoment inZone: aMoment zone ]) } sorted: #year ascending.
	skeleton := self
		            skeletonFor: (moments first year < 1950
				             ifTrue: [ moments first ]
				             ifFalse: [ moments last ])
		            in: aLocale.
	^ aLocale
		  at: {
				  #dateRangeFormat.
				  (self calendarIn: aLocale) name.
				  skeleton }
		  ifAbsentPut: [ MFDateRangeFormat locale: aLocale skeleton: skeleton calendar: (self calendarIn: aLocale) ]
]

{ #category : 'accessing' }
MFDateOptions >> skeletonFor: aMoment in: aLocale [
	"My wishes in the letters of CLDR."

	^ String streamContents: [ :stream |
			  fields ifNotNil: [ self writeDateFor: aMoment in: aLocale on: stream ].
			  precision ifNotNil: [ self writeTimeOn: stream ].
			  aMoment isFloating ifFalse: [ stream nextPutAll: self zoneText ] ]
]

{ #category : 'private' }
MFDateOptions >> weekdayTextAlone: aBoolean [

	length = #long ifTrue: [ ^ 'EEEE' ].
	^ (aBoolean and: [ length = #short ])
		  ifTrue: [ 'EEEEE' ]
		  ifFalse: [ 'EEE' ]
]

{ #category : 'private' }
MFDateOptions >> writeDateFor: aMoment in: aLocale on: aStream [
	"The language decides whether the month of a short date is a number or a name."

	| used skeleton names |
	used := self calendarIn: aLocale.
	skeleton := MFDateSkeleton from: ((used sectionAt: 'dates' in: aLocale) at: 'dateSkeletons' at: length asString).
	names := fields substrings: '-'.
	(names includes: 'year') ifTrue: [
			aStream nextPutAll: (used name = 'gregory'
					 ifTrue: [ self yearTextFor: aMoment in: skeleton ]
					 ifFalse: [ self yearTextIn: skeleton ]) ].
	(names includes: 'month') ifTrue: [ aStream nextPutAll: (skeleton fieldAt: MFMonthField rank) text ].
	(names includes: 'weekday') ifTrue: [ aStream nextPutAll: (self weekdayTextAlone: names size = 1) ].
	(names includes: 'day') ifTrue: [ aStream nextPutAll: (skeleton fieldAt: MFDayField rank) text ]
]

{ #category : 'private' }
MFDateOptions >> writeTimeOn: aStream [

	aStream nextPutAll: self hourText.
	precision = #hour ifTrue: [ ^ self ].
	aStream nextPutAll: 'm'.
	precision = #second ifTrue: [ aStream nextPutAll: 's' ]
]

{ #category : 'private' }
MFDateOptions >> yearTextFor: aMoment in: aSkeleton [
	"A year with two digits is clear only near our time. A year before 1000 needs the era, or it looks like a mistake. The limits are the ones of ICU4X, the library of the Unicode project that knows the same options."

	| text |
	text := (aSkeleton fieldAt: MFYearField rank) text.
	aMoment year < 1000 ifTrue: [ ^ 'Gy' ].
	^ (aMoment year between: 1950 and: 2049)
		  ifTrue: [ text ]
		  ifFalse: [ 'y' ]
]

{ #category : 'private' }
MFDateOptions >> yearTextIn: aSkeleton [
	"In another calendar than the Gregorian one all digits of the year are written. The language decides whether the era is."

	^ (aSkeleton fieldAt: MFEraField rank ifPresent: [ :era | era text ] ifAbsent: [ '' ]) , 'y'
]

{ #category : 'accessing' }
MFDateOptions >> zoneStyle: aSymbolOrNil [
	"#long, #short, or nil for no time zone."

	zoneStyle := aSymbolOrNil
]

{ #category : 'private' }
MFDateOptions >> zoneText [

	zoneStyle ifNil: [ ^ '' ].
	^ zoneStyle = #long
		  ifTrue: [ 'zzzz' ]
		  ifFalse: [ 'z' ]
]
