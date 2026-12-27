"
I am one piece of a date pattern: a field such as `yyyy`, a text, or the place of another pattern.
"
Class {
	#name : 'MFDatePatternItem',
	#superclass : 'Object',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'adapting' }
MFDatePatternItem >> adaptedTo: aSkeleton specified: aSkeletonOrNil hourSymbol: aCharacter [
	"Myself, with the length that aSkeleton asks for."

	^ self
]

{ #category : 'testing' }
MFDatePatternItem >> isField [

	^ false
]

{ #category : 'testing' }
MFDatePatternItem >> isPlaceholder: anInteger [

	^ false
]

{ #category : 'accessing' }
MFDatePatternItem >> kind [
	"The type of the part that I write."

	^ #literal
]

{ #category : 'accessing' }
MFDatePatternItem >> patternText [
	"My form in a pattern of CLDR."

	^ self subclassResponsibility
]

{ #category : 'adapting' }
MFDatePatternItem >> replacedIn: patterns [
	"The items that stand in my place when a pattern joins others."

	^ { self }
]

{ #category : 'ranges' }
MFDatePatternItem >> stretchedFrom: someLengths to: aSkeleton [
	"Texts stay as they are. A field can become longer."

	^ self
]

{ #category : 'writing' }
MFDatePatternItem >> textFor: aMoment in: aFormat [
	"What I write."

	^ self subclassResponsibility
]
