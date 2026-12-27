Extension { #name : 'DateAndTime' }

{ #category : '*MessageFormat-Dates' }
DateAndTime >> asMessageMoment [

	^ MFMoment fromDateAndTime: self
]
