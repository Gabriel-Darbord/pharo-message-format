"
I test the normal form C with one case of each kind. All lines of NormalizationTest.txt of Unicode 17 passed when the class was written; the file is too large to keep here.
"
Class {
	#name : 'MFNormalizerTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'running' }
MFNormalizerTest >> assert: codes normalizeTo: expected [

	self
		assert: ((MFNormalizer normalize: (codes collect: [ :each | Character codePoint: each ] as: String))
				 collect: [ :each | each asInteger ]
				 as: Array)
		equals: expected
]

{ #category : 'tests' }
MFNormalizerTest >> testAsciiIsTheSameObject [

	| text |
	text := 'name'.
	self assert: (MFNormalizer normalize: text) identicalTo: text
]

{ #category : 'tests' }
MFNormalizerTest >> testExcludedComposition [

	self assert: #( 16r958 ) normalizeTo: #( 16r915 16r93C )
]

{ #category : 'tests' }
MFNormalizerTest >> testKoreanSyllables [

	self assert: #( 16r1112 16r1161 16r11AB ) normalizeTo: #( 16rD55C ).
	self assert: #( 16rD55C ) normalizeTo: #( 16rD55C ).
	self assert: #( 16rAC00 16r11A8 ) normalizeTo: #( 16rAC01 )
]

{ #category : 'tests' }
MFNormalizerTest >> testLetterAndAccent [

	self assert: #( 101 16r301 ) normalizeTo: #( 16rE9 )
]

{ #category : 'tests' }
MFNormalizerTest >> testMarkBetweenTwoOthersOfItsClass [

	self assert: #( 97 16r300 16r301 ) normalizeTo: #( 16rE0 16r301 )
]

{ #category : 'tests' }
MFNormalizerTest >> testOrderOfTwoMarks [
	"The dot below stands before the dot above, and joins the letter."

	self assert: #( 16r44 16r307 16r323 ) normalizeTo: #( 16r1E0C 16r307 ).
	self assert: #( 16r1E0A 16r323 ) normalizeTo: #( 16r1E0C 16r307 )
]

{ #category : 'tests' }
MFNormalizerTest >> testSingleCharacterDecomposition [
	"The sign of the unit angstrom is the letter A with a ring."

	self assert: #( 16r212B ) normalizeTo: #( 16rC5 )
]
