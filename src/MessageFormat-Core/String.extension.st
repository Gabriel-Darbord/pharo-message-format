Extension { #name : 'String' }

{ #category : '*MessageFormat-Core' }
String >> asMessageValueIn: aContext [

	^ MFStringValue string: self
]
