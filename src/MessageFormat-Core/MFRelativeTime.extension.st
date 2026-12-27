Extension { #name : 'MFRelativeTime' }

{ #category : '*MessageFormat-Core' }
MFRelativeTime >> asMessageValueIn: aContext [

	^ (MFFunctionRegistry standard at: 'pharo:relativeTime') valueOf: self in: aContext
]
