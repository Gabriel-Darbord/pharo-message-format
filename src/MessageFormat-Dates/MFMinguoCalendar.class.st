"
I am the calendar of Taiwan, `roc` in CLDR: the Gregorian one with the years counted from the start of the Republic of China in 1912. The years before it count backwards.

```
((MFCalendar named: 'roc') dateOf: (Date year: 2026 month: 1 day: 2)) yearOfEra
"">>> 115""
```
"
Class {
	#name : 'MFMinguoCalendar',
	#superclass : 'MFGregorianCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFMinguoCalendar class >> ownNames [

	^ #( 'roc' )
]

{ #category : 'accessing' }
MFMinguoCalendar >> yearShift [

	^ -1911
]
