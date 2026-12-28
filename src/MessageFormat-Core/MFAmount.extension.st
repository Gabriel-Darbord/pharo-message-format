Extension { #name : 'MFAmount' }

{ #category : '*MessageFormat-Core' }
MFAmount >> asMessageValueIn: aContext [

	^ MFNumberValue
		  number: (MFDecimal from: number)
		  settings: (Dictionary with: 'currency' -> currency)
		  function: (MFFunctionRegistry standard at: 'currency')
		  context: aContext
]
