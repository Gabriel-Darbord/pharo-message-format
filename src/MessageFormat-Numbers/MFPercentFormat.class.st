"
I write a number as a percentage: 0.25 is 25%.

```
(MFPercentFormat locale: 'en') format: 1/4
"""">>> '25%'""""
```
"
Class {
	#name : 'MFPercentFormat',
	#superclass : 'MFNumberFormat',
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'private - reading' }
MFPercentFormat >> addNamesTo: aLayout [
	"The compact form can have a word, such as `asilimia 5%`. People write the sign alone."

	| names |
	notation isCompact ifFalse: [ ^ super addNamesTo: aLayout ].
	names := self unitFormat ownNamesFoldingCase: aLayout foldsCase.
	#( '{0}%' '%{0}' ) do: [ :each | names addWrapper: each name: 'percent' rank: 1 ].
	aLayout addNames: names
]

{ #category : 'private' }
MFPercentFormat >> defaultMaximumFraction [
	"A percentage has no fraction, also when the pattern of the compact form is the one of other numbers."

	^ (self symbols patternAt: #( 'percent' )) maximumFraction
]

{ #category : 'initialization' }
MFPercentFormat >> initialize [

	super initialize.
	scale := 100
]

{ #category : 'private' }
MFPercentFormat >> patternPath [
	"In the compact form a small number has no word, and wrapperFor: gives its percent sign too."

	^ notation isCompact
		  ifTrue: [ #( 'decimal' ) ]
		  ifFalse: [ #( 'percent' ) ]
]

{ #category : 'private' }
MFPercentFormat >> unitFormat [

	^ (MFUnitFormat locale: locale)
		  unit: 'percent';
		  yourself
]

{ #category : 'private' }
MFPercentFormat >> wrapperFor: aCategory [
	"A compact pattern has no percent sign. The unit `percent` gives it, as in ICU."

	^ notation isCompact ifTrue: [ self unitFormat wrapperFor: aCategory ]
]

{ #category : 'private' }
MFPercentFormat >> wrapperKind [

	^ #percentSign
]
