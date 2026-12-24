"
I am an amount of money: a number and the code of its currency. Give me to a message that uses `:currency`. The message then cannot change the currency, so a translation never turns euros into dollars.

```
(MessageFormat locale: 'en' source: 'You pay {$price :currency}.')
	format: { 'price' -> (MFAmount number: 12.5 currency: 'EUR') } asDictionary
"""""">>> 'You pay €12.50.'""""""
```
"
Class {
	#name : 'MFAmount',
	#superclass : 'Object',
	#instVars : [
		'number',
		'currency'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFAmount class >> number: aNumber currency: aString [

	^ self new
		  setNumber: aNumber currency: aString;
		  yourself
]

{ #category : 'converting' }
MFAmount >> asMessageValueIn: aContext [

	^ MFNumberValue
		  number: (MFDecimal from: number)
		  settings: (Dictionary with: 'currency' -> currency)
		  function: (MFFunctionRegistry standard at: 'currency')
		  context: aContext
]

{ #category : 'accessing' }
MFAmount >> currency [

	^ currency
]

{ #category : 'accessing' }
MFAmount >> number [

	^ number
]

{ #category : 'printing' }
MFAmount >> printOn: aStream [

	aStream
		print: number;
		space;
		nextPutAll: currency
]

{ #category : 'initialization' }
MFAmount >> setNumber: aNumber currency: aString [

	number := aNumber.
	currency := aString asUppercase
]
