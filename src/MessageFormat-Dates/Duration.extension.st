Extension { #name : 'Duration' }

{ #category : '*MessageFormat-Dates' }
Duration >> asMessageTimeZone [
	"The zone that is always this long before UTC, as the offset of a DateAndTime."

	^ MFTimeZone offset: self asSeconds
]
