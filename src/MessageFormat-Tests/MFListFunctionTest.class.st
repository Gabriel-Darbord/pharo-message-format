"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFListFunctionTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'tests' }
MFListFunctionTest >> testDirections [
	"The marks stand around each name, as they stand around a name alone. The list itself runs as the language does."

	| result |
	result := (MessageFormat locale: 'en' source: '{$names :pharo:list}!') resultFor: { ('names' -> #( 'A' 'B' )) }.
	self assert: result text equals: (self unescaped: '\u2068A\u2069 and \u2068B\u2069!').
	result := (MessageFormat locale: 'ar' source: '{$names :pharo:list}') resultFor: { ('names' -> #( 'A' 'B' )) }.
	self assert: result text equals: (self unescaped: '\u2067\u2068A\u2069 \u0648\u2068B\u2069\u2069')
]

{ #category : 'tests' }
MFListFunctionTest >> testElements [
	"Each element is written as a value without a function."

	self
		assert: '{$all :pharo:list type=or}'
		with: { ('all' -> {
				 1234.
				 'x'.
				 (MFMeasure number: 2 unit: 'hour').
				 (Date year: 2026 month: 7 day: 1) }) }
		writes: '1,234, x, 2 hr, or Jul 1, 2026'.
	self assert: '{$all :pharo:list}' with: { ('all' -> #(  )) } writes: ''.
	self assert: '{$all :pharo:list}' with: { ('all' -> #( 'x' )) } writes: 'x'
]

{ #category : 'tests' }
MFListFunctionTest >> testLanguages [

	#( 'en' 'Anna, Ben, or Ina' 'es' 'Anna, Ben o Ina' 'de' 'Anna, Ben oder Ina' ) pairsDo: [ :name :text |
			locale := name.
			self assert: '{$names :pharo:list type=or}' with: { ('names' -> #( 'Anna' 'Ben' 'Ina' )) } writes: text ].
	locale := 'es'.
	self assert: '{$names :pharo:list}' with: { ('names' -> #( 'Ben' 'Ina' )) } writes: 'Ben e Ina'
]

{ #category : 'tests' }
MFListFunctionTest >> testNextFunctionKeepsOptions [

	self
		assert: '.local $a = {$names :pharo:list type=or style=narrow} {{{$a :pharo:list}/{$a :pharo:list type=and}}}'
		with: { ('names' -> #( 'x' 'y' 'z' )) }
		writes: 'x, y, or z/x, y, z'
]

{ #category : 'tests' }
MFListFunctionTest >> testParts [

	| part |
	part := ((self message: '{$names :pharo:list}') resultFor: { ('names' -> #( 'x' 'y' )) }) parts first.
	self assert: part type equals: #list.
	self assert: (part parts collect: [ :each | each type -> each value ]) equals: {
			(#element -> 'x').
			(#literal -> ' and ').
			(#element -> 'y') }
]

{ #category : 'tests' }
MFListFunctionTest >> testWrongOptions [

	self
		assert: '{$names :pharo:list type=xor style=tiny}'
		with: { ('names' -> #( 'x' 'y' )) }
		writes: 'x and y'
		errors: #( 'bad-option' 'bad-option' )
]

{ #category : 'tests' }
MFListFunctionTest >> testWrongValues [
	"A set has no order, and a message cannot write each object."

	{
		'x'.
		3.
		#( 'x' ) asSet.
		{ Object new }.
		Dictionary new } do: [ :each |
			self
				assert: '{$names :pharo:list}'
				with: { ('names' -> each) }
				writes: '{$names}'
				errors: #( 'bad-operand' ) ].
	self
		assert: '{:pharo:list}'
		with: #(  )
		writes: '{:pharo:list}'
		errors: #( 'bad-operand' )
]
