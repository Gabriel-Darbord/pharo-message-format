"
I stand for a value that could not be found or made. I write a piece of the message in braces, as the standard says: `{$name}` for a variable, `{|horse|}` for a literal and `{:number}` for a function without an operand.
"
Class {
	#name : 'MFFallbackValue',
	#superclass : 'MFValue',
	#instVars : [
		'source'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFFallbackValue class >> source: aString [

	^ self new
		  setSource: aString;
		  yourself
]

{ #category : 'converting' }
MFFallbackValue >> asNumberValue [

	^ MFBadOperand signal: 'There is no value'
]

{ #category : 'converting' }
MFFallbackValue >> asPart [

	^ self part: (MFPart fallback: source)
]

{ #category : 'testing' }
MFFallbackValue >> isFallback [

	^ true
]

{ #category : 'initialization' }
MFFallbackValue >> setSource: aString [

	source := aString
]

{ #category : 'accessing' }
MFFallbackValue >> source [
	"The piece of the message that I write, without the braces."

	^ source
]

{ #category : 'accessing' }
MFFallbackValue >> unwrap [

	^ nil
]

{ #category : 'copying' }
MFFallbackValue >> withSource: aString [

	^ self copy
		  setSource: aString;
		  yourself
]
