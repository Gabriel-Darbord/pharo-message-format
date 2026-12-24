"
I put text in the normal form C of Unicode, where one letter with its accent is one character. Two texts that look the same are then equal.

The standard asks for it when names and keys are compared.

```
(MFNormalizer normalize: (String with: $e with: (Character codePoint: 16r301))) size
"">>> 1""
```
"
Class {
	#name : 'MFNormalizer',
	#superclass : 'Object',
	#instVars : [
		'decompositions',
		'classes',
		'compositions'
	],
	#category : 'MessageFormat-Locales-Unicode',
	#package : 'MessageFormat-Locales',
	#tag : 'Unicode'
}

{ #category : 'instance creation' }
MFNormalizer class >> decompositions: aDictionary classes: classes exclusions: aString [

	^ self new
		  setDecompositions: aDictionary classes: classes exclusions: aString;
		  yourself
]

{ #category : 'normalizing' }
MFNormalizer class >> normalize: aString [
	"The characters below 16r300 are in form C already, so that most texts need no table."

	^ (aString allSatisfy: [ :each | each asInteger < 16r300 ])
		  ifTrue: [ aString ]
		  ifFalse: [ MFLocaleData current normalizer normalize: aString ]
]

{ #category : 'private' }
MFNormalizer >> classOf: aCharacter [
	"0 for a letter, more for a mark that stands above, below or on the letter before it."

	^ classes at: aCharacter ifAbsent: [ 0 ]
]

{ #category : 'normalizing' }
MFNormalizer >> compose: aString [
	"Join each mark with the last letter, unless another mark of the same class or a higher one is between them."

	| result starter lastClass |
	result := OrderedCollection new: aString size.
	lastClass := 0.
	aString do: [ :each |
			| class joined |
			class := self classOf: each.
			joined := (starter isNotNil and: [ lastClass < class or: [ starter = result size ] ]) ifTrue: [
				          self compose: (result at: starter) with: each ].
			joined ifNotNil: [ result at: starter put: joined ] ifNil: [
					result add: each.
					lastClass := class.
					class = 0 ifTrue: [ starter := result size ] ] ].
	^ String withAll: result
]

{ #category : 'private' }
MFNormalizer >> compose: aCharacter with: another [
	"The one character for both, or nil."

	| first second |
	first := aCharacter asInteger.
	second := another asInteger.
	((first between: 16r1100 and: 16r1112) and: [ second between: 16r1161 and: 16r1175 ]) ifTrue: [
		^ Character codePoint: 16rAC00 + (first - 16r1100 * 588) + (second - 16r1161 * 28) ].
	((first between: 16rAC00 and: 16rD7A3) and: [ first - 16rAC00 \\ 28 = 0 and: [ second between: 16r11A8 and: 16r11C2 ] ]) ifTrue: [
		^ Character codePoint: first + second - 16r11A7 ].
	^ compositions at: (String with: aCharacter with: another) ifAbsent: [ nil ]
]

{ #category : 'normalizing' }
MFNormalizer >> decompose: aString [

	^ String streamContents: [ :stream | aString do: [ :each | self decompose: each on: stream ] ]
]

{ #category : 'private' }
MFNormalizer >> decompose: aCharacter on: aStream [

	| index |
	decompositions at: aCharacter ifPresent: [ :parts | ^ parts do: [ :each | self decompose: each on: aStream ] ].
	index := aCharacter asInteger - 16rAC00.
	(index between: 0 and: 11171) ifFalse: [ ^ aStream nextPut: aCharacter ].
	"A Korean syllable: a first consonant, a vowel, and maybe a last consonant."
	aStream
		nextPut: (Character codePoint: 16r1100 + (index // 588));
		nextPut: (Character codePoint: 16r1161 + (index \\ 588 // 28)).
	index \\ 28 > 0 ifTrue: [ aStream nextPut: (Character codePoint: 16r11A7 + (index \\ 28)) ]
]

{ #category : 'normalizing' }
MFNormalizer >> normalize: aString [

	^ self compose: (self order: (self decompose: aString))
]

{ #category : 'normalizing' }
MFNormalizer >> order: aString [
	"Sort each run of marks by its class. Marks of one class keep their order."

	| result index |
	result := aString copy.
	index := 2.
	[ index <= result size ] whileTrue: [
			| class |
			class := self classOf: (result at: index).
			(class > 0 and: [ (self classOf: (result at: index - 1)) > class ])
				ifTrue: [
						result swap: index with: index - 1.
						index := index - 1 max: 2 ]
				ifFalse: [ index := index + 1 ] ].
	^ result
]

{ #category : 'initialization' }
MFNormalizer >> setDecompositions: aDictionary classes: classDictionary exclusions: aString [
	"A decomposition can be undone when it has two characters, starts with a letter, and is not excluded."

	classes := Dictionary new.
	classDictionary keysAndValuesDo: [ :class :characters | characters do: [ :each | classes at: each put: class asInteger ] ].
	decompositions := Dictionary new.
	compositions := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :parts |
			decompositions at: key first put: parts.
			(parts size = 2 and: [
				 (self classOf: parts first) = 0 and: [ (self classOf: key first) = 0 and: [ (aString includes: key first) not ] ] ]) ifTrue: [
				compositions at: parts put: key first ] ]
]
