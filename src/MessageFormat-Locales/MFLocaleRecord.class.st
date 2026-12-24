"
I am the data of one locale: its own sections, and my parent for everything else. `sectionAt:` answers a section as the locale sees it, with the values of its parents.
"
Class {
	#name : 'MFLocaleRecord',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parent',
		'sections',
		'values'
	],
	#category : 'MessageFormat-Locales-Data',
	#package : 'MessageFormat-Locales',
	#tag : 'Data'
}

{ #category : 'instance creation' }
MFLocaleRecord class >> name: aString parent: aRecord sections: aDictionary [

	^ self new
		  setName: aString parent: aRecord sections: aDictionary;
		  yourself
]

{ #category : 'accessing' }
MFLocaleRecord >> flush [
	"Forget what I read. The compressed sections stay."

	values := Dictionary new
]

{ #category : 'private' }
MFLocaleRecord >> merge: aDictionary into: aParent [
	"A new dictionary. The one of aParent stays as it is, because other locales share it."

	| result |
	result := aParent copy.
	aDictionary keysAndValuesDo: [ :key :value |
			| old |
			old := aParent at: key ifAbsent: [ nil ].
			value ifNil: [ result removeKey: key ifAbsent: [ nil ] ] ifNotNil: [
					result at: key put: ((value isDictionary and: [ old isDictionary ])
							 ifTrue: [ self merge: value into: old ]
							 ifFalse: [ value ]) ] ].
	^ result
]

{ #category : 'accessing' }
MFLocaleRecord >> name [

	^ name
]

{ #category : 'accessing' }
MFLocaleRecord >> parent [

	^ parent
]

{ #category : 'printing' }
MFLocaleRecord >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'private' }
MFLocaleRecord >> readSection: aName [

	| own inherited |
	own := sections at: aName ifPresent: [ :section | section read ] ifAbsent: [ Dictionary new ].
	inherited := parent ifNil: [ ^ own ] ifNotNil: [ parent sectionAt: aName ].
	^ own ifEmpty: [ inherited ] ifNotEmpty: [ self merge: own into: inherited ]
]

{ #category : 'accessing' }
MFLocaleRecord >> sectionAt: aName [
	"The section, with the values of my parents where I have none."

	^ values at: aName ifAbsentPut: [ self readSection: aName ]
]

{ #category : 'initialization' }
MFLocaleRecord >> setName: aString parent: aRecord sections: aDictionary [

	name := aString.
	parent := aRecord.
	sections := aDictionary.
	values := Dictionary new
]

{ #category : 'accessing' }
MFLocaleRecord >> sizeInBytes [

	^ sections sumNumbers: [ :each | each sizeInBytes ]
]
