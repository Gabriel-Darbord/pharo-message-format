"
I am one line of a data file: a JSON object, compressed. `read` answers its value. I do not keep the value: who asks me does.
"
Class {
	#name : 'MFDataSection',
	#superclass : 'Object',
	#instVars : [
		'bytes'
	],
	#category : 'MessageFormat-Locales-Data',
	#package : 'MessageFormat-Locales',
	#tag : 'Data'
}

{ #category : 'instance creation' }
MFDataSection class >> text: aString [

	^ self new
		  text: aString;
		  yourself
]

{ #category : 'accessing' }
MFDataSection >> read [
	"The value of the only key of the line."

	^ (STONJSON fromString: self text) values first
]

{ #category : 'accessing' }
MFDataSection >> sizeInBytes [

	^ bytes size
]

{ #category : 'accessing' }
MFDataSection >> text [

	^ (GZipReadStream on: bytes) upToEnd asByteArray utf8Decoded
]

{ #category : 'accessing' }
MFDataSection >> text: aString [
	"Keep the text compressed: the data of a language takes about a third of the place."

	| stream |
	stream := GZipWriteStream on: ByteArray new.
	stream
		nextPutAll: aString utf8Encoded;
		close.
	bytes := stream encodedStream contents asByteArray
]
