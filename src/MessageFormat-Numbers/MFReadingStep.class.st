"
I am the place that a reading has reached: the position of the next character, and the currencies that the text named so far, each with its rank, and where it named them.
"
Class {
	#name : 'MFReadingStep',
	#superclass : 'Object',
	#instVars : [
		'position',
		'names',
		'place'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFReadingStep class >> at: anInteger [

	^ self at: anInteger names: nil place: anInteger
]

{ #category : 'instance creation' }
MFReadingStep class >> at: anInteger names: aDictionaryOrNil place: aPlace [

	^ self new
		  setPosition: anInteger names: aDictionaryOrNil place: aPlace;
		  yourself
]

{ #category : 'converting' }
MFReadingStep >> movedTo: anInteger [

	^ self class at: anInteger names: names place: place
]

{ #category : 'accessing' }
MFReadingStep >> names [
	"A rank for each currency, or nil when the text named none so far."

	^ names
]

{ #category : 'accessing' }
MFReadingStep >> place [

	^ place
]

{ #category : 'accessing' }
MFReadingStep >> position [

	^ position
]

{ #category : 'initialization' }
MFReadingStep >> setPosition: anInteger names: aDictionaryOrNil place: aPlace [

	position := anInteger.
	names := aDictionaryOrNil.
	place := aPlace
]
