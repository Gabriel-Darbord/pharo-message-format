Extension { #name : 'Character' }

{ #category : '*MessageFormat-Core' }
Character >> asMessageValueIn: aContext [

	^ MFStringValue string: self asString
]
