"
I compute where the sun and the moon stand, and when there is a new moon or a winter solstice. The calendars of China and Korea need it.

A time is the number of milliseconds since 1970 in UTC, and an angle is in radians.

```
(DateAndTime fromUnixTime: (MFAstronomer new newMoonAfter: 0) // 1000) asUTC printString
"">>> '1970-01-07T20:41:49+00:00'""
```

I am a translation of the class CalendarAstronomer of ICU 78.3 (icu4c/source/i18n/astro.cpp, Copyright 1996-2012 IBM and others, Unicode Licence, see `licenses/`). Its method is the one of Peter Duffett-Smith, *Practical Astronomy with your Calculator*. A new moon is right within some minutes. I keep each step of ICU, so that the calendars agree with it.
"
Class {
	#name : 'MFAstronomer',
	#superclass : 'Object',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'private' }
MFAstronomer >> daysAt: aTime [
	"The days since the start of 1990, for which the orbits are known."

	^ aTime + 210866760000000.0 / 86400000 - 2447891.5
]

{ #category : 'positions' }
MFAstronomer >> moonAgeAt: aTime [
	"The angle between the moon and the sun. It is 0 at the new moon. See page 142 of the book of Duffett-Smith."

	| days sun sunAnomaly longitude anomaly evection yearly node |
	days := self daysAt: aTime.
	sunAnomaly := self sunAnomalyAt: aTime.
	sun := self sunLongitudeAt: aTime.
	longitude := self positive: 13.1763966 degreesToRadians * days + 318.351648 degreesToRadians.
	anomaly := self positive: longitude - (0.1114041 degreesToRadians * days) - 36.340410 degreesToRadians.
	evection := 1.2739 degreesToRadians * (2 * (longitude - sun) - anomaly) sin.
	yearly := 0.1858 degreesToRadians * sunAnomaly sin.
	anomaly := anomaly + evection - yearly - (0.37 degreesToRadians * sunAnomaly sin).
	longitude := longitude + evection + (6.2886 degreesToRadians * anomaly sin) - yearly
	             + (0.2140 degreesToRadians * (2 * anomaly) sin).
	longitude := longitude + (0.6583 degreesToRadians * (2 * (longitude - sun)) sin).
	node := (self positive: 318.510107 degreesToRadians - (0.0529539 degreesToRadians * days))
	        - (0.16 degreesToRadians * sunAnomaly sin).
	^ self positive: ((longitude - node) sin * 5.145366 degreesToRadians cos arcTan: (longitude - node) cos) + node - sun
]

{ #category : 'searching' }
MFAstronomer >> newMoonAfter: aTime [

	^ self
		  timeOf: 0
		  in: [ :time | self moonAgeAt: time ]
		  period: self synodicMonth
		  from: aTime
		  isNext: true
]

{ #category : 'searching' }
MFAstronomer >> newMoonBefore: aTime [

	^ self
		  timeOf: 0
		  in: [ :time | self moonAgeAt: time ]
		  period: self synodicMonth
		  from: aTime
		  isNext: false
]

{ #category : 'private' }
MFAstronomer >> positive: anAngle [
	"The same angle between 0 and a full turn."

	^ anAngle - (Float twoPi * (anAngle / Float twoPi) floor)
]

{ #category : 'private' }
MFAstronomer >> signed: anAngle [
	"The same angle between minus and plus half a turn."

	^ (self positive: anAngle + Float pi) - Float pi
]

{ #category : 'positions' }
MFAstronomer >> sunAnomalyAt: aTime [
	"How far the sun would be from its nearest point to us, if it moved evenly."

	^ self positive: (self positive: Float twoPi / self tropicalYear * (self daysAt: aTime)) + 279.403303 degreesToRadians
		  - 282.768422 degreesToRadians
]

{ #category : 'positions' }
MFAstronomer >> sunLongitudeAt: aTime [
	"Where the sun stands on its way through the year, 0 in spring. See page 86 of the book of Duffett-Smith."

	^ self positive: (self trueAnomaly: (self sunAnomalyAt: aTime) eccentricity: 0.016713) + 282.768422 degreesToRadians
]

{ #category : 'constants' }
MFAstronomer >> synodicMonth [
	"The days from one new moon to the next."

	^ 29.530588853
]

{ #category : 'searching' }
MFAstronomer >> timeOf: anAngle in: aBlock period: days from: aTime isNext: aBoolean [
	"The next time, or the last one before aTime, at which aBlock answers the angle. The first step is a guess with the mean speed. Each other step corrects it with the speed that was seen. Near the wanted time the steps can become longer instead of shorter: then I start again an eighth of the period further."

	| time step lastStep lastAngle angle turn |
	lastAngle := aBlock value: aTime.
	turn := (self positive: anAngle - lastAngle) - (aBoolean
		         ifTrue: [ 0 ]
		         ifFalse: [ Float twoPi ]).
	step := turn * (days * 86400000) / Float twoPi.
	time := aTime + step ceiling.
	[
		lastStep := step.
		angle := aBlock value: time.
		turn := self signed: angle - lastAngle.
		turn = 0 ifTrue: [ ^ time ].
		step := (self signed: anAngle - angle) * (step / turn) abs.
		step abs > lastStep abs ifTrue: [
				| shift |
				shift := (days * 86400000 / 8) ceiling.
				^ self
					  timeOf: anAngle
					  in: aBlock
					  period: days
					  from: (aBoolean
							   ifTrue: [ aTime + shift ]
							   ifFalse: [ aTime - shift ])
					  isNext: aBoolean ].
		lastAngle := angle.
		time := time + step ceiling.
		step abs > 60000 ] whileTrue.
	^ time
]

{ #category : 'constants' }
MFAstronomer >> tropicalYear [
	"The days from one spring to the next."

	^ 365.242191
]

{ #category : 'positions' }
MFAstronomer >> trueAnomaly: anAngle eccentricity: aNumber [
	"The angle of an orbit that is not a circle. The equation of Kepler has no direct solution, so I come nearer step by step."

	| result difference |
	result := anAngle.
	[
		difference := result - (aNumber * result sin) - anAngle.
		result := result - (difference / (1 - (aNumber * result cos))).
		difference abs > 1.0e-5 ] whileTrue.
	^ 2 * ((result / 2) tan * (1 + aNumber / (1 - aNumber)) sqrt) arcTan
]

{ #category : 'searching' }
MFAstronomer >> winterSolsticeAfter: aTime [

	^ self
		  timeOf: 270 degreesToRadians
		  in: [ :time | self sunLongitudeAt: time ]
		  period: self tropicalYear
		  from: aTime
		  isNext: true
]
