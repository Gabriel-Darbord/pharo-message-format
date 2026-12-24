Extension { #name : 'MFValue' }

{ #category : '*MessageFormat-Conformance' }
MFValue >> asTestValue [
	"The value of a function of the tests of the standard, from a number or a text."

	^ MFTestValue new
		  number: self asNumberValue number;
		  yourself
]
