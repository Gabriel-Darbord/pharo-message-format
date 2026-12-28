"
I am one meaning of a text: the exact number, and the currency or the unit when the text has one. My rank is 1 when all texts are the ones that the format writes itself, and 2 otherwise. Two meanings are equal when they say the same, whatever their rank.
"
Class {
	#name : 'MFNumberMeaning',
	#superclass : 'Object',
	#instVars : [
		'decimal',
		'name',
		'rank',
		'place'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberMeaning class >> decimal: aDecimal name: aStringOrNil rank: anInteger place: aPlace [

	^ self new
		  setDecimal: aDecimal
		  name: aStringOrNil
		  rank: anInteger
		  place: aPlace;
		  yourself
]

{ #category : 'comparing' }
MFNumberMeaning >> = anObject [

	^ self species = anObject species and: [ decimal = anObject decimal and: [ name = anObject name ] ]
]

{ #category : 'accessing' }
MFNumberMeaning >> decimal [

	^ decimal
]

{ #category : 'comparing' }
MFNumberMeaning >> hash [

	^ decimal hash bitXor: name hash
]

{ #category : 'accessing' }
MFNumberMeaning >> name [
	"The code of the currency or the name of the unit, or nil."

	^ name
]

{ #category : 'accessing' }
MFNumberMeaning >> negative: aBoolean place: anInteger [
	"Me after a sign, with the name at this place."

	^ self class
		  decimal: (MFDecimal negative: aBoolean magnitude: decimal magnitude)
		  name: name
		  rank: rank
		  place: anInteger
]

{ #category : 'accessing' }
MFNumberMeaning >> place [
	"Where the text has the name."

	^ place
]

{ #category : 'printing' }
MFNumberMeaning >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self text;
		nextPut: $)
]

{ #category : 'accessing' }
MFNumberMeaning >> rank [

	^ rank
]

{ #category : 'initialization' }
MFNumberMeaning >> setDecimal: aDecimal name: aStringOrNil rank: anInteger place: aPlace [

	decimal := aDecimal.
	name := aStringOrNil.
	rank := anInteger.
	place := aPlace
]

{ #category : 'accessing' }
MFNumberMeaning >> text [
	"The number and its name, for the text of an error."

	| number |
	number := decimal plainText ifNil: [ decimal asNumber printString ].
	^ name ifNil: [ number ] ifNotNil: [ number , ' ' , name ]
]

{ #category : 'accessing' }
MFNumberMeaning >> withRank: anInteger [

	^ self class
		  decimal: decimal
		  name: name
		  rank: anInteger
		  place: place
]
