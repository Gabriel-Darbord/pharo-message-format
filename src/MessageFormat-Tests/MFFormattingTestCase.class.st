"
I help tests that format messages. `assert:with:writes:errors:` says all that can be seen of one message: its text without the marks of the writing direction, and the types of the errors.
"
Class {
	#name : 'MFFormattingTestCase',
	#superclass : 'MFTestCase',
	#instVars : [
		'locale',
		'functions'
	],
	#category : 'MessageFormat-Tests-Support',
	#package : 'MessageFormat-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
MFFormattingTestCase class >> isAbstract [

	^ self == MFFormattingTestCase
]

{ #category : 'asserting' }
MFFormattingTestCase >> assert: aSource with: values writes: expected [

	self
		assert: aSource
		with: values
		writes: expected
		errors: #(  )
]

{ #category : 'asserting' }
MFFormattingTestCase >> assert: aSource with: values writes: expected errors: types [

	| result |
	result := self resultOf: aSource with: values.
	self assert: (self textOf: result) equals: expected.
	self assert: (result errors collect: [ :each | each type asString ] as: Array) equals: types
]

{ #category : 'asserting' }
MFFormattingTestCase >> assert: aSource writes: expected [

	self assert: aSource with: #(  ) writes: expected
]

{ #category : 'formatting' }
MFFormattingTestCase >> message: aSource [

	^ (MessageFormat locale: locale source: aSource)
		  functions: functions;
		  isolatesDirections: false;
		  yourself
]

{ #category : 'formatting' }
MFFormattingTestCase >> resultOf: aSource with: values [

	^ (self message: aSource) resultFor: values
]

{ #category : 'running' }
MFFormattingTestCase >> setUp [

	super setUp.
	locale := 'en'.
	functions := MFFunctionRegistry standard copy
]

{ #category : 'private' }
MFFormattingTestCase >> textOf: aResult [
	"Subclasses can leave out what their tests are not about."

	^ aResult text
]
