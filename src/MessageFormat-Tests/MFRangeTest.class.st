"
I test ranges in messages: the objects of MFRange, and the option `pharo:to` of the functions for numbers and dates.
"
Class {
	#name : 'MFRangeTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Messages',
	#package : 'MessageFormat-Tests',
	#tag : 'Messages'
}

{ #category : 'tests' }
MFRangeTest >> testExactKeyFitsNoRange [

	self assert: '.local $n = {1 :number pharo:to=1} .match $n 1 {{exact}} one {{one}} * {{other}}' writes: 'one'
]

{ #category : 'tests' }
MFRangeTest >> testObjects [

	self
		assert: '{$days} {$price} {$way :unit unitDisplay=long} {$dates}'
		with: {
				('days' -> (MFRange from: 3 to: 5)).
				('price' -> (MFRange from: (MFAmount number: 3 currency: 'EUR') to: (MFAmount number: 5 currency: 'EUR'))).
				('way' -> (MFRange from: (MFMeasure number: 1 unit: 'meter') to: (MFMeasure number: 2 unit: 'meter'))).
				('dates' -> (MFRange from: (Date year: 2026 month: 1 day: 10) to: (Date year: 2026 month: 1 day: 12))) }
		writes: (self unescaped: '3\u20135 \u20AC3.00 \u2013 \u20AC5.00 1\u20132 meters Jan 10\u2009\u2013\u200912, 2026')
]

{ #category : 'tests' }
MFRangeTest >> testOption [

	#( '{3 :number pharo:to=5}' '3\u20135' '{3.2 :integer pharo:to=5.1}' '3\u20135' '{0.1 :percent pharo:to=|0.2|}'
	   '10% \u2013 20%' '{3 :currency currency=EUR pharo:to=5}' '\u20AC3.00 \u2013 \u20AC5.00' '{|2026-01-10| :date pharo:to=|2026-01-12|}'
	   'Jan 10\u2009\u2013\u200912, 2026' '{|2026-01-10| :date fields=month-day length=long pharo:to=|2026-02-12|}'
	   'January 10\u2009\u2013\u2009February 12' ) pairsDo: [ :source :text | self assert: source writes: (self unescaped: text) ]
]

{ #category : 'tests' }
MFRangeTest >> testRangeGoesOn [
	"The next function takes over both ends."

	self
		assert: '.local $n = {3 :number pharo:to=5} {{{$n :number minimumFractionDigits=1}}}'
		writes: (self unescaped: '3.0\u20135.0').
	self
		assert: '.local $d = {|2026-01-10| :date pharo:to=|2026-01-12|} {{{$d :date fields=month-day}}}'
		writes: (self unescaped: 'Jan 10\u2009\u2013\u200912')
]

{ #category : 'tests' }
MFRangeTest >> testUnwrap [
	"A function of the program is given both ends."

	functions at: 'my:size' put: [ :range | range end - range start ].
	self assert: '{$n :my:size}' with: { ('n' -> (MFRange from: 3 to: 5)) } writes: '2'.
	self assert: '.local $n = {3 :number pharo:to=5} {{{$n :my:size}}}' writes: '2'
]

{ #category : 'tests' }
MFRangeTest >> testVariant [
	"A range from 1 to 101 is `few` in Slovenian, and 101 alone is `one`."

	| source |
	source := '.input {$n :number} .match $n one {{one}} two {{two}} few {{few}} * {{other}}'.
	locale := 'sl'.
	self assert: source with: { ('n' -> 101) } writes: 'one'.
	self assert: source with: { ('n' -> (MFRange from: 1 to: 101)) } writes: 'few'
]

{ #category : 'tests' }
MFRangeTest >> testWrongEnd [
	"The first value is still written."

	#( '{3 :number pharo:to=x}' '3' '{|2026-01-10| :date pharo:to=x}' 'Jan 10, 2026' ) pairsDo: [ :source :text |
			self
				assert: source
				with: #(  )
				writes: text
				errors: #( 'bad-option' ) ].
	self
		assert: '{$time :time pharo:to=|2026-01-10T10:00:00|}'
		with: { ('time' -> (Time hour: 9 minute: 5 second: 0)) }
		writes: (self unescaped: '9:05\u202FAM')
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFRangeTest >> testWrongRange [

	{
		(MFRange from: 1 to: 'a').
		(MFRange from: 'a' to: 'b').
		(MFRange from: 1 to: Date today).
		(MFRange from: (MFAmount number: 1 currency: 'EUR') to: (MFAmount number: 2 currency: 'USD')) } do: [ :each |
			self
				assert: '{$r}'
				with: { ('r' -> each) }
				writes: '{$r}'
				errors: #( 'bad-operand' ) ]
]

{ #category : 'tests' }
MFRangeTest >> testYears [
	"Two digits say too little for 1776, so both years get four."

	self
		assert: '{|1776-07-04| :date length=short pharo:to=|2026-07-04|}'
		writes: (self unescaped: '7/4/1776\u2009\u2013\u20097/4/2026')
]
