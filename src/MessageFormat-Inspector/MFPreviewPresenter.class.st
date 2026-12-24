"
I am the pane `Languages` of a message in the inspector: a MFPreview, with fields for the values and the names of the languages.
"
Class {
	#name : 'MFPreviewPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'preview',
		'valuesInput',
		'languagesInput',
		'table',
		'status'
	],
	#category : 'MessageFormat-Inspector-Panes',
	#package : 'MessageFormat-Inspector',
	#tag : 'Panes'
}

{ #category : 'layout' }
MFPreviewPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (self rowTitled: 'Values' with: valuesInput) expand: false;
		  add: (self rowTitled: 'Languages' with: languagesInput) expand: false;
		  add: status expand: false;
		  add: table;
		  yourself
]

{ #category : 'initialization' }
MFPreviewPresenter >> initializePresenters [

	valuesInput := self newTextInput.
	languagesInput := self newTextInput.
	status := self newLabel.
	table := self newTable
		         addColumn: ((SpStringTableColumn title: 'Language' evaluated: [ :row | row language ]) width: 80; yourself);
		         addColumn: (SpStringTableColumn title: 'Text' evaluated: [ :row | row text ]);
		         addColumn: (SpStringTableColumn title: 'Errors' evaluated: [ :row | row errorText ]);
		         yourself.
	valuesInput whenTextChangedDo: [ :text |
			preview valuesText: text.
			self showRows ].
	languagesInput whenTextChangedDo: [ :text |
			preview languagesText: text.
			self showRows ].
	preview ifNotNil: [ self showPreview ]
]

{ #category : 'accessing' }
MFPreviewPresenter >> languagesInput [

	^ languagesInput
]

{ #category : 'accessing' }
MFPreviewPresenter >> preview: aPreview [

	preview := aPreview.
	self showPreview
]

{ #category : 'layout' }
MFPreviewPresenter >> rowTitled: aString with: aPresenter [

	^ SpBoxLayout newLeftToRight
		  spacing: 4;
		  add: aString width: 80;
		  add: aPresenter;
		  yourself
]

{ #category : 'initialization' }
MFPreviewPresenter >> setModelBeforeInitialization: aPreview [

	preview := aPreview
]

{ #category : 'updating' }
MFPreviewPresenter >> showPreview [

	valuesInput text: preview valuesText.
	languagesInput text: preview languagesText.
	self showRows
]

{ #category : 'updating' }
MFPreviewPresenter >> showRows [

	status label: preview problem.
	table items: preview rows
]

{ #category : 'accessing' }
MFPreviewPresenter >> status [

	^ status
]

{ #category : 'accessing' }
MFPreviewPresenter >> table [

	^ table
]

{ #category : 'accessing' }
MFPreviewPresenter >> valuesInput [

	^ valuesInput
]
