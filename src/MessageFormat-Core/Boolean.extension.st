Extension { #name : 'Boolean' }

{ #category : '*MessageFormat-Core' }
Boolean >> asMessageValueIn: aContext [
	"`true` or `false`, for the keys of variants."

	^ MFStringValue string: self printString
]
