"
I am a fault in a method of the library, for as long as a block runs. A check that compares the library with something else must see me, and a test of this check plants me to prove it.

My block gets the right answer of the method, and gives the one that the caller sees:

```smalltalk
| locale |
locale := MFLocale named: 'en'.
MFPlantedFault
	in: MFLocale
	at: #rangeCategoryFrom:to:
	answering: [ :right | 'one' ]
	during: [ locale rangeCategoryFrom: 'other' to: 'other' ]
"">>> 'one'""
```

I stand in the place of the method in the dictionary of its class, and the virtual machine then sends me `run:with:in:`. The source of the method does not change, and the method comes back also after an error.
"
Class {
	#name : 'MFPlantedFault',
	#superclass : 'Object',
	#instVars : [
		'method',
		'block'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'planting' }
MFPlantedFault class >> in: aClass at: aSelector answering: aBlock during: anotherBlock [
	"The answer of anotherBlock. The method comes back also when the fault cannot be planted."

	| methods method |
	methods := aClass methodDict.
	method := methods at: aSelector.
	^ [
		  methods at: aSelector put: (self new
				   setMethod: method block: aBlock;
				   yourself).
		  anotherBlock value ] ensure: [ methods at: aSelector put: method ]
]

{ #category : 'initialization' }
MFPlantedFault >> cachePragmas [
	"In Pharo 13 the dictionary of the methods asks for this. The cache keeps the pragmas of the method itself."

	
]

{ #category : 'evaluating' }
MFPlantedFault >> run: aSelector with: anArray in: anObject [
	"The virtual machine sends this in the place of the method."

	^ block value: (method valueWithReceiver: anObject arguments: anArray)
]

{ #category : 'initialization' }
MFPlantedFault >> setMethod: aCompiledMethod block: aBlock [

	method := aCompiledMethod.
	block := aBlock
]
