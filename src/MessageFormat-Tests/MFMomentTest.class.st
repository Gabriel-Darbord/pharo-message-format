Class {
	#name : 'MFMomentTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'private' }
MFMomentTest >> fieldsOf: aMoment [

	^ {
		  aMoment year.
		  aMoment month.
		  aMoment day.
		  aMoment hour.
		  aMoment minute.
		  aMoment second.
		  aMoment offset }
]

{ #category : 'tests' }
MFMomentTest >> testFloatingMomentKeepsItsClock [

	| moment |
	moment := (MFMoment readFrom: '2026-07-01T12:00:00') inZone: (MFTimeZone named: 'Europe/Paris').
	self assert: (self fieldsOf: moment) equals: #( 2026 7 1 12 0 0 7200 ).
	self assert: moment isDaylight
]

{ #category : 'tests' }
MFMomentTest >> testLeapYear [

	self assert: (MFMoment readFrom: '2028-02-29') day equals: 29.
	self assert: (MFMoment readFrom: '2000-02-29') day equals: 29.
	self assert: (MFMoment readFrom: '1900-02-29') isNil
]

{ #category : 'tests' }
MFMomentTest >> testObjectsOfPharo [

	| moment object |
	object := DateAndTime
		          year: 2026
		          month: 7
		          day: 1
		          hour: 12
		          minute: 30
		          second: 5
		          offset: 2 hours.
	moment := MFMoment fromDateAndTime: object.
	self assert: (self fieldsOf: moment) equals: #( 2026 7 1 12 30 5 7200 ).
	self assert: moment asDateOrTime equals: object.
	self assert: (self fieldsOf: (MFMoment fromDate: (Date year: 2026 month: 7 day: 1))) equals: #( 2026 7 1 0 0 0 nil )
]

{ #category : 'tests' }
MFMomentTest >> testOtherZone [

	| moment |
	moment := MFMoment readFrom: '2026-07-01T23:30:00Z'.
	self assert: (self fieldsOf: (moment inZone: (MFTimeZone named: 'Asia/Tokyo'))) equals: #( 2026 7 2 8 30 0 32400 ).
	self assert: (self fieldsOf: (moment inZone: (MFTimeZone named: '-05:00'))) equals: #( 2026 7 1 18 30 0 -18000 )
]

{ #category : 'tests' }
MFMomentTest >> testReadDate [

	| moment |
	moment := MFMoment readFrom: '2026-01-02'.
	self assert: (self fieldsOf: moment) equals: #( 2026 1 2 0 0 0 nil ).
	self assert: moment hasDate.
	self deny: moment hasTime.
	self assert: moment isFloating
]

{ #category : 'tests' }
MFMomentTest >> testReadDateAndTime [

	self assert: (self fieldsOf: (MFMoment readFrom: '2026-01-02T15:04:06')) equals: #( 2026 1 2 15 4 6 nil ).
	self assert: (self fieldsOf: (MFMoment readFrom: '2026-01-02T15:04:06Z')) equals: #( 2026 1 2 15 4 6 0 ).
	self assert: (self fieldsOf: (MFMoment readFrom: '2026-01-02T15:04:06.789-03:30')) equals: #( 2026 1 2 15 4 6 -12600 )
]

{ #category : 'tests' }
MFMomentTest >> testReadOtherTexts [
	"Only what the standard asks for, and only days and times that exist."

	#( '' '2026' '2026-1-2' '2026-01-02 15:04:06' '2026-01-02T15:04' '2026-02-29' '2026-13-01' '2026-01-02T24:00:00'
	   '2026-01-02T15:60:00' '2026-01-02T15:04:06.' '2026-01-02T15:04:06+1:00' '2026-01-02T15:04:06ZZ' '02/01/2026' 'today' ) do: [
		:each | self assert: (MFMoment readFrom: each) isNil description: each ]
]

{ #category : 'tests' }
MFMomentTest >> testSkippedAndDoubledTimes [
	"In Paris the clocks go from 2 to 3 on 2026-03-29, and from 3 to 2 on 2026-10-25."

	| paris |
	paris := MFTimeZone named: 'Europe/Paris'.
	self assert: (self fieldsOf: ((MFMoment readFrom: '2026-03-29T02:30:00') inZone: paris)) equals: #( 2026 3 29 3 30 0 7200 ).
	self assert: (self fieldsOf: ((MFMoment readFrom: '2026-10-25T02:30:00') inZone: paris)) equals: #( 2026 10 25 2 30 0 7200 ).
	self assert: (self fieldsOf: ((MFMoment readFrom: '2026-10-25T01:30:00Z') inZone: paris)) equals: #( 2026 10 25 2 30 0 3600 )
]

{ #category : 'tests' }
MFMomentTest >> testTimeAlone [
	"Without a date nobody knows the distance from UTC."

	| moment |
	moment := MFMoment fromTime: (Time hour: 15 minute: 4 second: 6).
	self deny: moment hasDate.
	self assert: (moment inZone: (MFTimeZone named: 'Europe/Paris')) isFloating.
	self assert: moment asDateOrTime equals: (Time hour: 15 minute: 4 second: 6)
]
