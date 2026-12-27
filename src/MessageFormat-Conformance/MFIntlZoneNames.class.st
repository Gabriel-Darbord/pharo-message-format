"
I write a time zone as ICU does with the habit `oldZones` of MFIntlLocale. A zone takes most of its names from a group, a metazone of CLDR. For ICU the groups start in 1970, so before I write the distance from UTC in their place. A name that the zone has for itself, such as the one of UTC, stays.
"
Class {
	#name : 'MFIntlZoneNames',
	#superclass : 'MFZoneNames',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFIntlZoneNames >> groupOf: aZoneName at: utcSeconds [

	utcSeconds < 0 ifTrue: [ ^ nil ].
	^ super groupOf: aZoneName at: utcSeconds
]
