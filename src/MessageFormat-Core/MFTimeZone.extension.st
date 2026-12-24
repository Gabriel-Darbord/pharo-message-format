Extension { #name : 'MFTimeZone' }

{ #category : '*MessageFormat-Core' }
MFTimeZone >> asMessageValueIn: aContext [
	"The value of the option `timeZone`."

	^ MFStringValue string: self identifier
]
