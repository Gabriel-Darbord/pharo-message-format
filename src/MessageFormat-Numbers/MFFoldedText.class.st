"
I am a text without the differences that people do not see or do not type: all spaces are the normal one, all minus signs are the one of ASCII, and the marks of the writing direction are gone. The spaces beside a slash are gone too, so `km / h` is `km/h`. I know where each of my characters was in the text.

```
(MFFoldedText from: (String with: $1 with: Character nbsp with: (Character codePoint: 16r2212))) characters
"">>> '1 -'""
```

The texts of the language are folded in the same way before they are compared with me.
"
Class {
	#name : 'MFFoldedText',
	#superclass : 'Object',
	#instVars : [
		'source',
		'characters',
		'positions',
		'foldsCase'
	],
	#classInstVars : [
		'table'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'folding' }
MFFoldedText class >> fold: aString foldsCase: aBoolean [
	"A text of the language, folded and without the spaces at its ends."

	^ (self from: aString foldsCase: aBoolean) characters trim
]

{ #category : 'instance creation' }
MFFoldedText class >> from: aString [

	^ self from: aString foldsCase: false
]

{ #category : 'instance creation' }
MFFoldedText class >> from: aString foldsCase: aBoolean [

	^ self new
		  setSource: aString foldsCase: aBoolean;
		  yourself
]

{ #category : 'private' }
MFFoldedText class >> makeTable [

	| result |
	result := Dictionary new.
	{
		($- -> #( 16r2010 16r2011 16r2012 16r2013 16r2212 16r207B 16r208B 16r2796 16rFE63 16rFF0D )).
		($+ -> #( 16r207A 16r208A 16r2795 16rFE62 16rFF0B )).
		($% -> #( 16r66A 16rFE6A 16rFF05 )).
		((Character codePoint: 16r2030) -> #( 16r609 )).
		($, -> #( 16r60C 16r2E41 )).
		($' -> #( 16r2018 16r2019 16rFF07 )).
		(nil -> #( 16r61C 16r200E 16r200F 16r202A 16r202B 16r202C 16r202D 16r202E 16r2066 16r2067 16r2068 16r2069 )) } do: [ :each |
		each value do: [ :code | result at: (Character codePoint: code) put: each key ] ].
	^ result
]

{ #category : 'folding' }
MFFoldedText class >> table [
	"What a character is replaced with, or nil when it is left out. The minus signs are the ones that ICU takes for one, and the hyphens and the dash that programs put in their place."

	^ table ifNil: [ table := self makeTable ]
]

{ #category : 'accessing' }
MFFoldedText >> at: anIndex [
	"nil after the end."

	^ characters at: anIndex ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MFFoldedText >> characters [

	^ characters
]

{ #category : 'private' }
MFFoldedText >> cutAfter: anInteger [

	characters := characters first: anInteger
]

{ #category : 'private' }
MFFoldedText >> does: someIndexes endWith: aCharacter [

	^ someIndexes isNotEmpty and: [ (characters at: someIndexes last) = aCharacter ]
]

{ #category : 'private' }
MFFoldedText >> fold: aCharacter [

	| character |
	character := aCharacter codePoint < 127
		             ifTrue: [ aCharacter ]
		             ifFalse: [ (self class table at: aCharacter ifAbsent: [ aCharacter ]) ifNil: [ ^ nil ] ].
	(character isSeparator or: [ character codePoint > 127 and: [ Unicode isSpaceSeparator: character ] ]) ifTrue: [
		^ Character space ].
	^ foldsCase
		  ifTrue: [ character asLowercase ]
		  ifFalse: [ character ]
]

{ #category : 'accessing' }
MFFoldedText >> foldsCase [

	^ foldsCase
]

{ #category : 'testing' }
MFFoldedText >> has: aString at: anIndex [

	| offset |
	offset := anIndex - 1.
	offset + aString size > characters size ifTrue: [ ^ false ].
	aString withIndexDo: [ :each :index | (characters at: offset + index) = each ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
MFFoldedText >> leaveOutSpacesBesideSlashes [
	"In `km / h` too, each character that stays keeps its place in the source."

	| kept |
	kept := OrderedCollection new.
	characters withIndexDo: [ :each :index |
			each = $/ ifTrue: [ [ self does: kept endWith: Character space ] whileTrue: [ kept removeLast ] ].
			(each = Character space and: [ self does: kept endWith: $/ ]) ifFalse: [ kept add: index ] ].
	positions := kept collect: [ :index | positions at: index ].
	characters := String streamContents: [ :stream | kept do: [ :index | stream nextPut: (characters at: index) ] ]
]

{ #category : 'accessing' }
MFFoldedText >> placeBefore: anInteger [
	"The first place that has at most this number of characters from there to the end. Spaces do not count."

	| place left |
	place := characters size + 1.
	left := anInteger.
	[ place > 1 ] whileTrue: [
			(characters at: place - 1) = Character space ifFalse: [
					left = 0 ifTrue: [ ^ place ].
					left := left - 1 ].
			place := place - 1 ].
	^ place
]

{ #category : 'accessing' }
MFFoldedText >> restFrom: anIndex [
	"What follows, without the spaces at the ends."

	^ (characters copyFrom: anIndex to: characters size) trim
]

{ #category : 'initialization' }
MFFoldedText >> setSource: aString foldsCase: aBoolean [

	source := aString.
	foldsCase := aBoolean.
	positions := OrderedCollection new.
	characters := String streamContents: [ :stream |
			              aString withIndexDo: [ :each :index |
					              (self fold: each) ifNotNil: [ :character |
							              stream nextPut: character.
							              positions add: index ] ] ].
	(characters includes: $/) ifTrue: [ self leaveOutSpacesBesideSlashes ]
]

{ #category : 'accessing' }
MFFoldedText >> size [

	^ characters size
]

{ #category : 'accessing' }
MFFoldedText >> skipSpacesFrom: anIndex [

	| index |
	index := anIndex.
	[ (self at: index) = Character space ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'accessing' }
MFFoldedText >> source [

	^ source
]

{ #category : 'accessing' }
MFFoldedText >> sourceCharacterAt: anIndex [
	"The character as the user typed it."

	^ source at: (positions at: anIndex)
]

{ #category : 'accessing' }
MFFoldedText >> sourcePositionAt: anIndex [

	^ positions at: anIndex ifAbsent: [ source size + 1 ]
]

{ #category : 'converting' }
MFFoldedText >> upTo: anInteger [
	"Me without the characters after this place. The other ones keep their positions."

	^ self copy cutAfter: anInteger
]
