"
A text is no number in a language, or it can be two different ones. I know the text, the place where it stops to make sense, and the reason.

```
[ (MFNumberFormat locale: 'en') read: '1,23' ] on: MFReadError do: [ :error | error start -> error kind ]
"">>> 2->#group""
```

A program that shows its own words to the user takes `start` and `kind`. The kinds are:

- #empty: there is nothing to read
- #number: a number is missing
- #group: a group sign is at a wrong place, or it is not the one of the language
- #digits: the digits come from two numbering systems
- #exponent: the exponent is greater than the limit
- #special: the text says infinity, or that it is no number
- #sign: a sign such as the percent sign is missing
- #name: the currency or the unit is missing, or not known
- #other: it is another currency or unit than the format has
- #ambiguous: the text has two meanings
- #unexpected: the rest of the text has no meaning
"
Class {
	#name : 'MFReadError',
	#superclass : 'MFError',
	#instVars : [
		'source',
		'start',
		'kind'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFReadError class >> source: aString start: anInteger kind: aSymbol reason: aReason [

	^ self new
		  setSource: aString start: anInteger kind: aSymbol;
		  messageText: aReason;
		  yourself
]

{ #category : 'accessing' }
MFReadError >> description [

	^ 'At {1}: {2}.' format: {
			  start.
			  self reason }
]

{ #category : 'accessing' }
MFReadError >> kind [
	"A name for the reason, one of the list in my class comment."

	^ kind
]

{ #category : 'accessing' }
MFReadError >> reason [
	"What is wrong, without the place."

	^ messageText
]

{ #category : 'initialization' }
MFReadError >> setSource: aString start: anInteger kind: aSymbol [

	source := aString.
	start := anInteger.
	kind := aSymbol
]

{ #category : 'accessing' }
MFReadError >> source [
	"The text that was read."

	^ source
]

{ #category : 'accessing' }
MFReadError >> start [
	"The position of the first character that has no meaning. It is one more than the size of the text when something is missing at the end."

	^ start
]
