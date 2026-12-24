Class {
	#name : 'MFTimeZoneTest',
	#superclass : 'MFDateTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'asserting' }
MFTimeZoneTest >> assert: aZone at: aString is: hours [

	self assert: (aZone offsetAt: (self secondsOf: aString)) / 3600 equals: hours
]

{ #category : 'asserting' }
MFTimeZoneTest >> assert: aChange dayIn: aYear equals: aString [

	self assert: (aChange dayIn: aYear) * 86400 equals: (self secondsOf: aString)
]

{ #category : 'private' }
MFTimeZoneTest >> secondsOf: aString [

	^ (MFMoment readFrom: aString) utcSeconds
]

{ #category : 'tests' }
MFTimeZoneTest >> testBrokenFile [

	self should: [ MFTimeZone named: 'broken' ] raise: MFError
]

{ #category : 'tests' }
MFTimeZoneTest >> testChangesOfTheFile [
	"A zone that went from 1:00 to 3:00 in 1980, had daylight saving time in 1981, and has no rule after that."

	| zone |
	zone := (MFTimeZoneFileReader on: (MFTimeZoneFileWriter new
			          offset: 3600 isDaylight: false;
			          offset: 10800 isDaylight: false;
			          offset: 14400 isDaylight: true;
			          at: (self secondsOf: '1910-01-01') use: 0;
			          at: (self secondsOf: '1980-01-01') use: 1;
			          at: (self secondsOf: '1981-04-01') use: 2;
			          at: (self secondsOf: '1981-10-01') use: 1;
			          bytes) readStream) readZoneNamed: 'Test/Zone'.
	self assert: zone name equals: 'Test/Zone'.
	self assert: zone at: '1900-01-01' is: 1.
	self assert: zone at: '1979-12-31T23:59:59Z' is: 1.
	self assert: zone at: '1980-01-01' is: 3.
	self assert: zone at: '1981-07-01' is: 4.
	self assert: zone at: '2026-07-01' is: 3.
	self assert: (zone isDaylightAt: (self secondsOf: '1981-07-01')).
	self deny: (zone isDaylightAt: (self secondsOf: '1980-07-01'))
]

{ #category : 'tests' }
MFTimeZoneTest >> testDaylightTimeThatIsShorter [
	"Ireland writes its winter time as the special one."

	| rule |
	rule := MFTimeZoneRule from: 'IST-1GMT0,M10.5.0,M3.5.0/1'.
	self assert: (rule isDaylightAt: (self secondsOf: '2026-07-01T00:00:00Z')).
	self deny: (rule isDaylightAt: (self secondsOf: '2026-01-01T00:00:00Z')).
	self assert: (rule offsetAt: (self secondsOf: '2026-01-01T00:00:00Z')) equals: 0
]

{ #category : 'tests' }
MFTimeZoneTest >> testFixedZones [

	self assert: (MFTimeZone named: '+05:30') identifier equals: '+05:30'.
	self assert: (MFTimeZone named: '-00:30') identifier equals: '-00:30'.
	self assert: (MFTimeZone named: 'UTC') identifier equals: 'UTC'.
	self assert: (MFTimeZone named: '+00:00') name equals: 'Etc/UTC'.
	self assert: ((MFTimeZone named: '-03:30') offsetAt: 0) equals: -12600
]

{ #category : 'tests' }
MFTimeZoneTest >> testLimitOfFixedZones [
	"No clock is more than 14 hours away from UTC, and an hour has 60 minutes."

	self assert: ((MFTimeZone named: '+14:00') offsetAt: 0) equals: 50400.
	self assert: ((MFTimeZone named: '-14:00') offsetAt: 0) equals: -50400.
	self assert: 14 hours asMessageTimeZone identifier equals: '+14:00'.
	#( '+14:01' '-14:01' '+99:99' '+05:60' '+24:00' ) do: [ :each | self should: [ MFTimeZone named: each ] raise: MFMissingData ].
	{
		(14 hours + 1 second).
		100 hours.
		100 hours negated } do: [ :each | self should: [ each asMessageTimeZone ] raise: MFMissingData ]
]

{ #category : 'tests' }
MFTimeZoneTest >> testNoFiles [

	self should: [ (MFTimeZoneFiles on: nil) zoneNamed: 'Europe/Paris' ] raise: MFMissingData
]

{ #category : 'tests' }
MFTimeZoneTest >> testObjectsOfTheProgram [

	self assert: '+02:00' asMessageTimeZone identifier equals: '+02:00'.
	self assert: 90 minutes asMessageTimeZone identifier equals: '+01:30'.
	self assert: 'Asia/Tokyo' asMessageTimeZone name equals: 'Asia/Tokyo'.
	self assert: MFTimeZone utc asMessageTimeZone identifier equals: 'UTC'
]

{ #category : 'tests' }
MFTimeZoneTest >> testOldImageFindsTheFilesAgain [

	MFTimeZoneFiles reset.
	self assert: MFTimeZoneFiles default directory equals: MFTimeZoneFiles systemDirectory
]

{ #category : 'tests' }
MFTimeZoneTest >> testRuleNorthOfTheEquator [

	| paris |
	paris := MFTimeZone named: 'Europe/Paris'.
	self assert: paris at: '2026-03-29T00:59:59Z' is: 1.
	self assert: paris at: '2026-03-29T01:00:00Z' is: 2.
	self assert: paris at: '2026-10-25T00:59:59Z' is: 2.
	self assert: paris at: '2026-10-25T01:00:00Z' is: 1.
	self assert: (paris isDaylightAt: (self secondsOf: '2060-07-01T00:00:00Z')).
	self deny: (paris isDaylightAt: (self secondsOf: '2060-01-01T00:00:00Z'))
]

{ #category : 'tests' }
MFTimeZoneTest >> testRuleSouthOfTheEquator [

	| sydney |
	sydney := MFTimeZone named: 'Australia/Sydney'.
	self assert: sydney at: '2026-01-01T00:00:00Z' is: 11.
	self assert: sydney at: '2026-07-01T00:00:00Z' is: 10.
	self assert: sydney at: '2026-10-03T15:59:59Z' is: 10.
	self assert: sydney at: '2026-10-03T16:00:00Z' is: 11
]

{ #category : 'tests' }
MFTimeZoneTest >> testRuleWithDaysOfTheYear [
	"`J60` is always March 1, and `59` counts from 0 and with the leap day."

	| rule |
	rule := MFTimeZoneRule from: '<+01>-1<+02>,J60/0,59/24'.
	self assert: (rule offsetAt: (self secondsOf: '2028-02-29T22:59:59Z')) equals: 3600.
	self assert: (MFYearlyChange from: 'J60') dayIn: 2028 equals: '2028-03-01'.
	self assert: (MFYearlyChange from: 'J60') dayIn: 2027 equals: '2027-03-01'.
	self assert: (MFYearlyChange from: '59') dayIn: 2028 equals: '2028-02-29'.
	self assert: (MFYearlyChange from: '59') dayIn: 2027 equals: '2027-03-01'.
	self assert: (MFYearlyChange from: 'M2.5.0') dayIn: 2026 equals: '2026-02-22'.
	self assert: (MFYearlyChange from: 'M3.1.0') dayIn: 2026 equals: '2026-03-01'
]

{ #category : 'tests' }
MFTimeZoneTest >> testUnknownNames [
	"A name comes from a translation, so it must never reach a file outside of the directory."

	#( 'Europe/Nowhere' 'Europe' '../zoneinfo/Europe/Paris' '/etc/passwd' 'Europe/../Asia/Tokyo' '' '5:30' '+5:30' 'Europe/Paris ' )
		do: [ :each | self should: [ MFTimeZone named: each ] raise: MFMissingData ]
]
