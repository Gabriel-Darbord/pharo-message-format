"
I am one year of a calendar with its months. A calendar computes me, and I find the date of a day.

```
((MFCalendar named: 'hebrew') year: 5784) months size
"">>> 13""
```
"
Class {
	#name : 'MFCalendarYear',
	#superclass : 'Object',
	#instVars : [
		'calendar',
		'number',
		'months'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'instance creation' }
MFCalendarYear class >> calendar: aCalendar number: aNumber months: aCollection [

	^ self new
		  setCalendar: aCalendar number: aNumber months: aCollection;
		  yourself
]

{ #category : 'accessing' }
MFCalendarYear >> calendar [

	^ calendar
]

{ #category : 'accessing' }
MFCalendarYear >> dateAtJulianDay: aNumber [

	| month |
	month := months detect: [ :each | each lastDay >= aNumber ].
	^ MFCalendarDate
		  calendar: calendar
		  year: number
		  month: month
		  day: aNumber - month firstDay + 1
]

{ #category : 'accessing' }
MFCalendarYear >> firstDay [
	"The Julian day number of my first day."

	^ months first firstDay
]

{ #category : 'accessing' }
MFCalendarYear >> monthAt: aNumber [
	"The month at this place, where a leap month counts too."

	^ months at: aNumber ifAbsent: [ self signalMissing: aNumber ]
]

{ #category : 'accessing' }
MFCalendarYear >> monthWithCode: aString [
	"Signal an error for a leap month that I do not have."

	^ months detect: [ :each | each code = aString ] ifNone: [ self signalMissing: aString ]
]

{ #category : 'accessing' }
MFCalendarYear >> months [

	^ months
]

{ #category : 'accessing' }
MFCalendarYear >> number [

	^ number
]

{ #category : 'printing' }
MFCalendarYear >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: calendar name;
		space;
		print: number;
		nextPut: $)
]

{ #category : 'initialization' }
MFCalendarYear >> setCalendar: aCalendar number: aNumber months: aCollection [

	calendar := aCalendar.
	number := aNumber.
	months := aCollection.
	months doWithIndex: [ :each :index | each position: index ]
]

{ #category : 'private' }
MFCalendarYear >> signalMissing: aMonth [

	MFError signal: ('The year {1} of the calendar {2} has no month {3}' format: {
				 number.
				 calendar name.
				 aMonth })
]
