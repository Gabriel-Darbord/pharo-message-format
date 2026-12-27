"
I am a text: a literal of the message, a string of the program, or what `:string` answers. Only `:string` makes me choose a variant.
"
Class {
	#name : 'MFStringValue',
	#superclass : 'MFValue',
	#instVars : [
		'string'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFStringValue class >> string: aString [

	^ self new
		  setString: aString;
		  yourself
]

{ #category : 'converting' }
MFStringValue >> asDateValueIn: aContext [
	"A text in the form of ISO 8601."

	^ (MFMoment readFrom: string)
		  ifNil: [ MFBadOperand signal: ('`{1}` is not a date such as 2026-01-02 or 2026-01-02T15:04:05Z' format: { string }) ]
		  ifNotNil: [ :moment | (MFFunctionRegistry standard at: 'datetime') valueOf: moment in: aContext ]
]

{ #category : 'converting' }
MFStringValue >> asNumberValue [

	^ (MFDecimal readFrom: string)
		  ifNil: [ MFBadOperand signal: ('`{1}` is not a number' format: { string }) ]
		  ifNotNil: [ :number | MFNumberValue number: number ]
]

{ #category : 'converting' }
MFStringValue >> asPart [

	^ self part: (MFPart type: #string value: string)
]

{ #category : 'selecting' }
MFStringValue >> matches: aKey [

	^ (UnicodeNormalizationForm nfc normalize: string) = aKey
]

{ #category : 'accessing' }
MFStringValue >> optionText [

	^ string
]

{ #category : 'initialization' }
MFStringValue >> setString: aString [

	string := aString
]

{ #category : 'accessing' }
MFStringValue >> text [

	^ string
]

{ #category : 'accessing' }
MFStringValue >> unwrap [

	^ string
]
