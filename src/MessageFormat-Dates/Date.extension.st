Extension { #name : 'Date' }

{ #category : '*MessageFormat-Dates' }
Date >> asMessageMoment [

	^ MFMoment fromDate: self
]
