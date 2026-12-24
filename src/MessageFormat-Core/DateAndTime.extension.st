Extension { #name : 'DateAndTime' }

{ #category : '*MessageFormat-Core' }
DateAndTime >> asMessageValueIn: aContext [

	^ ((MFFunctionRegistry standard at: 'datetime') valueOf: (MFMoment fromDateAndTime: self) in: aContext)
		  original: self;
		  yourself
]
