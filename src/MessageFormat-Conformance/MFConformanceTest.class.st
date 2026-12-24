"
I am the parent of the tests that read the tests of the Unicode project, in the directory `test-data` of the repository. `test-data/README.md` says where each file comes from.

A test compares many cases and collects the ones that are different. The data of CLDR changed between the versions, so a test can explain a difference with `explain:because:`. It names the subject of the cases, such as a locale, and what changed there. The test fails when a difference has no explanation, and also when an explanation has no difference.
"
Class {
	#name : 'MFConformanceTest',
	#superclass : 'MFTestCase',
	#instVars : [
		'comparisons',
		'differences',
		'explanations',
		'explained'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'testing' }
MFConformanceTest class >> isAbstract [

	^ self == MFConformanceTest
]

{ #category : 'running' }
MFConformanceTest >> assertNoDifferences [

	self assert: comparisons > 0 description: 'Nothing was compared'.
	self assert: differences isEmpty description: [
			String streamContents: [ :stream |
					stream
						print: differences size;
						nextPutAll: ' of ';
						print: comparisons;
						nextPutAll: ' are different:'.
					(differences first: (20 min: differences size)) do: [ :each |
							stream
								cr;
								nextPutAll: each ] ] ].
	self assertCollection: explained asSet hasSameElements: explanations keys
]

{ #category : 'running' }
MFConformanceTest >> compare: actual with: expected for: aSubject in: aBlock [
	"Count a comparison. aSubject is what an explanation can name. The block answers the case, and runs only for a difference."

	comparisons := comparisons + 1.
	actual = expected ifTrue: [ ^ self ].
	(explanations includesKey: aSubject)
		ifTrue: [ explained add: aSubject ]
		ifFalse: [
				differences add: ('{1} {2}: got <{3}> instead of <{4}>' format: {
							 aSubject.
							 aBlock value.
							 actual asString.
							 expected asString }) ]
]

{ #category : 'accessing' }
MFConformanceTest >> comparisons [

	^ comparisons
]

{ #category : 'accessing' }
MFConformanceTest >> differences [

	^ differences
]

{ #category : 'running' }
MFConformanceTest >> explain: aSubject because: aString [

	explanations at: aSubject put: aString
]

{ #category : 'accessing' }
MFConformanceTest >> explained [
	"The subjects of the differences that have an explanation, once for each difference."

	^ explained
]

{ #category : 'running' }
MFConformanceTest >> setUp [

	super setUp.
	comparisons := 0.
	differences := OrderedCollection new.
	explanations := Dictionary new.
	explained := Bag new
]

{ #category : 'accessing' }
MFConformanceTest >> testData [

	^ MFLocaleData defaultDirectory parent / 'test-data'
]
