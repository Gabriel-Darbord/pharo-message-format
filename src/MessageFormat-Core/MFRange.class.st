"
I am two values of a program that a message writes as a range: numbers, amounts, measures, dates or times.

```smalltalk
(MessageFormat locale: 'en' source: 'Open for {$days} days')
	isolatesDirections: false;
	format: { 'days' -> (MFRange from: 3 to: 5) }.
"">>> 'Open for 3–5 days'""
```

A message can also make a range of two variables, with the option `pharo:to`.
"
Class {
	#name : 'MFRange',
	#superclass : 'Object',
	#instVars : [
		'start',
		'end'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFRange class >> from: anObject to: anotherObject [

	^ self new
		  setStart: anObject end: anotherObject;
		  yourself
]

{ #category : 'converting' }
MFRange >> asMessageValueIn: aContext [

	^ ((start asMessageValueIn: aContext) rangeTo: (end asMessageValueIn: aContext))
		  original: self;
		  yourself
]

{ #category : 'accessing' }
MFRange >> end [

	^ end
]

{ #category : 'printing' }
MFRange >> printOn: aStream [

	aStream
		print: start;
		nextPutAll: ' to ';
		print: end
]

{ #category : 'initialization' }
MFRange >> setStart: anObject end: anotherObject [

	start := anObject.
	end := anotherObject
]

{ #category : 'accessing' }
MFRange >> start [

	^ start
]
