Extension { #name : 'MFMeasure' }

{ #category : '*MessageFormat-Core' }
MFMeasure >> asMessageValueIn: aContext [

	^ MFNumberValue
		  number: (MFDecimal from: number)
		  settings: (Dictionary with: 'unit' -> unit)
		  function: (MFFunctionRegistry standard at: 'unit')
		  context: aContext
]
