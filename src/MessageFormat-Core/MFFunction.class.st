"
I am a function that a message can name, such as `:number`. MFFunctionRegistry keeps me under my name.

My one duty is `resolve:`. It takes a MFFunctionCall, with the operand and the options, and answers a MFValue. When it cannot, it signals a MFFunctionError, and the message writes `{$name}` in the place of the value.

For a function of your own a block is mostly enough, see MFFunctionRegistry. Make a subclass of mine when the function also chooses variants, or has settings that a later function takes over.
"
Class {
	#name : 'MFFunction',
	#superclass : 'Object',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'testing' }
MFFunction >> acceptsFallback [
	"Whether I am also called when the operand has no value."

	^ false
]

{ #category : 'converting' }
MFFunction >> asMessageFunction [

	^ self
]

{ #category : 'resolving' }
MFFunction >> resolve: aCall [
	"Answer a MFValue. Signal a MFFunctionError when there is none."

	^ self subclassResponsibility
]
