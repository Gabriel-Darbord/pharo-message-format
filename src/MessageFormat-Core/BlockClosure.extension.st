Extension { #name : 'BlockClosure' }

{ #category : '*MessageFormat-Core' }
BlockClosure >> asMessageFunction [
	"The function of a message that I am when I take a value and a MFFunctionCall."

	^ MFBlockFunction block: self
]
