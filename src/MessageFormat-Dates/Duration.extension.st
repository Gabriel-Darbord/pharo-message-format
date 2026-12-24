Extension { #name : 'Duration' }

{ #category : '*MessageFormat-Dates' }
Duration >> asMessageTimeZone [
	"The zone that is always this long before UTC, as the offset of a DateAndTime. Signal MFMissingData when no clock can have this distance."

	self asSeconds abs > MFTimeZone maximumOffset ifTrue: [
		^ MFMissingData signal: ('No time zone is {1} away from UTC' format: { self }) ].
	^ MFTimeZone offset: self asSeconds
]
