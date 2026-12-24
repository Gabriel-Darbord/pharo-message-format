Extension { #name : 'Object' }

{ #category : '*MessageFormat-Core' }
Object >> asMessageInput [
	"The values that a message can read, by name. A program must say which ones an object gives."

	^ MFError signal:
		  'Give the values as a dictionary, or say what the message can read with format:reading:'
]

{ #category : '*MessageFormat-Core' }
Object >> asMessageValueIn: aContext [
	"The value that I am in a message, a MFValue. A message cannot write an object of a class that says nothing here; only a function of the program can use it."

	^ MFObjectValue on: self
]
