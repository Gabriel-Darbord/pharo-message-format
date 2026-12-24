"
I run the cases of the standard itself, from `test-data/message-format-wg`. Each case is compared by its text, its parts and its errors, as far as it says them. A case that says neither text nor parts is counted in `withoutOutput`: only its errors are compared, and that a text comes out.

I also write each message without a syntax error back as text, and read it again: the tree must be the same.
"
Class {
	#name : 'MFStandardConformanceTest',
	#superclass : 'MFConformanceTest',
	#instVars : [
		'withoutOutput'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFStandardConformanceTest >> casesIn: aName [
	"A file has properties that all its cases share."

	| content defaults |
	content := (self testData / 'message-format-wg' / aName) asFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ].
	defaults := content at: 'defaultTestProperties' ifAbsent: [ Dictionary new ].
	^ (content at: 'tests') collect: [ :each |
			  defaults copy
				  addAll: each;
				  yourself ]
]

{ #category : 'running' }
MFStandardConformanceTest >> check: aCase [

	| result types |
	result := self resultOf: aCase.
	types := (aCase at: 'expErrors' ifAbsent: [ #(  ) ]) collect: [ :each | each at: 'type' ] as: Array.
	self
		compare: (result errors collect: [ :each | each type asString ] as: Array) sorted
		with: types sorted
		for: 'errors'
		in: aCase.
	aCase at: 'exp' ifPresent: [ :text |
			self
				compare: result text
				with: text
				for: 'text'
				in: aCase ].
	aCase at: 'expParts' ifPresent: [ :parts |
			self
				compare: result parts size
				with: parts size
				for: 'count of parts'
				in: aCase.
			result parts with: parts do: [ :part :properties | self check: part with: properties in: aCase ] ].
	((aCase includesKey: 'exp') or: [ aCase includesKey: 'expParts' ]) ifFalse: [ withoutOutput := withoutOutput + 1 ]
]

{ #category : 'running' }
MFStandardConformanceTest >> check: aPart with: properties in: aCase [
	"The case names only the properties that matter to it."

	properties keysAndValuesDo: [ :name :value |
			name = 'parts'
				ifTrue: [ aPart parts with: value do: [ :each :inner | self check: each with: inner in: aCase ] ]
				ifFalse: [
						self
							compare: (self read: name of: aPart)
							with: value
							for: name
							in: aCase ] ]
]

{ #category : 'running' }
MFStandardConformanceTest >> checkFile: aName count: anInteger without: anotherInteger [
	"The numbers say how many cases the file has, and how many of them give no text to compare."

	| cases |
	cases := self casesIn: aName.
	self assert: cases size equals: anInteger.
	cases do: [ :each | self check: each ].
	self assertNoDifferences.
	self assert: withoutOutput equals: anotherInteger
]

{ #category : 'running' }
MFStandardConformanceTest >> checkRoundTrip: aSource in: aCase [

	| message |
	message := [ MFParser parse: aSource ]
		           on: MFSyntaxError
		           do: [ ^ self ].
	self
		compare: (MFParser parse: message asMessageSource) asDataModel
		with: message asDataModel
		for: 'message written back'
		in: aCase
]

{ #category : 'private' }
MFStandardConformanceTest >> functions [

	| registry |
	registry := MFFunctionRegistry standard copy.
	registry
		at: 'test:function' put: MFTestFunction new;
		at: 'test:select' put: (MFTestFunction new
				 canFormat: false;
				 yourself);
		at: 'test:format' put: (MFTestFunction new
			 canSelect: false;
			 yourself).
	^ registry
]

{ #category : 'private' }
MFStandardConformanceTest >> read: aName of: aPart [

	aName = 'dir' ifTrue: [ ^ aPart direction asString ].
	aName = 'options' ifTrue: [ ^ aPart options ].
	^ (aPart perform: aName asSymbol) asString
]

{ #category : 'private' }
MFStandardConformanceTest >> resultOf: aCase [

	| message values |
	self checkRoundTrip: (aCase at: 'src') in: aCase.
	message := MessageFormat locale: (aCase at: 'locale') source: (aCase at: 'src') onError: [ ].
	message
		functions: self functions;
		isolatesDirections: (aCase at: 'bidiIsolation' ifAbsent: [ 'default' ]) = 'default'.
	values := (aCase at: 'params' ifAbsent: [ #(  ) ]) collect: [ :each |
			          (each at: 'name') -> ((each at: 'type' ifAbsent: [ nil ]) = 'datetime'
				           ifTrue: [ DateAndTime fromString: (each at: 'value') ]
				           ifFalse: [ each at: 'value' ]) ].
	^ message resultFor: values
]

{ #category : 'running' }
MFStandardConformanceTest >> setUp [

	super setUp.
	withoutOutput := 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testBidi [

	self checkFile: 'bidi.json' count: 27 without: 3
]

{ #category : 'tests' }
MFStandardConformanceTest >> testCurrency [

	self checkFile: 'functions/currency.json' count: 12 without: 11
]

{ #category : 'tests' }
MFStandardConformanceTest >> testDataModelErrors [

	self checkFile: 'data-model-errors.json' count: 23 without: 22
]

{ #category : 'tests' }
MFStandardConformanceTest >> testDate [

	self checkFile: 'functions/date.json' count: 7 without: 5
]

{ #category : 'tests' }
MFStandardConformanceTest >> testDatetime [

	self checkFile: 'functions/datetime.json' count: 7 without: 4
]

{ #category : 'tests' }
MFStandardConformanceTest >> testFallback [

	self checkFile: 'fallback.json' count: 8 without: 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testInteger [

	self checkFile: 'functions/integer.json' count: 13 without: 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testNumber [

	self checkFile: 'functions/number.json' count: 41 without: 2
]

{ #category : 'tests' }
MFStandardConformanceTest >> testOffset [

	self checkFile: 'functions/offset.json' count: 16 without: 7
]

{ #category : 'tests' }
MFStandardConformanceTest >> testOptionsOfUnicode [

	self checkFile: 'u-options.json' count: 10 without: 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testPatternSelection [

	self checkFile: 'pattern-selection.json' count: 22 without: 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testPercent [

	self checkFile: 'functions/percent.json' count: 13 without: 9
]

{ #category : 'tests' }
MFStandardConformanceTest >> testString [

	self checkFile: 'functions/string.json' count: 9 without: 3
]

{ #category : 'tests' }
MFStandardConformanceTest >> testSyntax [

	self checkFile: 'syntax.json' count: 114 without: 0
]

{ #category : 'tests' }
MFStandardConformanceTest >> testSyntaxErrors [

	self checkFile: 'syntax-errors.json' count: 133 without: 133
]

{ #category : 'tests' }
MFStandardConformanceTest >> testTime [

	self checkFile: 'functions/time.json' count: 6 without: 4
]

{ #category : 'accessing' }
MFStandardConformanceTest >> withoutOutput [
	"How many cases say neither a text nor parts."

	^ withoutOutput
]
