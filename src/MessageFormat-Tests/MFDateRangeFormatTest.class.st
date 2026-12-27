"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFDateRangeFormatTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFDateRangeFormatTest >> assert: aSkeleton from: aString to: anotherString in: aLanguage writes: expected [

	| text |
	text := (MFDateRangeFormat locale: (self locale: aLanguage) skeleton: aSkeleton)
		        textFrom: (MFMoment readFrom: aString)
		        to: (MFMoment readFrom: anotherString).
	self
		assert: ((self plain: text) copyReplaceAll: (Character codePoint: 16r2009) asString with: ' ')
		equals: (self unescaped: expected)
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testErasAndTimesWithSeconds [
	"CLDR has no ranges of times with seconds. Both dates still get the year and the era, or they would look the same."

	| format |
	format := MFDateRangeFormat locale: (self locale: 'en') skeleton: 'MMMdjms' calendar: (MFCalendar named: 'japanese').
	self
		assert:
			((self plain: (format textFrom: (MFMoment readFrom: '1989-05-01T04:12:34') to: (MFMoment readFrom: '2019-05-01T04:12:34')))
				 copyReplaceAll: (Character codePoint: 16r2009) asString
				 with: ' ')
		equals: (self unescaped: 'May 1, 1 Heisei, 4:12:34 AM \u2013 May 1, 1 Reiwa, 4:12:34 AM').
	self
		assert: 'djms'
		from: '2026-01-10T04:12:34'
		to: '2026-02-10T04:12:34'
		in: 'en'
		writes: '1/10, 4:12:34 AM \u2013 2/10, 4:12:34 AM'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testFinerPartsOfTheDay [
	"The rules of Chinese serve all its scripts."

	self
		assert: 'jm'
		from: '2026-01-10T01:17:00'
		to: '2026-01-10T01:38:00'
		in: 'zh-Hant'
		writes: '\u51CC\u66681:17\u81F31:38'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testLanguages [

	self
		assert: 'yMMMd'
		from: '2026-01-10'
		to: '2026-01-12'
		in: 'en'
		writes: 'Jan 10 \u2013 12, 2026'.
	self
		assert: 'MMMMd'
		from: '2026-01-10'
		to: '2026-01-12'
		in: 'de'
		writes: '10.\u201312. Januar'.
	self
		assert: 'yMMMd'
		from: '2026-01-10'
		to: '2026-02-12'
		in: 'ja'
		writes: '2026/01/10\uFF5E2026/02/12'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testMissingMonthIsAdded [

	self
		assert: 'd'
		from: '2026-01-10'
		to: '2026-02-12'
		in: 'en'
		writes: '1/10 \u2013 2/12'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testOneDate [
	"What the reader does not see makes no range."

	self
		assert: 'yMMM'
		from: '2026-01-10'
		to: '2026-01-12'
		in: 'en'
		writes: 'Jan 2026'.
	self
		assert: 'yMMMd'
		from: '2026-01-10T10:00:00'
		to: '2026-01-10T12:00:00'
		in: 'en'
		writes: 'Jan 10, 2026'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testTimes [
	"PM is written once when both times have it."

	self
		assert: 'jm'
		from: '2026-01-10T14:00:00'
		to: '2026-01-10T15:30:00'
		in: 'en'
		writes: '2:00 \u2013 3:30 PM'.
	self
		assert: 'jm'
		from: '2026-01-10T10:00:00'
		to: '2026-01-10T15:30:00'
		in: 'en'
		writes: '10:00 AM \u2013 3:30 PM'.
	self
		assert: 'yMMMdjm'
		from: '2026-01-10T14:00:00'
		to: '2026-01-10T15:30:00'
		in: 'en'
		writes: 'Jan 10, 2026, 2:00 \u2013 3:30 PM'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testTimesOfTwoDays [
	"Times alone would look like one day, so the dates are written too."

	self
		assert: 'jm'
		from: '2026-01-10T14:00:00'
		to: '2026-01-11T15:30:00'
		in: 'en'
		writes: '1/10/2026, 2:00 PM \u2013 1/11/2026, 3:30 PM'
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testTwoLettersOfOneField [
	"The pattern of Persian for two months is `LLL - MMM y G`, with a word in the place of the line. Both letters are months."

	| format moments |
	format := MFDateRangeFormat locale: (self locale: 'fa') skeleton: 'yMMM' calendar: (MFCalendar named: 'japanese').
	moments := #( '2045-03-10' '2045-04-22' ) collect: [ :each | MFMoment readFrom: each ].
	self
		assert: (format textFrom: moments first to: moments last)
		equals:
		(self unescaped: '\u0645\u0627\u0631\u0633 \u062A\u0627 \u0622\u0648\u0631\u06CC\u0644 \u06F2\u06F7 \u0631\u06CC\u0648\u0627')
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testYearsOfTwoEras [
	"The pattern of Hausa for a year has no era. Two eras need it, but no month."

	| format moments |
	format := MFDateRangeFormat locale: (self locale: 'ha') skeleton: 'y' calendar: (MFCalendar named: 'japanese').
	moments := #( '2004-05-15' '2047-04-23' ) collect: [ :each | MFMoment readFrom: each ].
	self assert: (format textFrom: moments first to: moments last) equals: (self unescaped: 'Heisei 16\u2009\u2013\u2009Reiwa 29')
]

{ #category : 'tests' }
MFDateRangeFormatTest >> testZoneOfTheFirstDate [

	self
		assert: 'jm'
		from: '2026-01-10T14:00:00+01:00'
		to: '2026-01-10T14:30:00Z'
		in: 'en'
		writes: '2:00 \u2013 3:30 PM'
]
