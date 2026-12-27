"
I am the calendar of Iran and Afghanistan. A year starts in spring, and has six months with 31 days, then months with 30.

The law says that a year starts on the day of the equinox at noon in Tehran. I use the rule of 33 years, which has 8 leap years in 33. It gives the same days as ICU for each year up to 1501, which ends in 2123 of the Gregorian calendar. ICU corrects single years after that, and I do not.

```
((MFCalendar named: 'persian') dateOf: (Date year: 2026 month: 1 day: 2)) printString
"">>> 'a MFCalendarDate(persian 1404-M10-12)'""
```
"
Class {
	#name : 'MFPersianCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFPersianCalendar class >> ownNames [

	^ #( 'persian' )
]

{ #category : 'computing' }
MFPersianCalendar >> firstDayOfYear: aYear [
	"8 days are added in 33 years. The first year starts on 19 March 622 of the Julian calendar."

	^ 1948320 + (365 * (aYear - 1)) + (8 * aYear + 21 // 33)
]

{ #category : 'computing' }
MFPersianCalendar >> lengthsOfYear: aYear [

	| last |
	last := (self firstDayOfYear: aYear + 1) - (self firstDayOfYear: aYear) - 336.
	^ #( 31 31 31 31 31 31 30 30 30 30 30 ) , { last }
]

{ #category : 'computing' }
MFPersianCalendar >> yearNear: aNumber [

	^ aNumber - 1948320 * 33 // (365 * 33 + 8) + 1
]
