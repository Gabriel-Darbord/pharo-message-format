"
I read the numbers of one number format. The text must be a number from its first to its last character, and must have one meaning only. Otherwise I signal an MFReadError.

First I read capital and small letters as different ones, because `Mb` and `MB` are two units. Only a text without a meaning is read again without this difference, and then all its meanings must be the same.
"
Class {
	#name : 'MFNumberReader',
	#superclass : 'Object',
	#instVars : [
		'format',
		'exactLayout',
		'looseLayout'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberReader class >> for: aNumberFormat [

	^ self new
		  setFormat: aNumberFormat;
		  yourself
]

{ #category : 'private' }
MFNumberReader >> exactLayout [

	^ exactLayout ifNil: [ exactLayout := MFNumberLayout for: format foldsCase: false ]
]

{ #category : 'testing' }
MFNumberReader >> isSure: aNumberMeaning [
	"A text that the format does not write itself can be a mistake in the capital letters: `3 mb` is written for millibars, and also for megabytes by people in a hurry. When the program expects a unit or currency, it is the right one here. Kilometers per hour have a name of their own, so `3 km/h` is no mistake for kilometers per henry, which are written `km/H`."

	^ aNumberMeaning rank = 1 or: [ format expectedName isNotNil or: [ format hasNameForPair: aNumberMeaning name ] ]
]

{ #category : 'private' }
MFNumberReader >> looseLayout [

	^ looseLayout ifNil: [ looseLayout := MFNumberLayout for: format foldsCase: true ]
]

{ #category : 'reading' }
MFNumberReader >> meaningOf: aString [
	"The one meaning of the text. Signal an MFReadError when there is none, or more than one. A format for kilometers per hour takes `5 KM/H` for its unit, because kilometers per henry have no name of their own. A format for megabytes does not take `5 mB`, because megabits have one."

	| reading found |
	reading := MFNumberReading read: aString with: self exactLayout.
	found := reading meanings.
	found ifNotEmpty: [
			| meaning |
			meaning := self only: (self nearestOf: found) in: reading.
			(self isSure: meaning) ifTrue: [ ^ meaning ].
			found := { meaning } ].
	reading := MFNumberReading read: aString with: self looseLayout.
	found := found , reading meanings.
	found ifEmpty: [ ^ reading error signal ].
	(format hasNameForPair: format expectedName) ifTrue: [ found := self nearestOf: found ].
	^ self only: found in: reading
]

{ #category : 'private' }
MFNumberReader >> nearestOf: meanings [
	"The meanings of the first rank win. Among them, the currency or unit of the format wins: with the Norwegian crown, `kr` is no other crown."

	| rank nearest own |
	rank := (meanings collect: [ :each | each rank ]) min.
	nearest := meanings select: [ :each | each rank = rank ].
	format expectedName ifNil: [ ^ nearest ].
	own := nearest select: [ :each | each name = format expectedName ].
	^ own ifEmpty: [ nearest ]
]

{ #category : 'private' }
MFNumberReader >> only: meanings in: aReading [
	"The first two meanings by their text stand in the error, so that it is always the same one."

	| different first |
	first := meanings first.
	different := meanings asSet.
	different size > 1 ifTrue: [
			| texts |
			texts := (different collect: [ :each | each text ] as: Array) sort.
			^ (aReading errorAt: first place kind: #ambiguous reason: ('this can be {1} or {2}' format: (texts first: 2))) signal ].
	(format expectedName isNil or: [ first name = format expectedName ]) ifTrue: [ ^ first ].
	^ (aReading errorAt: first place kind: #other reason: ('this is {1} and not {2}' format: {
				    first name.
				    format expectedName })) signal
]

{ #category : 'initialization' }
MFNumberReader >> setFormat: aNumberFormat [

	format := aNumberFormat
]
