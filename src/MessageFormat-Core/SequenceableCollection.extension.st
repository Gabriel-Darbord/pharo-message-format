Extension { #name : 'SequenceableCollection' }

{ #category : '*MessageFormat-Core' }
SequenceableCollection >> asMessageElements [

	^ self asArray
]

{ #category : '*MessageFormat-Core' }
SequenceableCollection >> asMessageInput [
	"My elements are associations of a name and a value."

	^ self asDictionary
]
