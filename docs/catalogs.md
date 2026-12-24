# Catalogs

A program keeps its messages in files, one for each language. The directory
[examples/messages](../examples/messages) is such a set of catalogs.

## The files

A file has the name of its language, such as `en.json`, `fr.json` or
`pt-BR.json`, and is JSON:

```json
{
  "mail": {
    "title": "Mail",
    "@new": "Below the title of the window",
    "new": [
      ".input {$count :number}",
      ".match $count",
      "one {{You have {$count} new message.}}",
      "*   {{You have {$count} new messages.}}"
    ]
  }
}
```

- The keys can be in groups. A dot joins the names: `mail.title`, `mail.new`.
- A long message can be an array of lines.
- A key that starts with `@` is a note for the translator, and the library skips
  it.
- A file with an error signals `MFCatalogError`, which names the file. A key that
  stands twice in one group is an error too, and so is text after the last brace.

## Use them

```smalltalk
translations := MFTranslations on: 'messages' asFileReference sourceLanguage: 'en'.
translations loadLanguages.

french := translations language: 'fr'.
french format: 'mail.new' with: { 'count' -> 3 }.

mailbox := OrderedCollection new.
french format: 'mail.new' with: mailbox reading: { 'count' -> #size }
```

`loadLanguages` loads the data of CLDR for the languages of the files. The
source language is the one that the developer writes first.

A program without files gives the messages itself:

```smalltalk
translations := MFTranslations sourceLanguage: 'en'.
translations
	language: 'en' messages: { 'files' -> '{$n :integer} files' } asDictionary;
	language: 'fr' messages: { 'files' -> '{$n :integer} fichiers' } asDictionary.
(translations language: 'fr') format: 'files' with: { 'n' -> 1200 }.
">>> '1 200 fichiers'"
```

`functions:`, `timeZone:` and `isolatesDirections:` of `MFTranslations` are for
all messages. A `MFTranslator` can have another time zone, for a user who is
somewhere else.

## A message that is missing

The program looks for a key in the language, then in its parents as CLDR says,
and then in the source language. For `es-MX` these are `es-MX`, `es-419`, `es`
and `en`. So `es-MX.json` can hold only what is different from `es.json`.

A text of a parent has the numbers and dates of the language that was asked for.
A text of the source language has its own.

A translation with a syntax error counts as missing. `onError:` of the
translator gives the error to a block. A key that no language has signals
`MFMissingMessage`.

## Check the translations

`check` compares each catalog with the source language:

```smalltalk
translations := MFTranslations sourceLanguage: 'en'.
translations
	language: 'en' messages: { 'hello' -> 'Hello {$name}!' } asDictionary;
	language: 'fr' messages: { 'hello' -> 'Bonjour {$nom} !' } asDictionary.
translations check collect: [ :each | each printString ] as: Array.
">>> #( 'fr hello unknown-variable: The source language has no variable nom in this message' 'fr hello missing-variable: The source language uses the variable name' )"
```

| Kind | What is wrong |
| --- | --- |
| `missing-message` | The source language has the key, and this language does not |
| `broken-message` | The message has an error. The problem shows the place |
| `unknown-variable` | The message reads a value that the source language does not read |
| `missing-variable` | The source language writes a value in its text, and this message does not read it |
| `unknown-function` | There is no such function |
| `unknown-markup`, `missing-markup` | The markup, such as `{#link}`, is not the same |
| `extra-message` | A hint: the source language does not have the key |
| `missing-plural` | A hint: the language has another plural form for some numbers, as the options of the message write them, and the message has no variant for it |
| `unused-plural` | A hint: the language does not have this plural form |

A value that only chooses a variant, such as the gender of a person, may be
missing: another language may not need it.

A test of your program can say that nothing is wrong:

```smalltalk
translations := MFTranslations on: 'messages' asFileReference sourceLanguage: 'en'.
translations loadLanguages.
self assertEmpty: (translations check reject: [ :each | each isHint ])
```

Inspect a `MFTranslations` to read all messages in all languages, and all
problems.
