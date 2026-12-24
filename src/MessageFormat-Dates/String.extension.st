Extension { #name : 'String' }

{ #category : '*MessageFormat-Dates' }
String >> asMessageTimeZone [
	"The zone with this name, such as `Europe/Paris`, `UTC` or `+05:30`."

	^ MFTimeZone named: self
]
