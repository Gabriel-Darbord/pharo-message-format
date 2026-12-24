"
I test the marks around text of another writing direction, and the options `u:dir` and `u:id`.
"
Class {
	#name : 'MFDirectionTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'asserting' }
MFDirectionTest >> assert: aSource with: values writes: expected errors: types [

	| result |
	result := self resultOf: aSource with: values.
	self assert: (self marked: result text) equals: expected.
	self assert: (result errors collect: [ :each | each type asString ] as: Array) equals: types
]

{ #category : 'formatting' }
MFDirectionTest >> marked: aString [
	"The marks as characters that one can read."

	| marks |
	marks := {
		         (16r2066 -> $>).
		         (16r2067 -> $<).
		         (16r2068 -> $?).
		         (16r2069 -> $.) } asDictionary.
	^ aString collect: [ :each | marks at: each asInteger ifAbsent: [ each ] ]
]

{ #category : 'formatting' }
MFDirectionTest >> message: aSource [

	^ (super message: aSource)
		  isolatesDirections: true;
		  yourself
]

{ #category : 'tests' }
MFDirectionTest >> testDirectionOfTheMessage [

	self
		assert: '{a :string u:dir=ltr} {a :string u:dir=rtl} {a :string u:dir=auto} {a :string u:dir=inherit}'
		writes: '>a. <a. ?a. ?a.'.
	self assert: '{1 :number u:dir=rtl}' writes: '<1.'.
	self
		assert: '{a :string u:dir=up}'
		with: #(  )
		writes: '?a.'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFDirectionTest >> testDirectionOfTheProgram [

	| message |
	message := self message: '{1 :number}'.
	message direction: #rtl.
	self assert: (self marked: message format) equals: '>1.'
]

{ #category : 'tests' }
MFDirectionTest >> testMarkupHasNoDirection [

	self
		assert: '{#b u:dir=rtl}a{/b}'
		with: #(  )
		writes: 'a'
		errors: #( 'bad-option' )
]

{ #category : 'tests' }
MFDirectionTest >> testMessageFromLeftToRight [

	self assert: 'a {$x} {1}' with: { ('x' -> 'b') } writes: 'a ?b. ?1.'.
	self assert: '{1 :number}' writes: '1'
]

{ #category : 'tests' }
MFDirectionTest >> testMessageFromRightToLeft [

	locale := 'ar'.
	self assert: '{1 :number}' writes: '<1.'
]

{ #category : 'tests' }
MFDirectionTest >> testWithoutMarks [

	| message |
	message := self message: '{a :string u:dir=rtl}'.
	message isolatesDirections: false.
	self assert: message format equals: 'a'
]
