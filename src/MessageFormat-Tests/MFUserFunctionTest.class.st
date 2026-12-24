"
I test the functions that a program adds, and that a message can reach nothing else.
"
Class {
	#name : 'MFUserFunctionTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'tests' }
MFUserFunctionTest >> testAnswerOfAFunctionIsAnOperand [

	functions at: 'my:half' put: [ :value | value / 2 ].
	self assert: '.local $h = {$x :my:half} {{{$h :number minimumFractionDigits=2}}}' with: { ('x' -> 3) } writes: '1.50'
]

{ #category : 'tests' }
MFUserFunctionTest >> testBlock [

	functions at: 'my:shout' put: [ :value | value asUppercase ].
	self assert: '{$word :my:shout} {hey :my:shout}' with: { ('word' -> 'no') } writes: 'NO HEY'
]

{ #category : 'tests' }
MFUserFunctionTest >> testBlockGetsTheObjectOfTheProgram [

	functions at: 'my:corner' put: [ :rectangle | rectangle corner x ].
	self assert: '{$area :my:corner}' with: { ('area' -> (0 @ 0 corner: 3 @ 4)) } writes: '3'.
	functions at: 'my:class' put: [ :value | value class name ].
	self assert: '{$n :my:class}' with: { ('n' -> (1 / 2)) } writes: 'Fraction'.
	self assert: '{$n :my:class}' with: { ('n' -> 1.0e0) } writes: 1.0 class name
]

{ #category : 'tests' }
MFUserFunctionTest >> testBlockWithOptions [

	functions at: 'my:pad' put: [ :value :call | value padLeftTo: (call integerAt: 'size' ifAbsent: [ 5 ]) with: $. ].
	self assert: '{ab :my:pad} {ab :my:pad size=3} {ab :my:pad size=$size}' with: { ('size' -> 4) } writes: '...ab .ab ..ab'.
	self
		assert: '{ab :my:pad size=big}'
		with: #(  )
		writes: '...ab'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFUserFunctionTest >> testBlockWithoutOperand [

	functions at: 'my:answer' put: [ 42 ].
	self assert: '{:my:answer}' writes: '42'
]

{ #category : 'tests' }
MFUserFunctionTest >> testErrorOfTheProgramIsContained [

	| error |
	functions at: 'my:break' put: [ :value | 1 / 0 ].
	self
		assert: 'It is {$x :my:break}.'
		with: { ('x' -> 1) }
		writes: 'It is {$x}.'
		errors: #( 'function-error' ).
	error := (self resultOf: '{$x :my:break}' with: { ('x' -> 1) }) errors first.
	self assert: error cause class equals: ZeroDivide
]

{ #category : 'tests' }
MFUserFunctionTest >> testNameNeedsANamespace [

	#( 'shout' ':shout' 'my:' 'u:shout' ) do: [ :each | self should: [ functions at: each put: [ :value | value ] ] raise: MFError ]
]

{ #category : 'tests' }
MFUserFunctionTest >> testStandardIsNotChanged [

	functions at: 'my:shout' put: [ :value | value asUppercase ].
	self deny: (MFFunctionRegistry standard includes: 'my:shout').
	self assert: (functions includes: 'my:shout')
]

{ #category : 'tests' }
MFUserFunctionTest >> testUnknownFunction [
	"A message reaches only the functions of the registry, never a selector of the value."

	self
		assert: '{$x :asUppercase}'
		with: { ('x' -> 'a') }
		writes: '{$x}'
		errors: #( 'unknown-function' ).
	self
		assert: '{$x :my:shout}'
		with: { ('x' -> 'a') }
		writes: '{$x}'
		errors: #( 'unknown-function' )
]
