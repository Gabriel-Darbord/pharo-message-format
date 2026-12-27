"
I find what a dictionary changes in another one, so that a file says only this. My removal stands for a value that only the other one has: nil between a locale and its parent, and false between a calendar and the Gregorian one. They are two, because a line of a file can need both.
```
(MFSectionDifference removal: false) from: { 'day' -> 1. 'week' -> 7 } asDictionary to: { 'day' -> 2 } asDictionary
"">>> { 'day' -> 2. 'week' -> false } asDictionary""
```
"
Class {
	#name : 'MFSectionDifference',
	#superclass : 'Object',
	#instVars : [
		'removal'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'instance creation' }
MFSectionDifference class >> removal: aBooleanOrNil [

	^ self new
		  setRemoval: aBooleanOrNil;
		  yourself
]

{ #category : 'operations' }
MFSectionDifference >> from: aParent to: aDictionary [
	"What aDictionary changes in aParent: a value that is different or new, and my removal for a value that only the parent has."

	| result |
	result := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			| old |
			old := aParent at: key ifAbsent: [ nil ].
			value = old ifFalse: [
					result at: key put: ((value isDictionary and: [ old isDictionary ])
							 ifTrue: [ self from: old to: value ]
							 ifFalse: [ value ]) ] ].
	aParent keysDo: [ :key | (aDictionary includesKey: key) ifFalse: [ result at: key put: removal ] ].
	^ result
]

{ #category : 'initialization' }
MFSectionDifference >> setRemoval: aBooleanOrNil [

	removal := aBooleanOrNil
]
