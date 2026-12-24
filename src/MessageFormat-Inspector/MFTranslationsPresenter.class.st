"
I am the pane `Messages` of a MFTranslations in the inspector: a list of the keys, and the message of the chosen key in each language.
"
Class {
	#name : 'MFTranslationsPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'translations',
		'keys',
		'previewPresenter'
	],
	#category : 'MessageFormat-Inspector-Panes',
	#package : 'MessageFormat-Inspector',
	#tag : 'Panes'
}

{ #category : 'layout' }
MFTranslationsPresenter >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 0.3;
		  add: keys;
		  add: previewPresenter;
		  yourself
]

{ #category : 'initialization' }
MFTranslationsPresenter >> initializePresenters [

	keys := self newList.
	previewPresenter := self instantiate: MFPreviewPresenter.
	keys
		items: translations sourceCatalog keys;
		whenSelectedItemChangedDo: [ :key | key ifNotNil: [ previewPresenter preview: (MFPreview on: translations key: key) ] ].
	keys items ifNotEmpty: [ keys selectIndex: 1 ]
]

{ #category : 'accessing' }
MFTranslationsPresenter >> keys [

	^ keys
]

{ #category : 'accessing' }
MFTranslationsPresenter >> previewPresenter [

	^ previewPresenter
]

{ #category : 'initialization' }
MFTranslationsPresenter >> setModelBeforeInitialization: aTranslations [

	translations := aTranslations
]
