Extension { #name : 'MessageFormat' }

{ #category : '*MessageFormat-Inspector' }
MessageFormat >> inspectLanguages: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Languages'>
	^ aBuilder instantiate: MFPreviewPresenter on: (MFPreview on: self)
]
