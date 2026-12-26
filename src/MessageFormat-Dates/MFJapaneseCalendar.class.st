"
I am the calendar of Japan: the Gregorian one with the years counted from the start of each era, which is the time of one emperor. The eras come from CLDR and start with Meiji in 1868. For a day before it, I use the eras of the Gregorian calendar.

```
((MFCalendar named: 'japanese') dateOf: (Date year: 2026 month: 1 day: 2)) yearOfEra
"">>> 8""
```

`year` is the year of the Gregorian calendar. `yearOf:inEra:` finds it from an era:

```
(MFCalendar named: 'japanese') yearOf: 8 inEra: 'reiwa'
"">>> 2026""
```
"
Class {
	#name : 'MFJapaneseCalendar',
	#superclass : 'MFGregorianCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFJapaneseCalendar class >> ownNames [

	^ #( 'japanese' )
]

{ #category : 'private' }
MFJapaneseCalendar >> eraAt: aCalendarDate [
	"The last era that started before the day or on it, or nil. An era is an Array with its key and its name in CLDR, and the year, the month and the day of its start."

	^ self eras reversed detect: [ :each | (self startOf: each) <= aCalendarDate julianDay ] ifNone: [ nil ]
]

{ #category : 'accessing' }
MFJapaneseCalendar >> eraOf: aCalendarDate [

	^ (self eraAt: aCalendarDate) ifNil: [ super eraOf: aCalendarDate ] ifNotNil: [ :era | era first ]
]

{ #category : 'private' }
MFJapaneseCalendar >> eras [

	^ MFLocaleData current supplementalAt: 'japaneseEras'
]

{ #category : 'private' }
MFJapaneseCalendar >> startOf: anEra [

	^ (Date year: anEra third month: anEra fourth day: anEra fifth) julianDayNumber
]

{ #category : 'converting' }
MFJapaneseCalendar >> yearOf: aNumber inEra: aString [
	"The year of the Gregorian calendar for a year of an era, such as `reiwa`."

	| era |
	era := self eras
		       detect: [ :each | each second = aString ]
		       ifNone: [ MFError signal: ('The Japanese era {1} is unknown' format: { aString }) ].
	^ era third + aNumber - 1
]

{ #category : 'accessing' }
MFJapaneseCalendar >> yearOfEraOf: aCalendarDate [

	^ (self eraAt: aCalendarDate) ifNil: [ super yearOfEraOf: aCalendarDate ] ifNotNil: [ :era | aCalendarDate year - era third + 1 ]
]
