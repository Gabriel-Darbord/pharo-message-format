"
I am a pattern of CLDR for dates or times: `d MMM y` or `HH:mm`. Letters are fields, quotes make letters a text. `{0}` and `{1}` stand for other patterns.

```
(MFDatePattern from: 'd ''de'' MMMM') fields size
"">>> 2""
```
"
Class {
	#name : 'MFDatePattern',
	#superclass : 'Object',
	#instVars : [
		'items'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'testing' }
MFDatePattern class >> canRead: aString [
	"No for a pattern with a field that no message can ask for, such as the week of the year."

	| isQuoted |
	isQuoted := false.
	^ aString allSatisfy: [ :each |
			  each = $' ifTrue: [ isQuoted := isQuoted not ].
			  isQuoted or: [ (self isLetter: each) not or: [ MFDateField includesSymbol: each ] ] ]
]

{ #category : 'instance creation' }
MFDatePattern class >> from: aString [
	"Read the syntax of CLDR."

	| items stream |
	items := OrderedCollection new.
	stream := aString readStream.
	[ stream atEnd ] whileFalse: [ items add: (self nextItemFrom: stream) ].
	^ self items: items asArray
]

{ #category : 'private' }
MFDatePattern class >> isLetter: aCharacter [
	"Only the letters of English are fields."

	^ (aCharacter between: $a and: $z) or: [ aCharacter between: $A and: $Z ]
]

{ #category : 'instance creation' }
MFDatePattern class >> items: aCollection [

	^ self new
		  setItems: aCollection;
		  yourself
]

{ #category : 'instance creation' }
MFDatePattern class >> joining: aString [
	"The pattern for a text with the places `{0}` and `{1}`, in which letters are only letters: `{0} a el {1}`."

	| number |
	number := -1.
	^ self items: ((MFTemplate from: aString) pieces collect: [ :each |
				   each isString
					   ifTrue: [ MFDateLiteral text: each ]
					   ifFalse: [ MFDatePlaceholder number: each ] ])
]

{ #category : 'private' }
MFDatePattern class >> nextFieldFrom: aStream [

	| symbol length |
	symbol := aStream next.
	length := 1.
	[ aStream peekFor: symbol ] whileTrue: [ length := length + 1 ].
	^ MFDateField symbol: symbol length: length
]

{ #category : 'private' }
MFDatePattern class >> nextItemFrom: aStream [

	| first |
	first := aStream peek.
	first = $' ifTrue: [ ^ MFDateLiteral text: (self nextQuotedFrom: aStream) ].
	first = ${ ifTrue: [
			aStream next.
			^ MFDatePlaceholder number: (aStream upTo: $}) asInteger ].
	^ (self isLetter: first)
		  ifTrue: [ self nextFieldFrom: aStream ]
		  ifFalse: [ MFDateLiteral text: (self nextTextFrom: aStream) ]
]

{ #category : 'private' }
MFDatePattern class >> nextQuotedFrom: aStream [
	"Two quotes are one quote as a text."

	aStream next.
	(aStream peekFor: $') ifTrue: [ ^ '''' ].
	^ String streamContents: [ :text |
			  [
				  text nextPutAll: (aStream upTo: $').
				  aStream peekFor: $' ] whileTrue: [ text nextPut: $' ] ]
]

{ #category : 'private' }
MFDatePattern class >> nextTextFrom: aStream [

	^ String streamContents: [ :text |
			  [ aStream atEnd or: [ aStream peek = $' or: [ aStream peek = ${ or: [ self isLetter: aStream peek ] ] ] ] whileFalse: [
				  text nextPut: aStream next ] ]
]

{ #category : 'converting' }
MFDatePattern >> , aDatePattern [

	^ self class items: items , aDatePattern items
]

{ #category : 'adapting' }
MFDatePattern >> adaptedTo: aSkeleton specified: aSkeletonOrNil hourSymbol: aCharacter [
	"A pattern whose fields have the lengths that aSkeleton asks for."

	^ self class items: (items collect: [ :each | each adaptedTo: aSkeleton specified: aSkeletonOrNil hourSymbol: aCharacter ])
]

{ #category : 'accessing' }
MFDatePattern >> fields [

	^ items select: [ :each | each isField ]
]

{ #category : 'testing' }
MFDatePattern >> hasFieldOfKind: aSymbol [

	^ items anySatisfy: [ :each | each kind = aSymbol ]
]

{ #category : 'testing' }
MFDatePattern >> hasFieldWithSymbol: aCharacter [

	^ self fields anySatisfy: [ :each | each symbol = aCharacter ]
]

{ #category : 'accessing' }
MFDatePattern >> indexOfPlaceholder: aNumber [

	^ items findFirst: [ :each | each isPlaceholder: aNumber ]
]

{ #category : 'accessing' }
MFDatePattern >> items [

	^ items
]

{ #category : 'writing' }
MFDatePattern >> partsFor: aMoment in: aFormat [
	"Associations of a kind and a text. Texts between fields that stand side by side become one."

	| parts |
	parts := OrderedCollection new.
	items do: [ :each |
			| text |
			text := each textFor: aMoment in: aFormat.
			(each isField not and: [ parts isNotEmpty and: [ parts last key = #literal ] ])
				ifTrue: [ parts addLast: #literal -> (parts removeLast value , text) ]
				ifFalse: [ parts addLast: each kind -> text ] ].
	^ parts asArray
]

{ #category : 'printing' }
MFDatePattern >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self text;
		nextPut: $)
]

{ #category : 'initialization' }
MFDatePattern >> setItems: aCollection [

	items := aCollection
]

{ #category : 'accessing' }
MFDatePattern >> skeleton [

	^ MFDateSkeleton fields: self fields
]

{ #category : 'converting' }
MFDatePattern >> splitAt: aNumber [
	"The two patterns that stand before and after the place of a number, such as `{0}`."

	| index |
	index := self indexOfPlaceholder: aNumber.
	^ {
		  (self class items: (items first: index - 1)).
		  (self class items: (items allButFirst: index)) }
]

{ #category : 'ranges' }
MFDatePattern >> stretchedFrom: someLengths to: aSkeleton [
	"I am the pattern of a range whose fields have someLengths by their letters. aSkeleton asks perhaps for longer names."

	^ self class items: (items collect: [ :each | each stretchedFrom: someLengths to: aSkeleton ])
]

{ #category : 'accessing' }
MFDatePattern >> text [
	"My form in CLDR."

	^ String streamContents: [ :stream | items do: [ :each | stream nextPutAll: each patternText ] ]
]

{ #category : 'adapting' }
MFDatePattern >> with: patterns [
	"Put the patterns in the places of `{0}` and `{1}`."

	^ self class items: (items flatCollect: [ :each | each replacedIn: patterns ])
]
