"
I am `:string`. I write a text as it is, and choose the variant whose key is the same text.

```
(MessageFormat locale: 'en' source: '.input {$state :string} .match $state open {{It is open.}} * {{It is closed.}}')
	format: { 'state' -> 'open' } asDictionary
"""""">>> 'It is open.'""""""
```
"
Class {
	#name : 'MFStringFunction',
	#superclass : 'MFFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFStringFunction class >> standardName [

	^ 'string'
]

{ #category : 'testing' }
MFStringFunction >> acceptsFallback [
	"The tests of the standard ask for it: a missing value chooses `*` without a second error."

	^ true
]

{ #category : 'resolving' }
MFStringFunction >> resolve: aCall [

	| operand string |
	operand := aCall operand ifNil: [ ^ MFBadOperand signal: 'The function needs a text' ].
	operand isFallback ifTrue: [ ^ operand asSelector ].
	string := operand optionText ifNil: [ ^ MFBadOperand signal: 'This value is no text' ].
	^ (MFStringValue string: string)
		  setDirection: operand direction isIsolated: false;
		  asSelector
]
