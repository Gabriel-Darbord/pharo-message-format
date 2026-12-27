"
I am a date, a time, or both, as a calendar and a clock on the wall show them. I also know the time zone, when there is one. Without a zone I am *floating*: `2026-01-02T15:04:06` is the same text everywhere.

`inZone:` answers the same moment in another zone. A floating moment only gets the zone, and keeps its date and time.

```
((MFMoment readFrom: '2026-07-01T12:00:00Z') inZone: (MFTimeZone named: '+02:00')) hour
"">>> 14""
```

My calendar is the Gregorian one, also for dates before 1582.
"
Class {
	#name : 'MFMoment',
	#superclass : 'Object',
	#instVars : [
		'clock',
		'zone',
		'offset',
		'hasDate',
		'hasTime',
		'calendarDate'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
MFMoment class >> fromDate: aDate [
	"A date has no time and no zone, although Pharo keeps an offset in it."

	^ (self
		   year: aDate year
		   month: aDate monthIndex
		   day: aDate dayOfMonth
		   seconds: 0
		   offset: nil)
		  hasTime: false;
		  yourself
]

{ #category : 'instance creation' }
MFMoment class >> fromDateAndTime: aDateAndTime [

	^ self
		  year: aDateAndTime year
		  month: aDateAndTime monthIndex
		  day: aDateAndTime dayOfMonth
		  seconds: aDateAndTime hour24 * 60 + aDateAndTime minute * 60 + aDateAndTime second
		  offset: aDateAndTime offset asSeconds
]

{ #category : 'instance creation' }
MFMoment class >> fromTime: aTime [

	^ (self
		   year: 1970
		   month: 1
		   day: 1
		   seconds: aTime asSeconds
		   offset: nil)
		  hasDate: false;
		  yourself
]

{ #category : 'private' }
MFMoment class >> is: aString like: aTemplate [
	"The letter d stands for a digit from 0 to 9, all other characters for themselves."

	aString size = aTemplate size ifFalse: [ ^ false ].
	aString with: aTemplate do: [ :character :expected |
			(expected = $d
				 ifTrue: [ character between: $0 and: $9 ]
				 ifFalse: [ character = expected ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'instance creation' }
MFMoment class >> readFrom: aString [
	"The forms that the standard asks for: `2026-01-02`, `2026-01-02T15:04:06`, and the second one with a fraction and with `Z` or `+01:00`. Answer nil for anything else."

	| year month day |
	(aString size >= 10 and: [ self is: (aString first: 10) like: 'dddd-dd-dd' ]) ifFalse: [ ^ nil ].
	year := (aString first: 4) asInteger.
	month := (aString copyFrom: 6 to: 7) asInteger.
	day := (aString copyFrom: 9 to: 10) asInteger.
	(year > 0 and: [ (month between: 1 and: 12) and: [ day between: 1 and: (Month daysInMonth: month forYear: year) ] ]) ifFalse: [
		^ nil ].
	aString size = 10 ifFalse: [
			^ self
				  readTime: (aString allButFirst: 10)
				  year: year
				  month: month
				  day: day ].
	^ (self
		   year: year
		   month: month
		   day: day
		   seconds: 0
		   offset: nil)
		  hasTime: false;
		  yourself
]

{ #category : 'private' }
MFMoment class >> readTime: aString year: aYear month: aMonth day: aDay [

	| hour minute second rest offset |
	(aString size >= 9 and: [ self is: (aString first: 9) like: 'Tdd:dd:dd' ]) ifFalse: [ ^ nil ].
	hour := (aString copyFrom: 2 to: 3) asInteger.
	minute := (aString copyFrom: 5 to: 6) asInteger.
	second := (aString copyFrom: 8 to: 9) asInteger.
	(hour < 24 and: [ minute < 60 and: [ second < 60 ] ]) ifFalse: [ ^ nil ].
	rest := self withoutFraction: (aString allButFirst: 9).
	rest ifNil: [ ^ nil ].
	rest ifNotEmpty: [
			offset := rest = 'Z'
				          ifTrue: [ 0 ]
				          ifFalse: [ MFTimeZone offsetFrom: rest ].
			offset ifNil: [ ^ nil ] ].
	^ self
		  year: aYear
		  month: aMonth
		  day: aDay
		  seconds: hour * 60 + minute * 60 + second
		  offset: offset
]

{ #category : 'private' }
MFMoment class >> withoutFraction: aString [
	"A message never shows a fraction of a second. Answer nil when the dot has no digits."

	| end |
	(aString beginsWith: '.') ifFalse: [ ^ aString ].
	end := aString findFirst: [ :each | each isDigit not and: [ each ~= $. ] ].
	end = 0 ifTrue: [ end := aString size + 1 ].
	^ (end > 2 and: [ (aString copyFrom: 2 to: end - 1) isAllDigits ]) ifTrue: [ aString copyFrom: end to: aString size ]
]

{ #category : 'instance creation' }
MFMoment class >> year: aYear month: aMonth day: aDay seconds: seconds offset: offsetOrNil [
	"The offset is in seconds, or nil for a floating moment."

	^ self new
		  setClock: (DateAndTime
				   year: aYear
				   month: aMonth
				   day: aDay
				   hour: seconds // 3600
				   minute: seconds // 60 \\ 60
				   second: seconds \\ 60
				   offset: Duration zero)
		  zone: (offsetOrNil ifNotNil: [ MFTimeZone offset: offsetOrNil ]) offset: offsetOrNil;
		  yourself
]

{ #category : 'converting' }
MFMoment >> asDateOrTime [
	"The object of Pharo: a Date, a Time or a DateAndTime. A floating moment counts as UTC."

	hasTime ifFalse: [ ^ clock asDate ].
	hasDate ifFalse: [ ^ clock asTime ].
	^ clock - (offset ifNil: [ 0 ]) seconds offset: (offset ifNil: [ 0 ]) seconds
]

{ #category : 'converting' }
MFMoment >> asMessageMoment [

	^ self
]

{ #category : 'accessing' }
MFMoment >> calendarDate [
	"The date that my clock shows, in the calendar of `inCalendar:`. It is the Gregorian one at first."

	^ calendarDate ifNil: [ calendarDate := MFCalendar gregorian dateAtJulianDay: self julianDay ]
]

{ #category : 'accessing' }
MFMoment >> day [

	^ clock dayOfMonth
]

{ #category : 'testing' }
MFMoment >> hasDate [
	"No for a time alone."

	^ hasDate
]

{ #category : 'initialization' }
MFMoment >> hasDate: aBoolean [

	hasDate := aBoolean
]

{ #category : 'testing' }
MFMoment >> hasTime [
	"No for a date alone. My time is then midnight."

	^ hasTime
]

{ #category : 'initialization' }
MFMoment >> hasTime: aBoolean [

	hasTime := aBoolean
]

{ #category : 'accessing' }
MFMoment >> hour [

	^ clock hour24
]

{ #category : 'converting' }
MFMoment >> inCalendar: aCalendar [
	"The same moment with its date in another calendar. My `year`, `month` and `day` stay the Gregorian ones."

	^ self copy
		  setCalendarDate: (aCalendar dateAtJulianDay: self julianDay);
		  yourself
]

{ #category : 'converting' }
MFMoment >> inZone: aTimeZone [
	"The same moment in another zone. A time that the clocks of the zone skip in spring becomes the one that they show then. A time without a date stays as it is: its distance from UTC is not known."

	| utc local |
	hasDate ifFalse: [ ^ self ].
	utc := self isFloating
		       ifTrue: [ self utcSeconds - (aTimeZone offsetAtLocal: self utcSeconds) ]
		       ifFalse: [ self utcSeconds ].
	local := aTimeZone offsetAt: utc.
	^ self copy
		  setClock: (DateAndTime fromUnixTime: utc + local) asUTC zone: aTimeZone offset: local;
		  yourself
]

{ #category : 'initialization' }
MFMoment >> initialize [

	super initialize.
	hasDate := true.
	hasTime := true
]

{ #category : 'testing' }
MFMoment >> isDaylight [

	^ zone isNotNil and: [ zone isDaylightAt: self utcSeconds ]
]

{ #category : 'testing' }
MFMoment >> isFloating [

	^ zone isNil
]

{ #category : 'accessing' }
MFMoment >> julianDay [
	"The number of the day that my clock shows, counted without years and months. Two dates are as many days apart as their numbers."

	^ clock asDate julianDayNumber
]

{ #category : 'accessing' }
MFMoment >> minute [

	^ clock minute
]

{ #category : 'accessing' }
MFMoment >> month [

	^ clock monthIndex
]

{ #category : 'accessing' }
MFMoment >> offset [
	"The seconds that my clock is before the one of UTC, or nil when I am floating."

	^ offset
]

{ #category : 'printing' }
MFMoment >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: (hasDate
				 ifTrue: [ clock asDate ]
				 ifFalse: [ clock asTime ]).
	(hasDate and: [ hasTime ]) ifTrue: [
			aStream
				space;
				print: clock asTime ].
	zone ifNotNil: [
			aStream
				space;
				print: zone ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
MFMoment >> second [

	^ clock second
]

{ #category : 'initialization' }
MFMoment >> setCalendarDate: aCalendarDate [

	calendarDate := aCalendarDate
]

{ #category : 'initialization' }
MFMoment >> setClock: aDateAndTime zone: aTimeZone offset: seconds [

	clock := aDateAndTime.
	zone := aTimeZone.
	offset := seconds.
	calendarDate := nil
]

{ #category : 'accessing' }
MFMoment >> utcSeconds [
	"The seconds since 1970 in UTC. The ones of my clock when I am floating."

	^ clock asUnixTime - (offset ifNil: [ 0 ])
]

{ #category : 'accessing' }
MFMoment >> weekday [
	"1 is Sunday."

	^ clock dayOfWeek
]

{ #category : 'accessing' }
MFMoment >> year [
	"The year as astronomers count: 0 is 1 before Christ."

	^ clock year
]

{ #category : 'accessing' }
MFMoment >> zone [
	"A MFTimeZone, or nil when I am floating."

	^ zone
]
