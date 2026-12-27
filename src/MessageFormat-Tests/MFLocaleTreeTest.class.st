"
I test the names of locales, their parents, and the locale that serves a name best.
"
Class {
	#name : 'MFLocaleTreeTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'running' }
MFLocaleTreeTest >> assertBestNames: aCollection [

	aCollection pairsDo: [ :asked :expected | self assert: asked -> (self locale: asked) dataName equals: asked -> expected ]
]

{ #category : 'tests' }
MFLocaleTreeTest >> testDirection [

	#( 'ar' 'he' 'fa' 'ur' 'pa-Arab' 'uz-AF' 'ff-Adlm' 'yi' ) do: [ :each |
		self assert: (self locale: each) isRightToLeft description: each ].
	#( 'en' 'pa' 'uz' 'ja' 'tlh' ) do: [ :each | self assert: (self locale: each) isLeftToRight description: each ]
]

{ #category : 'tests' }
MFLocaleTreeTest >> testEveryLocaleReachesTheRoot [

	self data availableNames do: [ :each |
			| chain |
			chain := self data tree chainOf: each.
			self assert: chain last equals: 'root'.
			chain do: [ :name | self assert: (self data tree names includes: name) description: name ] ]
]

{ #category : 'tests' }
MFLocaleTreeTest >> testExactNames [

	self assertBestNames: #( 'fr' 'fr' 'fr-CA' 'fr-CA' 'fr_ca' 'fr-CA' 'zh-Hant-HK' 'zh-Hant-HK' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testIdReadsAllForms [

	| id |
	id := MFLocaleId from: 'ZH_hant-tw-u-nu-hanidec-hc-h23'.
	self assert: id name equals: 'zh-Hant-TW'.
	self assert: (id keywordAt: 'nu') equals: 'hanidec'.
	self assert: (id keywordAt: 'hc') equals: 'h23'.
	self assert: (id keywordAt: 'ca') isNil.
	self assert: (MFLocaleId from: 'sl-rozaj-1994') variants equals: #( 'rozaj' '1994' ).
	self assert: (MFLocaleId from: 'es-419') region equals: '419'
]

{ #category : 'tests' }
MFLocaleTreeTest >> testKeywordOfTwoParts [

	self assert: ((MFLocaleId from: 'ar-u-ca-islamic-umalqura-nu-latn') keywordAt: 'ca') equals: 'islamic-umalqura'.
	self assert: ((MFLocaleId from: 'ar-u-ca-islamic-umalqura-nu-latn') keywordAt: 'nu') equals: 'latn'
]

{ #category : 'tests' }
MFLocaleTreeTest >> testLikelyScript [

	self assertBestNames:
		#( 'zh-TW' 'zh-Hant' 'zh-HK' 'zh-Hant-HK' 'zh-CN' 'zh-Hans' 'sr-ME' 'sr-Latn-ME' 'uz-AF' 'uz-Arab' 'pa-PK' 'pa-Arab' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testOldNames [

	self assertBestNames: #( 'iw' 'he' 'sh' 'sr-Latn' 'tl' 'fil' 'mo' 'ro' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testParentsOfCldr [
	"These cannot be found by cutting the name."

	self assert: (self locale: 'es-MX') parentNames equals: #( 'es-MX' 'es-419' 'es' 'root' ).
	self assert: (self locale: 'en-GB') parentNames equals: #( 'en-GB' 'en-001' 'en' 'root' ).
	self assert: (self locale: 'zh-Hant-MO') parentNames equals: #( 'zh-Hant-MO' 'zh-Hant-HK' 'zh-Hant' 'root' ).
	self assert: (self locale: 'nb') parentNames equals: #( 'nb' 'no' 'root' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testPrivateUse [
	"What follows `x` belongs to a program, also when it looks like an extension."

	self assert: ((MFLocaleId from: 'en-x-u-ca-hebrew') keywordAt: 'ca') isNil.
	self assert: ((MFLocaleId from: 'en-u-ca-hebrew-x-u-rg-frzzzz') keywordAt: 'ca') equals: 'hebrew'.
	self assert: ((MFLocaleId from: 'en-u-ca-hebrew-x-u-rg-frzzzz') keywordAt: 'rg') isNil
]

{ #category : 'tests' }
MFLocaleTreeTest >> testRegionOfTheLanguageItself [

	self assertBestNames: #( 'en-US' 'en' 'fr-FR' 'fr' 'de-DE' 'de' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testRegionWithoutData [

	self assertBestNames: #( 'es-AQ' 'es' 'pt-FR' 'pt-PT' 'de-US' 'de' )
]

{ #category : 'tests' }
MFLocaleTreeTest >> testUnknownLanguageOrScript [

	self assertBestNames: #( 'tlh' 'root' 'en-Cyrl' 'root' '' 'root' 'root' 'root' )
]
