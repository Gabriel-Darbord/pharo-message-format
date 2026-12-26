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
MFLocaleRecord >> addSections: aDictionary [

	sections addAll: aDictionary.
	self flush
]

{ #category : 'accessing' }
MFLocaleRecord >> flush [
	"Forget what I read. The compressed sections stay."

	values := Dictionary new
]

{ #category : 'merging' }
MFLocaleRecord >> merge: aDictionary into: aParent removal: aBooleanOrNil [
	"A new dictionary with the values of aParent and the changes of aDictionary, in which aBooleanOrNil stands for a value to leave out. The one of aParent stays as it is, because other locales share it."

	| result |
	result := aParent copy.
	aDictionary keysAndValuesDo: [ :key :value |
			value = aBooleanOrNil
				ifTrue: [ result removeKey: key ifAbsent: [ nil ] ]
				ifFalse: [
						| old |
						old := aParent at: key ifAbsent: [ nil ].
						result at: key put: ((value isDictionary and: [ old isDictionary ])
								 ifTrue: [ self merge: value into: old removal: aBooleanOrNil ]
								 ifFalse: [ value ]) ] ].
	^ result
]

{ #category : 'accessing' }
MFLocaleRecord >> name [

	^ name
]

{ #category : 'accessing' }
MFLocaleRecord >> ownSectionAt: aName [
	"What I change in my parent, which can be nothing."

	^ sections at: aName ifPresent: [ :section | section read ] ifAbsent: [ Dictionary new ]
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

{ #category : 'merging' }
MFLocaleRecord >> readSection: aName [

	| own inherited |
	own := self ownSectionAt: aName.
	inherited := parent ifNil: [ ^ own ] ifNotNil: [ parent sectionAt: aName ].
	^ own ifEmpty: [ inherited ] ifNotEmpty: [ self merge: own into: inherited removal: nil ]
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

{ #category : 'accessing' }
MFLocaleRecord >> sizeInBytesOf: aCollection [
	"What my sections with these names take. A locale has no section for what it takes from its parent."

	^ aCollection sumNumbers: [ :each | sections at: each ifPresent: [ :section | section sizeInBytes ] ifAbsent: [ 0 ] ]
]
