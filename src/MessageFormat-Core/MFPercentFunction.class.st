"
I am `:percent`: 0.25 is written 25%, and 25 is the number that chooses the variant.

```
(MessageFormat locale: 'en' source: '{0.256 :percent maximumFractionDigits=1}') format
"""""">>> '25.6%'""""""
```
"
Class {
	#name : 'MFPercentFunction',
	#superclass : 'MFNumberFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFPercentFunction class >> standardName [

	^ 'percent'
]

{ #category : 'private' }
MFPercentFunction >> checkSelection: aCall settings: settings [
	"I always choose by the plural category."

	^ true
]

{ #category : 'private' }
MFPercentFunction >> comparableNumberFor: aDecimal [

	^ aDecimal * 100
]

{ #category : 'accessing' }
MFPercentFunction >> discardedSettings [

	^ #( 'minimumIntegerDigits' 'roundingIncrement' 'select' )
]

{ #category : 'accessing' }
MFPercentFunction >> formatClass [

	^ MFPercentFormat
]

{ #category : 'private' }
MFPercentFunction >> makeAllowedValues [

	| all |
	all := super makeAllowedValues.
	self discardedSettings do: [ :each | all removeKey: each ].
	^ all
]
