"
I am the record of one locale in MFMixedLocaleData, which makes my sections from the ones of two releases.
"
Class {
	#name : 'MFMixedLocaleRecord',
	#superclass : 'MFLocaleRecord',
	#instVars : [
		'data'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFMixedLocaleRecord class >> named: aString in: aMixedLocaleData [

	^ (self name: aString parent: nil sections: Dictionary new)
		  setData: aMixedLocaleData;
		  yourself
]

{ #category : 'merging' }
MFMixedLocaleRecord >> readSection: aName [

	^ data section: aName of: name
]

{ #category : 'initialization' }
MFMixedLocaleRecord >> setData: aMixedLocaleData [

	data := aMixedLocaleData
]
