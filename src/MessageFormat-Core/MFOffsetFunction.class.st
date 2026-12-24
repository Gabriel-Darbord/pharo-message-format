"
I am `:offset`. I add a small integer to a number, or subtract it, for a text such as ""Ada and 3 others"".

```
(MessageFormat locale: 'en' source: 'Ada and {4 :offset subtract=1} others') format
"""""">>> 'Ada and 3 others'""""""
```
"
Class {
	#name : 'MFOffsetFunction',
	#superclass : 'MFNumberFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFOffsetFunction class >> standardName [

	^ 'offset'
]

{ #category : 'private' }
MFOffsetFunction >> makeAllowedValues [

	^ {
		  ('add' -> (0 to: 99)).
		  ('subtract' -> (0 to: 99)) } asDictionary
]

{ #category : 'private' }
MFOffsetFunction >> numberFrom: operand settings: settings call: aCall [
	"Take my options out of the settings again: they are done."

	| offset |
	((aCall hasOption: 'add') and: [ aCall hasOption: 'subtract' ]) ifTrue: [
		MFBadOption signal: 'Only one of the options add and subtract is allowed' ].
	offset := settings removeKey: 'add' ifAbsent: [
			          (settings
				           removeKey: 'subtract'
				           ifAbsent: [ MFBadOption signal: 'The function needs the option add or subtract, with a small integer' ]) negated ].
	^ operand number isFinite
		  ifTrue: [ MFDecimal from: operand number asNumber + offset ]
		  ifFalse: [ operand number ]
]

{ #category : 'private' }
MFOffsetFunction >> read: aName value: aValue into: settings for: aCall [
	"A wrong value leaves no text: the number without its offset would be a lie."

	| text |
	(allowedValues includesKey: aName) ifFalse: [ ^ self ].
	text := aValue optionText.
	(allowedValues at: aName) detect: [ :each | each asString = text ] ifFound: [ :value | settings at: aName put: value ] ifNone: [
			MFBadOption signal: ('{1}: `{2}` is not a small integer' format: {
						 aName.
						 text }) ]
]
