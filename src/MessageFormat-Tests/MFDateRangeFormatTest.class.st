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
MFDateRangeFormatTest >> testZoneOfTheFirstDate [

	self
		assert: 'jm'
		from: '2026-01-10T14:00:00+01:00'
		to: '2026-01-10T14:30:00Z'
		in: 'en'
		writes: '2:00 \u2013 3:30 PM'
]
