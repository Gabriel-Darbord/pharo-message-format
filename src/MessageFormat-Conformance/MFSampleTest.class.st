"
I test the sample program: ten messages in six languages give the same text as the npm package `messageformat`, with the values as `Intl` writes them. I also test that the page in `docs` is the one that the program writes now.
"
Class {
	#name : 'MFSampleTest',
	#superclass : 'MFConformanceTest',
	#instVars : [
		'sample'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'running' }
MFSampleTest >> setUp [

	super setUp.
	sample := MFSample in: self testData parent
]

{ #category : 'tests' }
MFSampleTest >> testCatalogs [
	"Nothing is missing in the translations."

	self assertEmpty: (sample translations check reject: [ :each | each isHint ])
]

{ #category : 'tests' }
MFSampleTest >> testPage [

	self assert: sample page = sample pageFile contents description: 'Write the page again, as its text says'
]

{ #category : 'tests' }
MFSampleTest >> testSameAsIntl [
	"The texts without a value of Intl say the number in words, or are the two that `testSameAsMessageFormat` explains."

	| cases |
	cases := sample casesWithoutIntl collect: [ :each |
		         {
			         (each at: 'language').
			         (each at: 'key').
			         (each at: 'values') values first } ].
	self assertCollection: cases hasSameElements: (#( 'en' 'fr' 'ar' 'hi' 'pl' 'ja' ) collect: [ :each |
				 {
					 each.
					 'mail.new'.
					 0 } ])
		, #( #( 'ar' 'files.deleted' 1 ) #( 'ar' 'files.deleted' 2 ) #( 'en' 'meeting.start' '2026-12-24T17:30:00Z' ) #( 'hi' 'meeting.start' '2026-12-24T17:30:00Z' ) )
]

{ #category : 'tests' }
MFSampleTest >> testSameAsMessageFormat [

	self
		explain: #( 'en' 'meeting.start' ) because: 'Node replaces the space U+202F before PM with a plain space';
		explain: #( 'hi' 'meeting.start' ) because: 'The first allowed hours, with the part of the day, are not the preferred ones, which Intl uses'.
	sample cases do: [ :each |
			self
				compare: (sample textFor: each)
				with: (each at: 'messageformat')
				for: {
						(each at: 'language').
						(each at: 'key') }
				in: [ each at: 'values' ] ].
	self assertNoDifferences.
	self assert: self comparisons equals: 114
]
