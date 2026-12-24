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

{ #category : 'initialization' }
MFPercentFormat >> initialize [

	super initialize.
	scale := 100
]

{ #category : 'private' }
MFPercentFormat >> patternPath [

	^ #( 'percent' )
]

{ #category : 'private' }
MFPercentFormat >> wrapperFor: aCategory [
	"A compact pattern has no percent sign. The unit `percent` gives it, as in ICU."

	notation isCompact ifFalse: [ ^ nil ].
	^ (MFUnitFormat locale: locale)
		  unit: 'percent';
		  wrapperFor: aCategory
]

{ #category : 'private' }
MFPercentFormat >> wrapperKind [

	^ #percentSign
]
