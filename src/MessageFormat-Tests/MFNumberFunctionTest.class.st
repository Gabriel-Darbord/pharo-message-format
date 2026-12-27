"
I test the functions for numbers with their options, where the cases of the standard say too little: options that come from an operand, limits, and what this library decided.
"
Class {
	#name : 'MFNumberFunctionTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'tests' }
MFNumberFunctionTest >> testAmountKeepsItsCurrency [

	self
		assert: '{$price} {$price :currency currency=USD}'
		with: { ('price' -> (MFAmount number: 12.5 currency: 'EUR')) }
		writes: '€12.50 €12.50'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testCategoryOfTheDigits [
	"English says 1 star, but 1.0 stars."

	self assert: '.local $n = {1 :number minimumFractionDigits=1} .match $n one {{{$n} star}} * {{{$n} stars}}' writes: '1.0 stars'.
	self assert: '.local $n = {1 :number} .match $n one {{{$n} star}} * {{{$n} stars}}' writes: '1 star'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testCategoryOfTheWholeNumber [
	"1E6 is a million and 1K is a thousand: neither is `one`."

	#( #( '1000000 :number pharo:notation=scientific' '1E6 files' ) #( '1 :number pharo:notation=scientific' '1E0 file' )
	   #( '1000 :number pharo:notation=engineering' '1E3 files' ) #( '1000 :number pharo:notation=compact' '1K files' )
	   #( '0.1 :number pharo:notation=scientific' '1E-1 files' ) ) do: [ :each |
		self
			assert: ('.local $n = {NUMBER} .match $n one {{{$n} file}} * {{{$n} files}}' copyReplaceAll: 'NUMBER' with: each first)
			writes: each second ].
	self assert: '{100 :unit unit=meter unitDisplay=long pharo:notation=scientific}' writes: '1E2 meters'.
	self assert: '{1 :unit unit=meter unitDisplay=long pharo:notation=scientific}' writes: '1E0 meter'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testCompactFormOfTheNumberOne [
	"French has a word alone for the very number 1000, not for -1000."

	locale := 'fr'.
	self assert: '{1000 :number pharo:notation=compact pharo:compactDisplay=long}' writes: 'mille'.
	self assert: '{|-1000| :number pharo:notation=compact pharo:compactDisplay=long}' writes: '-1 millier'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testCurrency [

	self assert: '{1234.5 :currency currency=EUR} {-3 :currency currency=JPY currencySign=accounting}' writes: '€1,234.50 (¥3)'.
	self assert: '{2 :currency currency=USD currencyDisplay=name fractionDigits=0}' writes: '2 US dollars'.
	self
		assert: '{2 :currency}'
		with: #(  )
		writes: '{|2|}'
		errors: #( 'bad-operand' ).
	self
		assert: '{2 :currency currency=euro}'
		with: #(  )
		writes: '{|2|}'
		errors: #( 'bad-option' 'bad-operand' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testExactNumbers [

	self
		assert: '{$n} {$s :number maximumFractionDigits=20}'
		with: {
				('n' -> (2 ** 70)).
				('s' -> 1.00000000000000000001s20) }
		writes: '1,180,591,620,717,411,303,424 1.00000000000000000001'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testGroupingOfCompactForms [
	"To ask for `auto` is the same as to ask for nothing."

	locale := 'en'.
	self assert: '{|1234567890123456| :number pharo:notation=compact}' writes: '1235T'.
	self assert: '{|1234567890123456| :number pharo:notation=compact useGrouping=auto}' writes: '1235T'.
	self assert: '{|1234567890123456| :number pharo:notation=compact useGrouping=always}' writes: '1,235T'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testInteger [

	self assert: '{1.5 :integer} {-0.4 :integer} {-2.5 :integer} {1234.4 :integer}' writes: '2 0 -3 1,234'.
	self assert: '.local $n = {1.2 :integer} .match $n 1 {{exact}} * {{other}}' writes: 'exact'.
	self assert: '.local $n = {1.25 :number minimumFractionDigits=2} {{{$n :integer}}}' writes: '1'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testKeyThatCanNeverFit [

	self
		assert: '.local $n = {1 :number} .match $n several {{several}} * {{other}}'
		with: #(  )
		writes: 'other'
		errors: #( 'bad-variant-key' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testLanguages [

	#( 'fr' '1 234,5' 'de' '1.234,5' 'hi' '1,234.5' 'pl' '1234,5' 'ar-EG' '١٬٢٣٤٫٥' ) pairsDo: [ :name :text |
			locale := name.
			self assert: '{1234.5 :number}' writes: (text copyReplaceAll: ' ' with: (Character codePoint: 16r202F) asString) ]
]

{ #category : 'tests' }
MFNumberFunctionTest >> testLimitsThatDoNotFit [
	"The option at the function is stronger than the one of the operand. Two on the same function are a mistake."

	self assert: '.local $a = {1.23456 :number minimumFractionDigits=4} {{{$a :number maximumFractionDigits=1}}}' writes: '1.2'.
	self
		assert: '{1.5 :number minimumFractionDigits=3 maximumFractionDigits=1}'
		with: #(  )
		writes: '1.500'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testNotFinite [

	self
		assert: '{$a} {$b} {$c}'
		with: {
				('a' -> Float infinity).
				('b' -> Float negativeInfinity).
				('c' -> Float nan) }
		writes: '∞ -∞ NaN'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testOffset [

	self
		assert:
		'.input {$n :number} .local $others = {$n :offset subtract=1} .match $n $others 0 * {{nobody}} 1 * {{Ada}} * one {{Ada and {$others} other}} * * {{Ada and {$others} others}}'
		with: { ('n' -> 2) }
		writes: 'Ada and 1 other'.
	self
		assert: '{4 :offset}'
		with: #(  )
		writes: '{|4|}'
		errors: #( 'bad-option' ).
	self
		assert: '{4 :offset add=1 subtract=1}'
		with: #(  )
		writes: '{|4|}'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testOptionsComeFromTheOperand [

	self
		assert:
		'.local $a = {1.5 :number minimumFractionDigits=2 signDisplay=always} .local $b = {$a :number signDisplay=auto} {{{$a} {$b}}}'
		writes: '+1.50 1.50'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testOptionsOfThisLibrary [

	self
		assert: '{1234567 :number pharo:notation=compact} {1234567 :number pharo:notation=compact pharo:compactDisplay=long}'
		writes: '1.2M 1.2 million'.
	self assert: '{1234567 :number pharo:notation=scientific}' writes: '1.235E6'.
	self assert: '{12 :number pharo:numberingSystem=arab}' writes: '١٢'.
	self
		assert: '{12 :number pharo:numberingSystem=roman}'
		with: #(  )
		writes: '12'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testOrdinal [

	| source |
	source := '.input {$n :number select=ordinal} .match $n one {{{$n}st}} two {{{$n}nd}} few {{{$n}rd}} * {{{$n}th}}'.
	#( 1 '1st' 2 '2nd' 3 '3rd' 4 '4th' 11 '11th' 21 '21st' 112 '112th' ) pairsDo: [ :number :text |
		self assert: source with: { ('n' -> number) } writes: text ]
]

{ #category : 'tests' }
MFNumberFunctionTest >> testOrdinalOfAnInfiniteRange [
	"Infinity has no digits, so no rule finds its category."

	self
		assert: '.input {$a :number select=ordinal} .match $a one {{one}} * {{other}}'
		with: { ('a' -> (MFRange from: 1 to: Float infinity)) }
		writes: 'other'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testPercent [

	self assert: '{0.256 :percent} {0.256 :percent maximumFractionDigits=1}' writes: '26% 25.6%'.
	self assert: '.local $n = {0.01 :percent} .match $n 1 {{exact}} * {{other}}' writes: 'exact'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testRangeWithAnotherUnit [
	"5 meters are no end of a range of dollars, and also none of a range of plain numbers."

	{
		('{3 :currency currency=USD pharo:to=$meters}' -> '$3.00').
		('{3 :unit unit=meter pharo:to=$dollars}' -> '3 m').
		('{3 :unit unit=foot pharo:to=$meters}' -> '3 ft').
		('{3 :number pharo:to=$meters}' -> '3') } do: [ :each |
			self
				assert: each key
				with: {
						('meters' -> (MFMeasure number: 5 unit: 'meter')).
						('dollars' -> (MFAmount number: 5 currency: 'USD')) }
				writes: each value
				errors: #( 'bad-option' ) ].
	self
		assert: '{3 :unit unit=meter pharo:to=$meters}'
		with: { ('meters' -> (MFMeasure number: 5 unit: 'meter')) }
		writes: (self unescaped: '3\u20135 m')
]

{ #category : 'tests' }
MFNumberFunctionTest >> testSelectMustBeLiteral [

	self
		assert: '.local $n = {1 :number select=$how} .match $n one {{one}} * {{other}}'
		with: { ('how' -> 'ordinal') }
		writes: 'other'
		errors: #( 'bad-option' 'bad-selector' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testUnit [

	self assert: '{3 :unit unit=kilometer} {1 :unit unit=kilometer unitDisplay=long}' writes: '3 km 1 kilometer'.
	self
		assert: '{$speed :unit unitDisplay=long}'
		with: { ('speed' -> (MFMeasure number: 5 unit: 'meter-per-second')) }
		writes: '5 meters per second'.
	self
		assert: '{3 :unit unit=parrot}'
		with: #(  )
		writes: '{|3|}'
		errors: #( 'unsupported-operation' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testUnknownOptionHasNoEffect [

	self assert: '{1.5 :number color=red}' writes: '1.5'
]

{ #category : 'tests' }
MFNumberFunctionTest >> testUsage [

	self assert: '{3 :unit unit=kilometer usage=road}' writes: '1.9 mi'.
	self
		assert: '.local $v = {123.5 :unit unit=meter usage=road maximumFractionDigits=0} {{You have {$v} to go.}}'
		writes: 'You have 405 ft to go.'.
	self
		assert: '{$height :unit usage=person-height unitDisplay=long}'
		with: { ('height' -> (MFMeasure number: 170 unit: 'centimeter')) }
		writes: '5 feet, 6.9 inches'.
	locale := 'en-GB-u-ms-metric'.
	self assert: '{3 :unit unit=mile usage=road pharo:to=5}' writes: (self unescaped: '4.8\u20138 km')
]

{ #category : 'tests' }
MFNumberFunctionTest >> testUsageThatDoesNotFit [
	"The unit stays when it is not converted."

	self
		assert: '{3 :unit unit=meter usage=fluid}'
		with: #(  )
		writes: '3 m'
		errors: #( 'unsupported-operation' ).
	self
		assert: '{3 :unit unit=meter usage=parrot}'
		with: #(  )
		writes: '3 m'
		errors: #( 'bad-option' ).
	self
		assert: '{3 :unit usage=road}'
		with: #(  )
		writes: '{|3|}'
		errors: #( 'bad-operand' )
]

{ #category : 'tests' }
MFNumberFunctionTest >> testWrongOptionValue [

	self
		assert: '{1.5 :number minimumFractionDigits=many}'
		with: #(  )
		writes: '1.5'
		errors: #( 'bad-option' ).
	self
		assert: '{1.5 :number signDisplay=sometimes}'
		with: #(  )
		writes: '1.5'
		errors: #( 'bad-option' ).
	self
		assert: '{1.5 :number minimumFractionDigits=$x}'
		with: #(  )
		writes: '1.5'
		errors: #( 'unresolved-variable' 'bad-option' )
]
