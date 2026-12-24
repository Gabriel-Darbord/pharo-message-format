Extension { #name : 'Date' }

{ #category : '*MessageFormat-Core' }
Date >> asMessageValueIn: aContext [

	^ ((MFFunctionRegistry standard at: 'date') valueOf: (MFMoment fromDate: self) in: aContext)
		  original: self;
		  yourself
]
