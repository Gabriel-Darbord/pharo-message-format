"
I am one month of one year of a calendar. I know my first day and my length.

A calendar with leap months needs three numbers for a month:
- `position` counts the months of the year, the leap month too.
- `number` is what a date with digits shows. The Chinese calendar gives the leap month the number of the month before it.
- `nameIndex` is the place of my name in the data of CLDR.

`code` is the name that does not depend on the year, as JavaScript has it: `M05L` is the leap month that follows the fifth month.

```
(((MFCalendar named: 'hebrew') year: 5784) months at: 6) code
"">>> 'M05L'""
```
"
Class {
	#name : 'MFCalendarMonth',
	#superclass : 'Object',
	#instVars : [
		'position',
		'code',
		'number',
		'nameIndex',
		'firstDay',
		'length'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFCalendarMonth class >> codeFor: aNumber isLeap: aBoolean [
	"A leap month has the code of the month before it, with an L."

	^ String streamContents: [ :stream |
			  stream
				  nextPut: $M;
				  nextPutAll: (aNumber printPaddedWith: $0 to: 2).
			  aBoolean ifTrue: [ stream nextPut: $L ] ]
]

{ #category : 'instance creation' }
MFCalendarMonth class >> number: aNumber firstDay: aDayNumber length: aLength [

	^ self new
		  number: aNumber;
		  firstDay: aDayNumber;
		  length: aLength;
		  yourself
]

{ #category : 'accessing' }
MFCalendarMonth >> code [
	"`M05`, or `M05L` for a leap month."

	^ code ifNil: [ code := self class codeFor: number isLeap: false ]
]

{ #category : 'initialization' }
MFCalendarMonth >> code: aString [

	code := aString
]

{ #category : 'accessing' }
MFCalendarMonth >> firstDay [
	"The Julian day number of the first day."

	^ firstDay
]

{ #category : 'initialization' }
MFCalendarMonth >> firstDay: aNumber [

	firstDay := aNumber
]

{ #category : 'testing' }
MFCalendarMonth >> isLeap [
	"Whether I am a month that only some years have."

	^ self code endsWith: 'L'
]

{ #category : 'accessing' }
MFCalendarMonth >> lastDay [

	^ firstDay + length - 1
]

{ #category : 'accessing' }
MFCalendarMonth >> length [
	"The number of days."

	^ length
]

{ #category : 'initialization' }
MFCalendarMonth >> length: aNumber [

	length := aNumber
]

{ #category : 'accessing' }
MFCalendarMonth >> nameIndex [
	"The place of my name in the data."

	^ nameIndex ifNil: [ number ]
]

{ #category : 'initialization' }
MFCalendarMonth >> nameIndex: aNumber [

	nameIndex := aNumber
]

{ #category : 'accessing' }
MFCalendarMonth >> number [
	"What a date with digits shows."

	^ number
]

{ #category : 'initialization' }
MFCalendarMonth >> number: aNumber [

	number := aNumber
]

{ #category : 'accessing' }
MFCalendarMonth >> position [
	"My place in the year, from 1."

	^ position ifNil: [ number ]
]

{ #category : 'initialization' }
MFCalendarMonth >> position: aNumber [

	position := aNumber
]

{ #category : 'printing' }
MFCalendarMonth >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self code;
		nextPut: $)
]
