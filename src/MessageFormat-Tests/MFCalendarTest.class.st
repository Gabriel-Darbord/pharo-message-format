"
I test the calendars: their dates in both directions, and how languages write them. MFCalendarComparison compares each day of 1900 to 2100 with Node, so I keep one date of each calendar and the special cases.
"
Class {
	#name : 'MFCalendarTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFCalendarTest >> assert: aSkeleton of: aString in: aLanguage calendar: aName writes: expected [

	| format |
	format := MFDateFormat locale: (self locale: aLanguage) skeleton: aSkeleton calendar: (MFCalendar named: aName).
	self assert: (self plain: (format textFor: (MFMoment readFrom: aString))) equals: (self unescaped: expected)
]

{ #category : 'utilities' }
MFCalendarTest >> dateOf: aGregorianDate in: aName [

	^ (MFCalendar named: aName) dateOf: (Date readFrom: aGregorianDate pattern: 'yyyy-mm-dd')
]

{ #category : 'tests' }
MFCalendarTest >> testBackToTheSameDay [

	MFCalendar names do: [ :each |
			| calendar |
			calendar := MFCalendar named: each.
			#( '1900-01-01' '1999-12-31' '2024-02-29' '2100-12-31' ) do: [ :day |
					| date |
					date := self dateOf: day in: each.
					self
						assert: (calendar year: date year monthCode: date month code day: date day) julianDay
						equals: (Date readFrom: day pattern: 'yyyy-mm-dd') julianDayNumber ] ]
]

{ #category : 'tests' }
MFCalendarTest >> testCalendarOfTheLanguage [

	self assert: (MFCalendar for: (self locale: 'th-u-ca-buddhist')) name equals: 'buddhist'.
	self assert: (MFCalendar for: (self locale: 'th')) name equals: 'gregory'.
	self assert: (MFCalendar for: (self locale: 'ar-u-ca-islamic-umalqura')) name equals: 'islamic-umalqura'
]

{ #category : 'tests' }
MFCalendarTest >> testCalendarsThatAreRefused [

	#( 'islamic' 'islamic-rgsa' 'klingon' '' ) do: [ :each | self should: [ MFCalendar named: each ] raise: MFUnsupportedCalendar ].
	self
		should: [ MFCalendar named: 'islamic' ]
		raise: MFUnsupportedCalendar
		whoseDescriptionIncludes: 'islamic-umalqura'
		description: 'The text says what to choose'
]

{ #category : 'tests' }
MFCalendarTest >> testChineseLeapMonth [

	| date |
	date := self dateOf: '2025-07-25' in: 'chinese'.
	self assert: date month code equals: 'M06L'.
	self
		assert: {
				date year.
				date yearOfCycle.
				date day }
		equals: #( 2025 42 1 )
]

{ #category : 'tests' }
MFCalendarTest >> testDateOfTheProgram [
	"The date that comes back is equal to the one that a program makes."

	| date |
	date := Date year: 2024 month: 4 day: 23.
	self assert: ((MFCalendar named: 'hebrew') dateOf: date) asDate equals: date
]

{ #category : 'tests' }
MFCalendarTest >> testDatesThatAreNoIntegers [

	| calendar |
	calendar := MFCalendar named: 'hebrew'.
	self should: [ calendar year: 5784 month: 1 day: 1.5 ] raise: MFError.
	self should: [ calendar year: 5784 monthCode: 'M01' day: 3 / 2 ] raise: MFError.
	self should: [ calendar year: 5784.5 month: 1 day: 1 ] raise: MFError
]

{ #category : 'tests' }
MFCalendarTest >> testHebrewLeapYear [
	"5784 has two months of Adar. The first is the added one, and the second has the holidays of Adar."

	| first second usual |
	first := self dateOf: '2024-02-23' in: 'hebrew'.
	second := self dateOf: '2024-03-24' in: 'hebrew'.
	usual := self dateOf: '2025-03-14' in: 'hebrew'.
	self assert: first month isLeap.
	self
		assert: ({
				 first.
				 second.
				 usual } collect: [ :each | each month code ])
		equals: #( 'M05L' 'M06' 'M06' ).
	self
		assert: ({
				 first.
				 second.
				 usual } collect: [ :each | each day ])
		equals: #( 14 14 14 )
]

{ #category : 'tests' }
MFCalendarTest >> testJapaneseEras [
	"The era changed inside a year, and not on the first of January."

	| before after |
	before := self dateOf: '2019-04-30' in: 'japanese'.
	after := self dateOf: '2019-05-01' in: 'japanese'.
	self
		assert: {
				before yearOfEra.
				after yearOfEra }
		equals: #( 31 1 ).
	self deny: before era equals: after era
]

{ #category : 'tests' }
MFCalendarTest >> testJapaneseYearHasNoZero [
	"Before the sign for a year, the year has no zero in front and keeps the digits of Latin, as the numbers `jpanyear` of CLDR say."

	self
		assert: 'yyMMMMd'
		of: '2023-03-02'
		in: 'ja'
		calendar: 'japanese'
		writes: '\u4EE4\u548C5\u5E743\u67082\u65E5'.
	self
		assert: 'yyMMMMd'
		of: '2023-03-02'
		in: 'ja-u-nu-arab'
		calendar: 'japanese'
		writes: '\u4EE4\u548C5\u5E74\u0663\u6708\u0662\u65E5'.
	self
		assert: 'yyMd'
		of: '2023-03-02'
		in: 'ja'
		calendar: 'japanese'
		writes: 'R05/3/2'
]

{ #category : 'tests' }
MFCalendarTest >> testOneDateInEachCalendar [

	#( #( 'buddhist' 2569 7 1 ) #( 'japanese' 2026 7 1 ) #( 'roc' 115 7 1 ) #( 'persian' 1405 4 10 ) #( 'hebrew' 5786 10 16 )
	   #( 'coptic' 1742 10 24 ) #( 'ethiopic' 2018 10 24 ) #( 'ethioaa' 7518 10 24 ) #( 'indian' 1948 4 10 ) #( 'islamic-civil'
	      1448 1 15 ) #( 'islamic-tbla' 1448 1 16 ) #( 'islamic-umalqura' 1448 1 16 ) #( 'chinese' 2026 5 17 )
	   #( 'dangi' 2026 5 17 ) ) do: [ :each |
			| date |
			date := self dateOf: '2026-07-01' in: each first.
			self
				assert: {
						each first.
						date year.
						date month number.
						date day }
				equals: each ]
]

{ #category : 'tests' }
MFCalendarTest >> testOwnPatternBeforeSharedOne [
	"Two patterns are equally near. The one for `yyyyMMMEd` is the same as the shared one, but English of India states it for the Islamic calendar itself."

	self
		assert: 'yMMMMEEEdd'
		of: '1977-02-19'
		in: 'en-IN'
		calendar: 'islamic-umalqura'
		writes: 'Sat, 01 Rabi\u02BB I, 1397 AH'
]

{ #category : 'tests' }
MFCalendarTest >> testOwnPatternsFirst [
	"Two patterns of Tigrinya are equally near: `MMM d` under `MMMd`, which is only for the Islamic calendar, and `dd MMMM` under `MMMMdd`, which all calendars share."

	self
		assert: 'MMMdd'
		of: '2075-06-17'
		in: 'ti'
		calendar: 'islamic-tbla'
		writes: 'Raj. 04'
]

{ #category : 'tests' }
MFCalendarTest >> testSearchWithHoursOfTwelve [
	"The letters K and h ask for the same pattern: only the first hour of the day is written in another way."

	self
		assert: 'yMMMdKm'
		of: '2026-07-01T00:05:00'
		in: 'ja'
		calendar: 'gregory'
		writes: '2026\u5E747\u67081\u65E5 \u5348\u524D0:05'
]

{ #category : 'tests' }
MFCalendarTest >> testTexts [

	self
		assert: 'yMMMMd'
		of: '2024-02-23'
		in: 'en'
		calendar: 'hebrew'
		writes: '14 Adar I 5784'.
	self
		assert: 'yMMMMd'
		of: '2024-02-23'
		in: 'he'
		calendar: 'hebrew'
		writes: '14 \u05D1\u05D0\u05D3\u05E8 \u05D0\u05F3 5784'.
	self
		assert: 'yMMMMd'
		of: '2026-07-01'
		in: 'ja'
		calendar: 'japanese'
		writes: '\u4EE4\u548C8\u5E747\u67081\u65E5'.
	self
		assert: 'yMMMMd'
		of: '2026-07-01'
		in: 'en'
		calendar: 'islamic-umalqura'
		writes: 'Muharram 16, 1448 AH'.
	self
		assert: 'yMMMMd'
		of: '2026-07-01'
		in: 'fr'
		calendar: 'coptic'
		writes: '24 ba\u2019ounah 1742 ap. D.'.
	self
		assert: 'yMMMMd'
		of: '2025-07-25'
		in: 'en'
		calendar: 'chinese'
		writes: 'Sixth Monthbis 1, 2025(yi-si)'
]

{ #category : 'tests' }
MFCalendarTest >> testUmmAlQuraAtTheEndOfItsTable [
	"The days are the ones of Node, up to the last year of the table."

	| calendar |
	calendar := MFCalendar named: 'islamic-umalqura'.
	#( #( 1597 1 2514009 ) #( 1598 11 2514659 ) #( 1600 10 2515338 ) #( 1601 1 2515427 ) ) do: [ :each |
		self assert: (calendar year: each first month: each second day: 1) julianDay equals: each third ]
]

{ #category : 'tests' }
MFCalendarTest >> testUmmAlQuraOutsideItsTable [
	"The table of the months ends with the year 1600. The civil calendar takes over, and no day is lost."

	| calendar first last |
	calendar := MFCalendar named: 'islamic-umalqura'.
	first := calendar year: 1601 month: 1 day: 1.
	last := calendar dateAtJulianDay: first julianDay - 1.
	self
		assert: {
				last year.
				last month number.
				last day }
		equals: {
				1600.
				12.
				last month length }
]

{ #category : 'tests' }
MFCalendarTest >> testWrongDates [
	"5785 has no leap month, and its first month has 30 days."

	| hebrew |
	hebrew := MFCalendar named: 'hebrew'.
	self should: [ hebrew year: 5785 monthCode: 'M05L' day: 1 ] raise: MFError.
	self should: [ hebrew year: 5785 month: 1 day: 31 ] raise: MFError
]

{ #category : 'tests' }
MFCalendarTest >> testYearsBeforeTheFirst [
	"A calendar without an era for them counts them below zero, with the sign of the language."

	self
		assert: 'yMMMd'
		of: '0600-02-03'
		in: 'en'
		calendar: 'persian'
		writes: 'Bahman 14, -22 AP'.
	self
		assert: 'y'
		of: '0600-02-03'
		in: 'fa'
		calendar: 'persian'
		writes: '\u200E\u2212\u06F2\u06F2'.
	self
		assert: 'yMMMd'
		of: '0600-02-03'
		in: 'en'
		calendar: 'roc'
		writes: 'Feb 3, 1312 B.R.O.C.'
]
