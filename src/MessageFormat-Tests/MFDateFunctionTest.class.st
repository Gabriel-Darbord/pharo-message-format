Class {
	#name : 'MFDateFunctionTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFDateFunctionTest >> assert: aSource writes: expected error: aType [

	self
		assert: aSource
		with: self values
		writes: expected
		errors: { aType }
]

{ #category : 'asserting' }
MFDateFunctionTest >> assert: aSource writes: expected in: aLanguage [

	locale := aLanguage.
	self assert: aSource with: self values writes: expected
]

{ #category : 'tests' }
MFDateFunctionTest >> testCalendars [
	"The option is stronger than the name of the language, and the next function keeps it."

	self assert: '{$d :date calendar=buddhist}' writes: 'Jul 1, 2569 BE' in: 'en'.
	self assert: '{$d :date calendar=gregorian}' writes: 'Jul 1, 2026' in: 'en'.
	self assert: '{$d :datetime}' writes: '16 Tamuz 5786, 2:05 PM' in: 'en-u-ca-hebrew'.
	self assert: '{$d :date calendar=gregory}' writes: 'Jul 1, 2026' in: 'en-u-ca-hebrew'.
	self assert: '.local $a = {$d :date calendar=hebrew} {{{$a :date length=long}}}' writes: '16 Tamuz 5786' in: 'en'.
	self
		assert: '{$d :date calendar=hebrew pharo:to=|2026-07-20|}'
		writes: (self unescaped: '16 Tamuz\u2009\u2013\u20096 Av 5786')
		in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testCalendarsThatAreRefused [
	"Nobody can compute the first, and the names of the second are not loaded. The date is still written."

	self assert: '{$d :date calendar=islamic}' writes: 'Jul 1, 2026' error: 'unsupported-operation'.
	self assert: '{$d :date calendar=klingon}' writes: 'Jul 1, 2026' error: 'unsupported-operation'.
	MFLocaleData current: ((MFLocaleData on: MFLocaleData defaultDirectory)
			 load: 'en';
			 yourself).
	self assert: '{$d :date calendar=hebrew}' writes: 'Jul 1, 2026' error: 'unsupported-operation'.
	MFLocaleData current loadCalendar: 'hebrew'.
	self assert: '{$d :date calendar=hebrew}' writes: '16 Tamuz 5786' in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testCalendarsWithoutAFunction [
	"A date without a function is written in the Gregorian calendar too when the one of the language cannot serve, and the error says why."

	| day range |
	day := Date year: 2026 month: 7 day: 1.
	range := MFRange from: day to: (Date year: 2026 month: 7 day: 3).
	MFLocaleData current: ((MFLocaleData on: MFLocaleData defaultDirectory)
			 load: 'en';
			 yourself).
	#( 'en-u-ca-hebrew' 'en-u-ca-islamic' ) do: [ :each |
			locale := each.
			self
				assert: '{$d}'
				with: { ('d' -> day) }
				writes: 'Jul 1, 2026'
				errors: #( 'unsupported-operation' ).
			self
				assert: '{$d} {$d :date}'
				with: { ('d' -> day) }
				writes: 'Jul 1, 2026 Jul 1, 2026'
				errors: #( 'unsupported-operation' 'unsupported-operation' ).
			self
				assert: '{$d}'
				with: { ('d' -> range) }
				writes: (self unescaped: 'Jul 1\u2009\u2013\u20093, 2026')
				errors: #( 'unsupported-operation' ).
			self
				assert: '{$d :pharo:list}'
				with: { ('d' -> { day }) }
				writes: 'Jul 1, 2026'
				errors: #( 'unsupported-operation' ) ].
	MFLocaleData current loadCalendar: 'hebrew'.
	locale := 'en-u-ca-hebrew'.
	self assert: '{$d}' with: { ('d' -> day) } writes: '16 Tamuz 5786'
]

{ #category : 'tests' }
MFDateFunctionTest >> testDefaults [

	self assert: '{$d :datetime}' writes: 'Jul 1, 2026, 2:05 PM' in: 'en'.
	self assert: '{$d :date}' writes: 'Jul 1, 2026' in: 'en'.
	self assert: '{$d :time}' writes: '2:05 PM' in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testFieldsAndLengths [

	self assert: '{$d :date length=long fields=year-month-day-weekday}' writes: 'Wednesday, July 1, 2026' in: 'en'.
	self assert: '{$d :date length=short}' writes: '7/1/26' in: 'en'.
	self assert: '{$d :date length=short fields=month-day}' writes: '7/1' in: 'en'.
	self assert: '{$d :date length=long fields=weekday}' writes: 'Wednesday' in: 'en'.
	self assert: '{$d :date fields=weekday}' writes: 'Wed' in: 'en'.
	self assert: '{$d :date length=short fields=weekday}' writes: 'W' in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testFloatingValueHasNoZone [

	self assert: '{|2026-07-01T14:05:09| :datetime timeZoneStyle=long}' writes: 'Jul 1, 2026, 2:05 PM'
]

{ #category : 'tests' }
MFDateFunctionTest >> testHours [

	self assert: '{$d :time precision=hour hour12=true}' writes: '2 PM' in: 'en'.
	self assert: '{$d :time precision=second hour12=false}' writes: '14:05:09' in: 'en'.
	self assert: '{$d :time}' writes: '14:05' in: 'en-u-hc-h23'.
	self assert: '{$d :time hour12=true}' writes: '2:05 PM' in: 'fr'
]

{ #category : 'tests' }
MFDateFunctionTest >> testLanguages [

	self assert: '{$d :datetime}' writes: '1 juil. 2026, 14:05' in: 'fr'.
	self assert: '{$d :datetime dateLength=long timePrecision=second}' writes: '1. Juli 2026 um 14:05:09' in: 'de'.
	self assert: '{$d :date length=long}' writes: '2026年7月1日' in: 'ja'.
	self assert: '{$d :date length=long}' writes: '१ जुलाई, २०२६' in: 'hi-u-nu-deva'
]

{ #category : 'tests' }
MFDateFunctionTest >> testLengthMustBeLiteral [

	self assert: '.local $l = {long} {{{$d :date length=$l}}}' writes: 'Jul 1, 2026' error: 'bad-option'
]

{ #category : 'tests' }
MFDateFunctionTest >> testNoSelection [

	self assert: '.input {$d :date} .match $d * {{x}}' writes: 'x' error: 'bad-selector'
]

{ #category : 'tests' }
MFDateFunctionTest >> testObjectsOfPharo [

	| values |
	values := {
		          ('date' -> (Date year: 2026 month: 7 day: 1)).
		          ('time' -> (Time hour: 9 minute: 5 second: 0)).
		          ('both' -> (DateAndTime
			            year: 2026
			            month: 7
			            day: 1
			            hour: 9
			            minute: 5
			            second: 0
			            offset: 2 hours)) }.
	self assert: '{$date} | {$time} | {$both}' with: values writes: 'Jul 1, 2026 | 9:05 AM | Jul 1, 2026, 9:05 AM'.
	self assert: '{$both :time timeZoneStyle=short}' with: values writes: '9:05 AM GMT+2'.
	self assert: '{$date :datetime}' with: values writes: 'Jul 1, 2026, 12:00 AM'.
	self
		assert: '{$time :date}'
		with: values
		writes: '{$time}'
		errors: #( 'bad-operand' )
]

{ #category : 'tests' }
MFDateFunctionTest >> testOldYears [

	self assert: '{|1776-07-04| :date length=short}' writes: '7/4/1776'.
	self assert: '{|0044-03-15| :date}' writes: 'Mar 15, 44 AD'
]

{ #category : 'tests' }
MFDateFunctionTest >> testOnlySomeOptionsAreInherited [
	"The length belongs to the expression, the time zone to the value."

	self assert: '.local $x = {$d :date length=long} {{{$x :date}}}' writes: 'Jul 1, 2026' in: 'en'.
	self
		assert: '.local $x = {$d :datetime timeZone=|Asia/Tokyo|} {{{$x :time timeZoneStyle=short}, {$x :date length=long}}}'
		writes: '11:05 PM GMT+9, July 1, 2026'
		in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testOperands [

	self assert: '{|2026-07-01| :time}' writes: '12:00 AM'.
	self assert: '{|hello| :date}' writes: '{|hello|}' error: 'bad-operand'.
	self assert: '{|2026-02-30| :date}' writes: '{|2026-02-30|}' error: 'bad-operand'.
	self assert: '{:date}' writes: '{:date}' error: 'bad-operand'.
	self assert: '{42 :date}' writes: '{|42|}' error: 'bad-operand'
]

{ #category : 'tests' }
MFDateFunctionTest >> testParts [

	self
		assert:
		((self resultOf: '{$d :date}' with: self values) parts first parts collect: [ :each | each type -> each value ] as: Array)
		equals: {
				(#month -> 'Jul').
				(#literal -> ' ').
				(#day -> '1').
				(#literal -> ', ').
				(#year -> '2026') }
]

{ #category : 'tests' }
MFDateFunctionTest >> testTimeZoneErrors [

	self assert: '{$d :datetime timeZone=|Europe/Nowhere|}' writes: '{$d}' error: 'bad-option'.
	self assert: '{$d :datetime timeZone=|+99:99|}' writes: '{$d}' error: 'bad-option'.
	self assert: '{|2026-07-01T14:05:09+99:99| :datetime}' writes: '{|2026-07-01T14:05:09+99:99|}' error: 'bad-operand'.
	self assert: '{|2026-07-01T14:05:09| :datetime timeZone=input}' writes: 'Jul 1, 2026, 2:05 PM' error: 'bad-operand'
]

{ #category : 'tests' }
MFDateFunctionTest >> testTimeZoneOfTheProgram [

	| message |
	message := self message: '{$d :datetime timeZoneStyle=short} {$d :time timeZone=input}'.
	message timeZone: 'Asia/Tokyo'.
	self assert: (self textOf: (message resultFor: self values)) equals: 'Jul 1, 2026, 11:05 PM GMT+9 2:05 PM'.
	message timeZone: 2 hours.
	self assert: (self plain: (message format: { 'd' -> '2026-07-01T14:05:09Z' })) equals: 'Jul 1, 2026, 4:05 PM GMT+2 2:05 PM'.
	self assert: '{|2026-07-01T14:05:09| :datetime}' writes: 'Jul 1, 2026, 2:05 PM'
]

{ #category : 'tests' }
MFDateFunctionTest >> testTimeZones [

	self
		assert: '{$d :datetime timeZone=|Europe/Paris| timeZoneStyle=long}'
		writes: 'Jul 1, 2026, 4:05 PM Central European Summer Time'
		in: 'en'.
	self assert: '{$d :datetime timeZone=|Asia/Tokyo| timeZoneStyle=short}' writes: 'Jul 1, 2026, 11:05 PM GMT+9' in: 'en'.
	self assert: '{$d :time timeZone=|America/New_York| timeZoneStyle=short}' writes: '10:05 AM EDT' in: 'en'.
	self assert: '{$d :time timeZone=|+05:30| timeZoneStyle=long}' writes: '7:35 PM GMT+05:30' in: 'en'.
	self assert: '{$d :time timeZone=UTC timeZoneStyle=short}' writes: '2:05 PM UTC' in: 'en'
]

{ #category : 'tests' }
MFDateFunctionTest >> testWrongOptions [

	self assert: '{$d :date fields=day}' writes: 'Jul 1, 2026' error: 'bad-option'.
	self assert: '{$d :date length=huge}' writes: 'Jul 1, 2026' error: 'bad-option'.
	self assert: '{$d :time hour12=maybe}' writes: '2:05 PM' error: 'bad-option'
]

{ #category : 'accessing' }
MFDateFunctionTest >> values [

	^ { ('d' -> '2026-07-01T14:05:09Z') }
]
