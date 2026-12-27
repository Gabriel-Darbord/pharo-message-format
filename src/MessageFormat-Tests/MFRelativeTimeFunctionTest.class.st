"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFRelativeTimeFunctionTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testDates [
	"The distance chooses the unit. The time zone of the program says when a day begins."

	self assert: '{|2026-12-24| :pharo:relativeTime from=|2026-12-25| numeric=auto}' writes: 'yesterday'.
	self assert: '{|2026-12-25T12:00:00Z| :pharo:relativeTime from=|2026-12-25T09:30:00Z|}' writes: 'in 2 hours'.
	self
		assert: '{$when :pharo:relativeTime from=$now}'
		with: {
				('when' -> (Date year: 2027 month: 2 day: 1)).
				('now' -> (Date year: 2026 month: 12 day: 25)) }
		writes: 'in 1 month'.
	self
		assert: ((MessageFormat locale: 'en' source: '{$a :pharo:relativeTime from=$b}')
				 timeZone: 'Asia/Tokyo';
				 format: {
						 ('a' -> (DateAndTime fromString: '2026-12-26T16:00:00Z')).
						 ('b' -> (DateAndTime fromString: '2026-12-25T14:00:00Z')) })
		equals: 'in 2 days'
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testFromNow [

	self assert: '{$when :pharo:relativeTime numeric=auto}' with: { ('when' -> (Date today subtractDays: 400)) } writes: 'last year'
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testLanguages [

	#( 'en' '3 days ago' 'fr' 'il y a 3 jours' 'de' 'vor 3 Tagen' 'ar' '\u0642\u0628\u0644 \u0663 \u0623\u064A\u0627\u0645' )
		pairsDo: [ :name :text |
				locale := name.
				self
					assert: '{-3 :pharo:relativeTime unit=day}'
					writes: ((self unescaped: text) copyReplaceAll: (self unescaped: '\u0663') with: '3') ]
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testNumbers [

	self assert: '{-1 :pharo:relativeTime unit=day numeric=auto}' writes: 'yesterday'.
	self assert: '{1.5 :pharo:relativeTime unit=hour style=narrow}' writes: 'in 1.5h'.
	self assert: '{-0 :pharo:relativeTime unit=day}' writes: '0 days ago'.
	self assert: '{3 :pharo:relativeTime unit=day pharo:numberingSystem=arab}' writes: (self unescaped: 'in \u0663 days')
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testNumbersThatAreNoDistance [

	{
		Float nan.
		Float infinity } do: [ :each |
			self
				assert: '{$a :pharo:relativeTime unit=day}'
				with: { ('a' -> each) }
				writes: '{$a}'
				errors: #( 'bad-operand' ) ]
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testObjects [
	"A relative time of a program needs no function, and a measure has a unit."

	self assert: '{$when}' with: { ('when' -> (MFRelativeTime number: 2 unit: 'week')) } writes: 'in 2 weeks'.
	self
		assert: '{$when :pharo:relativeTime numeric=auto}'
		with: { ('when' -> (MFRelativeTime number: 1 unit: 'week')) }
		writes: 'next week'.
	self assert: '{$when :pharo:relativeTime}' with: { ('when' -> (MFMeasure number: -2 unit: 'hour')) } writes: '2 hours ago'.
	self
		assert:
		'.local $a = {-2 :pharo:relativeTime unit=day style=short numeric=auto} {{{$a :pharo:relativeTime}, {$a :unit unitDisplay=long}}}'
		writes: '2 days ago, -2 days'
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testOnlyOneZone [

	self assert: '{|2026-01-01T10:00:00| :pharo:relativeTime from=|2026-01-01T10:00:00+05:00|}' writes: 'in 0 seconds'
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testParts [

	| part |
	part := ((self message: '{-3 :pharo:relativeTime unit=day}') resultFor: #(  )) parts first.
	self assert: part type equals: #relativeTime.
	self assert: (part parts collect: [ :each | each type -> each value ]) equals: {
			(#integer -> '3').
			(#literal -> ' days ago') }
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testWrongOptions [

	self
		assert: '{3 :pharo:relativeTime unit=day style=tiny numeric=never}'
		with: #(  )
		writes: 'in 3 days'
		errors: #( 'bad-option' 'bad-option' ).
	self
		assert: '{3 :pharo:relativeTime unit=parsec}'
		with: #(  )
		writes: '{|3|}'
		errors: #( 'bad-option' ).
	self
		assert: '{3 :pharo:relativeTime}'
		with: #(  )
		writes: '{|3|}'
		errors: #( 'bad-operand' ).
	self
		assert: '{|2026-12-24| :pharo:relativeTime from=soon}'
		with: #(  )
		writes: '{|2026-12-24|}'
		errors: #( 'bad-option' ).
	self
		assert: '{|2026-12-24| :pharo:relativeTime from=|2026-12-25| unit=hour}'
		with: #(  )
		writes: '1 day ago'
		errors: #( 'bad-option' ).
	self
		assert: '{$a :pharo:relativeTime unit=hour}'
		with: { ('a' -> (MFMeasure number: -2 unit: 'day')) }
		writes: '2 days ago'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFRelativeTimeFunctionTest >> testWrongValues [

	#( 'soon' '12:30:00' ) do: [ :each |
			self
				assert: '{$when :pharo:relativeTime}'
				with: { ('when' -> each) }
				writes: '{$when}'
				errors: #( 'bad-operand' ) ].
	self
		assert: '{:pharo:relativeTime}'
		with: #(  )
		writes: '{:pharo:relativeTime}'
		errors: #( 'bad-operand' )
]
