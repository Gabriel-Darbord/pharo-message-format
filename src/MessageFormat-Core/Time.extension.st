Extension { #name : 'Time' }

{ #category : '*MessageFormat-Core' }
Time >> asMessageValueIn: aContext [

	^ ((MFFunctionRegistry standard at: 'time') valueOf: (MFMoment fromTime: self) in: aContext)
		  original: self;
		  yourself
]
