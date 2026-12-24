Extension { #name : 'Number' }

{ #category : '*MessageFormat-Core' }
Number >> asMessageValueIn: aContext [

	^ (MFNumberValue
		   number: (MFDecimal from: self)
		   settings: Dictionary new
		   function: aContext numberFunction
		   context: aContext)
		  original: self;
		  yourself
]
