"
I write `e` for `y` before the sound of an i, and `u` for `o` before the sound of an o.

```smalltalk
(MFListFormat locale: 'es') format: #( 'padre' 'hijo' ).
"">>> 'padre e hijo'""

(MFListFormat locale: 'es') format: #( 'agua' 'hielo' ).
"">>> 'agua y hielo'""

(MFListFormat locale: 'es')
	type: 'or';
	format: #( '10' '11' ).
"">>> '10 u 11'""
```
"
Class {
	#name : 'MFSpanishListJoiner',
	#superclass : 'MFListJoiner',
	#category : 'MessageFormat-Locales-Lists',
	#package : 'MessageFormat-Locales',
	#tag : 'Lists'
}

{ #category : 'accessing' }
MFSpanishListJoiner class >> language [

	^ 'es'
]

{ #category : 'testing' }
MFSpanishListJoiner >> digitsBefore: aString [
	"The number of digits that the text starts with. A sign that separates groups ends them, so `11.000` has two."

	| index |
	index := aString findFirst: [ :each | each isDigit not ].
	^ index = 0
		  ifTrue: [ aString size ]
		  ifFalse: [ index - 1 ]
]

{ #category : 'joining' }
MFSpanishListJoiner >> join: aText before: anElement [

	(aText = ' y ' and: [ self startsWithSoundOfI: anElement asLowercase ]) ifTrue: [ ^ ' e ' ].
	(aText = ' o ' and: [ self startsWithSoundOfO: anElement asLowercase ]) ifTrue: [ ^ ' u ' ].
	^ aText
]

{ #category : 'testing' }
MFSpanishListJoiner >> startsWithSoundOfI: aString [
	"In `hielo` and `hiato` the i is a consonant."

	(aString beginsWith: 'i') ifTrue: [ ^ true ].
	^ (aString beginsWith: 'hi') and: [ ((aString beginsWith: 'hie') or: [ aString beginsWith: 'hia' ]) not ]
]

{ #category : 'testing' }
MFSpanishListJoiner >> startsWithSoundOfO: aString [
	"8, 80 and 800 are read with an o, and so are 11 and 11 thousand, but not 110 and 1100."

	^ (#( 'o' 'ho' '8' ) anySatisfy: [ :each | aString beginsWith: each ]) or: [
		  (aString beginsWith: '11') and: [ (self digitsBefore: aString) \\ 3 = 2 ] ]
]
