Extension { #name : 'Symbol' }

{ #category : '*MessageFormat-Core' }
Symbol >> asMessageValueIn: aContext [

	^ MFStringValue string: self asString
]
