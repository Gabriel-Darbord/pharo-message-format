"
The Hebrew word for `and` is one letter, which is written together with the word that follows. I put a hyphen between them when what follows is a digit or a letter of another script.
"
Class {
	#name : 'MFHebrewListJoiner',
	#superclass : 'MFListJoiner',
	#category : 'MessageFormat-Locales-Lists',
	#package : 'MessageFormat-Locales',
	#tag : 'Lists'
}

{ #category : 'accessing' }
MFHebrewListJoiner class >> language [

	^ 'he'
]

{ #category : 'testing' }
MFHebrewListJoiner >> isHebrew: aCharacter [
	"The two blocks of Unicode with Hebrew letters."

	^ (aCharacter codePoint between: 16r0590 and: 16r05FF) or: [ aCharacter codePoint between: 16rFB1D and: 16rFB4F ]
]

{ #category : 'joining' }
MFHebrewListJoiner >> join: aText before: anElement [
	"The data already have the hyphen in lists of units."

	^ (aText last = self vav and: [ anElement isNotEmpty and: [ (self isHebrew: anElement first) not ] ])
		  ifTrue: [ aText copyWith: $- ]
		  ifFalse: [ aText ]
]

{ #category : 'accessing' }
MFHebrewListJoiner >> vav [
	"The letter that is the word for `and`."

	^ Character codePoint: 16r05D5
]
