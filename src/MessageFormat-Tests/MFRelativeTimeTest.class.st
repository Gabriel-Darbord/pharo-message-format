"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFRelativeTimeTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFRelativeTimeTest >> assert: aText to: anotherText is: aNumber unit: aString [
	"The way back has the same number below zero, but for the months whose last days are cut."

	self
		assert: (MFRelativeTime from: (MFMoment readFrom: aText) to: (MFMoment readFrom: anotherText))
		equals: (MFRelativeTime number: aNumber unit: aString)
]

{ #category : 'tests' }
MFRelativeTimeTest >> testCalendarDays [
	"26 hours can be two days of the calendar, and 47 hours one."

	self
		assert: '2026-12-21T23:00:00Z'
		to: '2026-12-23T01:00:00Z'
		is: 2
		unit: 'day'.
	self
		assert: '2026-12-21T00:30:00Z'
		to: '2026-12-22T23:30:00Z'
		is: 1
		unit: 'day'.
	self
		assert: '2026-12-23T01:00:00Z'
		to: '2026-12-21T23:00:00Z'
		is: -2
		unit: 'day'.
	self
		assert: '2026-12-25'
		to: '2026-12-25'
		is: 0
		unit: 'day'.
	self
		assert: '2026-12-25'
		to: '2026-12-31'
		is: 6
		unit: 'day'
]

{ #category : 'tests' }
MFRelativeTimeTest >> testDateAndTime [

	| now |
	now := DateAndTime fromString: '2026-12-25T10:00:00+01:00'.
	self assert: (MFRelativeTime from: now to: now - 90 minutes) equals: (MFRelativeTime number: -1 unit: 'hour').
	self assert: (MFRelativeTime from: now asDate to: (now asDate addDays: 1)) equals: (MFRelativeTime number: 1 unit: 'day')
]

{ #category : 'tests' }
MFRelativeTimeTest >> testLargeUnits [

	self
		assert: '2026-12-25'
		to: '2027-01-01'
		is: 1
		unit: 'week'.
	self
		assert: '2026-12-25'
		to: '2027-01-24'
		is: 4
		unit: 'week'.
	self
		assert: '2026-12-25'
		to: '2027-01-25'
		is: 1
		unit: 'month'.
	self
		assert: '2026-01-31'
		to: '2026-02-28'
		is: 4
		unit: 'week'.
	self
		assert: '2026-12-25'
		to: '2027-12-24'
		is: 11
		unit: 'month'.
	self
		assert: '2026-12-25'
		to: '2027-12-25'
		is: 1
		unit: 'year'.
	self
		assert: '2026-12-25'
		to: '2024-12-26'
		is: -1
		unit: 'year'.
	self
		assert: '2026-03-10'
		to: '2026-02-10'
		is: -1
		unit: 'month'
]

{ #category : 'tests' }
MFRelativeTimeTest >> testOnlyOneZone [
	"A clock without a zone is read in the zone of the other date, whichever comes first."

	| floating zoned |
	floating := MFMoment readFrom: '2026-01-01T10:00:00'.
	zoned := MFMoment readFrom: '2026-01-01T12:00:00+05:00'.
	self assert: (MFRelativeTime from: floating to: zoned) equals: (MFRelativeTime number: 2 unit: 'hour').
	self assert: (MFRelativeTime from: zoned to: floating) equals: (MFRelativeTime number: -2 unit: 'hour')
]

{ #category : 'tests' }
MFRelativeTimeTest >> testSmallUnits [

	self
		assert: '2026-12-25T10:00:00Z'
		to: '2026-12-25T10:00:59Z'
		is: 59
		unit: 'second'.
	self
		assert: '2026-12-25T10:00:00Z'
		to: '2026-12-25T10:01:59Z'
		is: 1
		unit: 'minute'.
	self
		assert: '2026-12-25T10:00:00Z'
		to: '2026-12-25T09:00:01Z'
		is: -59
		unit: 'minute'.
	self
		assert: '2026-12-25T10:00:00Z'
		to: '2026-12-26T09:59:59Z'
		is: 23
		unit: 'hour'.
	self
		assert: '2026-12-25T10:00:00Z'
		to: '2026-12-26T10:00:00Z'
		is: 1
		unit: 'day'
]

{ #category : 'tests' }
MFRelativeTimeTest >> testZoneOfTheFirstDate [
	"In Paris it is already Friday. The same two moments are one day apart in one zone, and two in another one."

	self
		assert: '2026-12-25T00:30:00+01:00'
		to: '2026-12-26T23:10:00Z'
		is: 2
		unit: 'day'.
	self
		assert: '2026-12-24T23:30:00Z'
		to: '2026-12-26T23:10:00Z'
		is: 2
		unit: 'day'.
	self
		assert: '2026-12-25T01:30:00+02:00'
		to: '2026-12-26T21:10:00Z'
		is: 1
		unit: 'day'.
	self
		assert: '2026-12-24T23:30:00Z'
		to: '2026-12-26T21:10:00Z'
		is: 2
		unit: 'day'
]
