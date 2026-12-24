Extension { #name : 'Error' }

{ #category : '*MessageFormat-Core' }
Error >> asMessageError [
	"The error of a message that I am the cause of."

	^ MFFunctionError new
		  cause: self;
		  messageText: self description;
		  yourself
]
