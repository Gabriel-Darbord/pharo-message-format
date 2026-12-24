"
I am a function of a program, written as a block. The block takes the value and the MFFunctionCall; it may leave out the second. Without an operand in the message the value is nil.
"
Class {
	#name : 'MFBlockFunction',
	#superclass : 'MFFunction',
	#instVars : [
		'block'
	],
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
MFBlockFunction class >> block: aBlock [

	^ self new
		  block: aBlock;
		  yourself
]

{ #category : 'initialization' }
MFBlockFunction >> block: aBlock [

	block := aBlock
]

{ #category : 'resolving' }
MFBlockFunction >> resolve: aCall [

	^ (block cull: aCall value cull: aCall) asMessageValueIn: aCall context
]
