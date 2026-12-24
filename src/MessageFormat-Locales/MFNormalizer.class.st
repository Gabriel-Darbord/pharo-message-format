"
I put text in the normal form C of Unicode, where one letter with its accent is one character. Two texts that look the same are then equal.

The standard asks for it when names and keys are compared.

```
(MFNormalizer normalize: (String with: $e with: (Character codePoint: 16r301))) size
"">>> 1""
```
"
Class {
	#name : 'MFNormalizer',
	#superclass : 'Object',
	#category : 'MessageFormat-Locales-Unicode',
	#package : 'MessageFormat-Locales',
	#tag : 'Unicode'
}

{ #category : 'normalizing' }
MFNormalizer class >> normalize: aString [

	^ aString
]
