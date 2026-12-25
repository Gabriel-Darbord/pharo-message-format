"
I am a language with the plural categories of ranges as ICU chooses them. ICU takes `other` for a pair that the file `pluralRanges` of CLDR does not name. LDML says to take the category of the second number then, and MFLocale does so.

MFIntlComparison uses me to say whether a difference has this reason.
"
Class {
	#name : 'MFIntlRangeLocale',
	#superclass : 'MFLocale',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFIntlRangeLocale class >> of: aLocale [

	^ self new
		  setId: aLocale id record: aLocale record data: aLocale data;
		  yourself
]

{ #category : 'plurals' }
MFIntlRangeLocale >> rangeCategoryFrom: aCategory to: anotherCategory [

	^ self pluralRanges at: aCategory , '-' , anotherCategory ifAbsent: [ 'other' ]
]
