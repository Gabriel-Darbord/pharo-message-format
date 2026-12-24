"
I am a pattern that a language has, under its skeleton. `isSpecified` tells that CLDR gave the skeleton: the lengths of my fields can then differ from it on purpose.
"
Class {
	#name : 'MFDatePatternEntry',
	#superclass : 'Object',
	#instVars : [
		'skeleton',
		'pattern',
		'isSpecified'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFDatePatternEntry class >> skeleton: aSkeleton pattern: aPattern isSpecified: aBoolean [

	^ self new
		  setSkeleton: aSkeleton pattern: aPattern isSpecified: aBoolean;
		  yourself
]

{ #category : 'testing' }
MFDatePatternEntry >> isSpecified [

	^ isSpecified
]

{ #category : 'accessing' }
MFDatePatternEntry >> pattern [

	^ pattern
]

{ #category : 'adapting' }
MFDatePatternEntry >> patternFor: aSkeleton hourSymbol: aCharacter [

	^ pattern adaptedTo: aSkeleton specified: self specifiedSkeleton hourSymbol: aCharacter
]

{ #category : 'printing' }
MFDatePatternEntry >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: skeleton text;
		space;
		nextPutAll: pattern text;
		nextPut: $)
]

{ #category : 'initialization' }
MFDatePatternEntry >> setSkeleton: aSkeleton pattern: aPattern isSpecified: aBoolean [

	skeleton := aSkeleton.
	pattern := aPattern.
	isSpecified := aBoolean
]

{ #category : 'accessing' }
MFDatePatternEntry >> skeleton [

	^ skeleton
]

{ #category : 'accessing' }
MFDatePatternEntry >> specifiedSkeleton [

	^ isSpecified ifTrue: [ skeleton ]
]
