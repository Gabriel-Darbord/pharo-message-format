"
I am the Islamic calendar of Saudi Arabia, `islamic-umalqura`. No rule gives the lengths of my months, so they come from the table of ICU, for the years 1300 to 1600 (from November 1882 to November 2174). Other years are the ones of `islamic-civil`.

```
((MFCalendar named: 'islamic-umalqura') dateOf: (Date year: 2026 month: 2 day: 18)) printString
"">>> 'a MFCalendarDate(islamic-umalqura 1447-M09-01)'""
```
"
Class {
	#name : 'MFUmmAlQuraCalendar',
	#superclass : 'MFIslamicCalendar',
	#instVars : [
		'monthTable',
		'firstDays'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFUmmAlQuraCalendar class >> ownNames [

	^ #( 'islamic-umalqura' )
]

{ #category : 'computing' }
MFUmmAlQuraCalendar >> firstDayOfYear: aYear [

	^ self firstDays at: aYear - self firstYear + 1 ifAbsent: [ super firstDayOfYear: aYear ]
]

{ #category : 'private' }
MFUmmAlQuraCalendar >> firstDays [
	"The Julian day numbers of the years in the table."

	^ firstDays ifNil: [
			  | day |
			  day := self monthTable at: 'firstDay'.
			  firstDays := (self monthTable at: 'years') collect: [ :bits |
					               | first |
					               first := day.
					               day := day + (self lengthsIn: bits) sum.
					               first ] ]
]

{ #category : 'private' }
MFUmmAlQuraCalendar >> firstYear [

	^ self monthTable at: 'firstYear'
]

{ #category : 'private' }
MFUmmAlQuraCalendar >> lengthsIn: aNumber [
	"A bit is 1 for a month with 30 days. The highest of the 12 bits is the first month."

	^ (12 to: 1 by: -1) collect: [ :index | 29 + (aNumber bitAt: index) ]
]

{ #category : 'computing' }
MFUmmAlQuraCalendar >> lengthsOfYear: aYear [
	"The last month goes to the start of the next year, also where the table begins and ends."

	| bits lengths |
	bits := (self monthTable at: 'years') at: aYear - self firstYear + 1 ifAbsent: [ nil ].
	lengths := (bits ifNil: [ super lengthsOfYear: aYear ] ifNotNil: [ self lengthsIn: bits ]) allButLast.
	^ lengths copyWith: (self firstDayOfYear: aYear + 1) - (self firstDayOfYear: aYear) - lengths sum
]

{ #category : 'private' }
MFUmmAlQuraCalendar >> monthTable [
	"The first year, the Julian day number of its first day, and 12 bits for each year."

	^ monthTable ifNil: [ monthTable := MFLocaleData current supplementalAt: 'ummAlQura' ]
]
