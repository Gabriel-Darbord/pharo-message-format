"
I choose the text between the last two elements of a list, when the language changes it for the element that follows. In most languages nothing changes: then I am used myself.

```smalltalk
(MFListJoiner for: 'es') join: ' y ' before: 'iglesias'.
"">>> ' e '""
```

The rules are the ones of the part of LDML about list patterns: https://www.unicode.org/reports/tr35/tr35-general.html#ListPatterns. CLDR has no data for them.
"
Class {
	#name : 'MFListJoiner',
	#superclass : 'Object',
	#category : 'MessageFormat-Locales-Lists',
	#package : 'MessageFormat-Locales',
	#tag : 'Lists'
}

{ #category : 'instance creation' }
MFListJoiner class >> for: aLanguage [
	"The language is an identifier such as `es`."

	^ (self allSubclasses detect: [ :each | each language = aLanguage ] ifNone: [ self ]) new
]

{ #category : 'accessing' }
MFListJoiner class >> language [
	"The language that needs me, or nil."

	^ nil
]

{ #category : 'joining' }
MFListJoiner >> join: aText before: anElement [
	"The first text stands between two elements in the data, and the second one is the element that follows it."

	^ aText
]
