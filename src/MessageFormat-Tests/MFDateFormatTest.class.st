Class {
	#name : 'MFDateFormatTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFDateFormatTest >> assert: aSkeleton of: aString in: aLanguage writes: expected [

	| text |
	text := (MFDateFormat locale: (self locale: aLanguage) skeleton: aSkeleton) textFor: (MFMoment readFrom: aString).
	self assert: (self plain: text) equals: expected
]

{ #category : 'tests' }
MFDateFormatTest >> testDateAndTimeAreJoined [

	self
		assert: 'yMMMMdjm'
		of: '2026-07-01T14:05:09'
		in: 'en'
		writes: 'July 1, 2026 at 2:05 PM'.
	self
		assert: 'yMMMdjm'
		of: '2026-07-01T14:05:09'
		in: 'en'
		writes: 'Jul 1, 2026, 2:05 PM'
]

{ #category : 'tests' }
MFDateFormatTest >> testDayPeriods [

	self
		assert: 'Bhm'
		of: '2026-07-01T14:05:09'
		in: 'en'
		writes: '2:05 in the afternoon'.
	self
		assert: 'Bh'
		of: '2026-07-01T12:00:00'
		in: 'en'
		writes: '12 noon'.
	self
		assert: 'Bhm'
		of: '2026-07-01T12:30:00'
		in: 'en'
		writes: '12:30 in the afternoon'.
	self
		assert: 'Bhm'
		of: '2026-07-01T23:30:00'
		in: 'en'
		writes: '11:30 at night'
]

{ #category : 'tests' }
MFDateFormatTest >> testDirectionMarksOfTheDistance [

	| names mark |
	mark := (Character codePoint: 16r200E) asString.
	names := MFZoneNames for: (self locale: 'he').
	self assert: (names offsetTextFor: -9000 isLong: false) equals: 'GMT-2:30' , mark , mark.
	self assert: (names offsetTextFor: -10800 isLong: false) equals: 'GMT-3' , mark
]

{ #category : 'tests' }
MFDateFormatTest >> testEras [

	| moment |
	self
		assert: 'Gy'
		of: '0044-03-15'
		in: 'en'
		writes: '44 AD'.
	moment := MFMoment
		          year: -43
		          month: 3
		          day: 15
		          seconds: 0
		          offset: nil.
	self assert: ((MFDateFormat locale: (self locale: 'en') skeleton: 'Gy') textFor: moment) equals: '44 BC'
]

{ #category : 'tests' }
MFDateFormatTest >> testEveryZoneHasItsNames [
	"The times at which a zone changes its names can all be read."

	| names |
	names := MFZoneNames for: (self locale: 'en').
	(self data supplementalAt: 'zoneGroups') keysDo: [ :each |
		self
			write: each
			offset: 0
			rule: 'GMT0'
			in: MFTimeZoneFiles default directory.
		#( '1960-01-01T00:00:00Z' '2026-01-01T00:00:00Z' ) do: [ :text |
			| moment |
			moment := (MFMoment readFrom: text) inZone: (MFTimeZone named: each).
			self deny: (names nameFor: moment isLong: true) equals: '' ] ]
]

{ #category : 'tests' }
MFDateFormatTest >> testHourOfTheRegion [

	self
		assert: 'jm'
		of: '2026-07-01T14:05:09'
		in: 'en'
		writes: '2:05 PM'.
	self
		assert: 'jm'
		of: '2026-07-01T14:05:09'
		in: 'en-GB'
		writes: '14:05'.
	self
		assert: 'jm'
		of: '2026-07-01T00:05:09'
		in: 'en'
		writes: '12:05 AM'.
	self
		assert: 'hm'
		of: '2026-07-01T00:05:09'
		in: 'ja'
		writes: '午前0:05'
]

{ #category : 'tests' }
MFDateFormatTest >> testMissingFieldIsAppended [

	self
		assert: 'Gyjm'
		of: '2026-07-01T14:05:09'
		in: 'de'
		writes: '2026 n. Chr., 14:05'
]

{ #category : 'tests' }
MFDateFormatTest >> testNarrowSpace [

	self
		assert: ((MFDateFormat locale: (self locale: 'en') skeleton: 'jm') textFor: (MFMoment readFrom: '2026-07-01T14:05:09'))
		equals: '2:05' , (Character codePoint: 16r202F) asString , 'PM'
]

{ #category : 'tests' }
MFDateFormatTest >> testNearestSkeleton [
	"No language lists `yMMMMEEEEd`; the lengths of the nearest pattern change."

	self
		assert: 'yMMMMEEEEd'
		of: '2026-07-01'
		in: 'en'
		writes: 'Wednesday, July 1, 2026'.
	self
		assert: 'yyyyMMdd'
		of: '2026-07-01'
		in: 'en'
		writes: '07/01/2026'
]

{ #category : 'tests' }
MFDateFormatTest >> testNumberOfAWeekday [
	"Saturday 10 January 2026. The week starts on Sunday in the United States, on Monday in Germany, and on Saturday in Egypt."

	#( 'en-US' '7' 'de' '6' 'fr-EG' '1' ) pairsDo: [ :language :number |
			| format |
			format := MFDateFormat locale: (self locale: language) pattern: (MFDatePattern from: 'e').
			self assert: (format textFor: (MFMoment readFrom: '2026-01-10')) equals: number ]
]

{ #category : 'tests' }
MFDateFormatTest >> testPatternOfTheProgram [

	| format |
	format := MFDateFormat locale: (self locale: 'fr') pattern: (MFDatePattern from: 'EEEE d MMMM').
	self assert: (format textFor: (MFMoment readFrom: '2026-07-01')) equals: 'mercredi 1 juillet'
]

{ #category : 'tests' }
MFDateFormatTest >> testSkeletonOfTheLanguage [

	self
		assert: 'yMMMd'
		of: '2026-07-01'
		in: 'en'
		writes: 'Jul 1, 2026'.
	self
		assert: 'yMMMd'
		of: '2026-07-01'
		in: 'en-GB'
		writes: '1 Jul 2026'.
	self
		assert: 'yMd'
		of: '2026-07-01'
		in: 'de'
		writes: '1.7.2026'.
	self
		assert: 'MMMMd'
		of: '2026-07-01'
		in: 'es'
		writes: '1 de julio'
]

{ #category : 'tests' }
MFDateFormatTest >> testStandAloneMonth [
	"Polish and Czech have two forms of the name of a month."

	self
		assert: 'MMMM'
		of: '2026-07-01'
		in: 'pl'
		writes: 'lipiec'.
	self
		assert: 'MMMMd'
		of: '2026-07-01'
		in: 'pl'
		writes: '1 lipca'
]

{ #category : 'tests' }
MFDateFormatTest >> testYearOfAWeekIsTheYear [
	"The data of ksh has `Y-MM` under `yM`. As the year of a week it would be wrong in the last days of December."

	self
		assert: 'yM'
		of: '2024-12-31'
		in: 'ksh'
		writes: '2024-12'
]

{ #category : 'tests' }
MFDateFormatTest >> testZoneNames [
	"Greek and Hebrew write marks around the distance, and the marks after the minutes go away with them."

	| names moment |
	moment := [ :text :zone | (MFMoment readFrom: text) inZone: (MFTimeZone named: zone) ].
	names := MFZoneNames for: (self locale: 'en').
	self assert: (names nameFor: (moment value: '2026-01-01T00:00:00Z' value: 'America/New_York') isLong: false) equals: 'EST'.
	self
		assert: (names nameFor: (moment value: '2026-07-01T00:00:00Z' value: 'America/New_York') isLong: true)
		equals: 'Eastern Daylight Time'.
	self assert: (names nameFor: (moment value: '2026-07-01T00:00:00Z' value: 'Europe/Paris') isLong: false) equals: 'GMT+2'.
	self
		assert: (names nameFor: (moment value: '2026-07-01T00:00:00Z' value: 'Asia/Kolkata') isLong: true)
		equals: 'India Standard Time'.
	self assert: (names offsetTextFor: -12600 isLong: false) equals: 'GMT-3:30'.
	self assert: (names offsetTextFor: 7200 isLong: true) equals: 'GMT+02:00'.
	self assert: (names offsetTextFor: 561 isLong: true) equals: 'GMT+00:09:21'.
	names := MFZoneNames for: (self locale: 'fr').
	self assert: (names offsetTextFor: -12600 isLong: false) equals: 'UTC−3:30'
]

{ #category : 'tests' }
MFDateFormatTest >> testZoneNamesOfMonrovia [
	"Monrovia changed its clocks at 00:44:30, the only change in CLDR with seconds."

	| names nameOf |
	self
		write: 'Africa/Monrovia'
		offset: 0
		rule: 'GMT0'
		in: MFTimeZoneFiles default directory.
	names := MFZoneNames for: (self locale: 'en').
	nameOf := [ :text :isLong | names nameFor: ((MFMoment readFrom: text) inZone: (MFTimeZone named: 'Africa/Monrovia')) isLong: isLong ].
	self assert: (nameOf value: '1972-01-07T00:44:29Z' value: true) equals: 'GMT+00:00'.
	self assert: (nameOf value: '1972-01-07T00:44:30Z' value: true) equals: 'Greenwich Mean Time'.
	self assert: (nameOf value: '2026-01-01T00:00:00Z' value: false) equals: 'GMT'
]
