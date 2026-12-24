# Ten messages in six languages

`MFSample` writes this page. Do not change it by hand.

The messages are in [examples/messages](../examples/messages), and the values in [examples/values.json](../examples/values.json). The author of the library wrote the translations, and no native speaker has read them.

- "This library" has the data of CLDR 49.1.
- "messageformat" is the npm package [messageformat](https://www.npmjs.com/package/messageformat) 4.1.0, which writes numbers and dates with `Intl`.
- "Intl" is what `Intl` of Node 26.0.0 writes for the values alone, with ICU 78.3.

The texts also have marks of the writing direction around values. The page leaves them out, because one cannot see them. `MFSampleTest` compares the texts with these marks, and explains the only two differences, both in `meeting.start`:

- English: CLDR writes a narrow space (U+202F) between the time and PM. Node replaces it with a plain space.
- Hindi: this library writes the part of the day, शाम, and Node writes "pm". CLDR gives two answers for the hours of a language: the preferred one, and a list of the allowed ones, the best first. The standard asks for the first of the list, and `Intl` uses the preferred one.

To make the page again:

```bash
npm ci --prefix checks
node checks/sample.mjs > test-data/sample.json
```

Then evaluate in an image that has the tests:

```smalltalk
sample := MFSample in: 'pharo-message-format' asFileReference.
sample translations loadLanguages.
sample writePage
```

## en

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | 1 file was deleted. | 1 file was deleted. | 1 |
| `files.deleted` | 2 | 2 files were deleted. | 2 files were deleted. | 2 |
| `files.deleted` | 5 | 5 files were deleted. | 5 files were deleted. | 5 |
| `files.deleted` | 1000000 | 1,000,000 files were deleted. | 1,000,000 files were deleted. | 1,000,000 |
| `mail.new` | 0 | You have no new messages. | You have no new messages. | 0 |
| `mail.new` | 1200 | You have 1,200 new messages. | You have 1,200 new messages. | 1,200 |
| `race.rank` | 1 | You finished 1st. | You finished 1st. | 1 |
| `race.rank` | 23 | You finished 23rd. | You finished 23rd. | 23 |
| `report.average` | 1234567.891 | Average: 1,234,567.891 | Average: 1,234,567.891 | 1,234,567.891 |
| `cart.total` | 1234.5, EUR | Total: €1,234.50 | Total: €1,234.50 | €1,234.50 |
| `cart.total` | 5000, JPY | Total: ¥5,000 | Total: ¥5,000 | ¥5,000 |
| `sale.off` | 0.25 | 25% off | 25% off | 25% |
| `run.distance` | 42.195 | You ran 42.195 kilometers. | You ran 42.195 kilometers. | 42.195 kilometers |
| `meeting.start` | 2026-12-24T17:30:00Z | The meeting starts on Thursday, December 24 at 6:30 PM. | The meeting starts on Thursday, December 24 at 6:30 PM. | Thursday, December 24 · 6:30 PM |
| `photo.added` | Zoé, female | Zoé added your photo to her album. | Zoé added your photo to her album. |  |
| `photo.added` | ليلى, other | ليلى added your photo to their album. | ليلى added your photo to their album. |  |
| `post.likes` | Ada, 0 | Nobody likes this yet. | Nobody likes this yet. |  |
| `post.likes` | Ada, 2 | Ada and 1 other person like this. | Ada and 1 other person like this. |  |
| `post.likes` | Ada, 1235 | Ada and 1,234 other people like this. | Ada and 1,234 other people like this. | 1,234 |

## fr

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | 1 fichier a été supprimé. | 1 fichier a été supprimé. | 1 |
| `files.deleted` | 2 | 2 fichiers ont été supprimés. | 2 fichiers ont été supprimés. | 2 |
| `files.deleted` | 5 | 5 fichiers ont été supprimés. | 5 fichiers ont été supprimés. | 5 |
| `files.deleted` | 1000000 | 1 000 000 de fichiers ont été supprimés. | 1 000 000 de fichiers ont été supprimés. | 1 000 000 |
| `mail.new` | 0 | Vous n’avez pas de nouveau message. | Vous n’avez pas de nouveau message. | 0 |
| `mail.new` | 1200 | Vous avez 1 200 nouveaux messages. | Vous avez 1 200 nouveaux messages. | 1 200 |
| `race.rank` | 1 | Vous êtes 1er. | Vous êtes 1er. | 1 |
| `race.rank` | 23 | Vous êtes 23e. | Vous êtes 23e. | 23 |
| `report.average` | 1234567.891 | Moyenne : 1 234 567,891 | Moyenne : 1 234 567,891 | 1 234 567,891 |
| `cart.total` | 1234.5, EUR | Total : 1 234,50 € | Total : 1 234,50 € | 1 234,50 € |
| `cart.total` | 5000, JPY | Total : 5 000 JPY | Total : 5 000 JPY | 5 000 JPY |
| `sale.off` | 0.25 | 25 % de réduction | 25 % de réduction | 25 % |
| `run.distance` | 42.195 | Vous avez couru 42,195 kilomètres. | Vous avez couru 42,195 kilomètres. | 42,195 kilomètres |
| `meeting.start` | 2026-12-24T17:30:00Z | La réunion commence le jeudi 24 décembre à 18:30. | La réunion commence le jeudi 24 décembre à 18:30. | jeudi 24 décembre · 18:30 |
| `photo.added` | Zoé, female | Zoé a ajouté votre photo à son album. | Zoé a ajouté votre photo à son album. |  |
| `photo.added` | ليلى, other | ليلى a ajouté votre photo à son album. | ليلى a ajouté votre photo à son album. |  |
| `post.likes` | Ada, 0 | Personne n’aime ça pour l’instant. | Personne n’aime ça pour l’instant. |  |
| `post.likes` | Ada, 2 | Ada et 1 autre personne aiment ça. | Ada et 1 autre personne aiment ça. |  |
| `post.likes` | Ada, 1235 | Ada et 1 234 autres personnes aiment ça. | Ada et 1 234 autres personnes aiment ça. | 1 234 |

## ar

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | حُذف ملف واحد. | حُذف ملف واحد. | 1 |
| `files.deleted` | 2 | حُذف ملفان. | حُذف ملفان. | 2 |
| `files.deleted` | 5 | حُذفت 5 ملفات. | حُذفت 5 ملفات. | 5 |
| `files.deleted` | 1000000 | حُذف 1,000,000 ملف. | حُذف 1,000,000 ملف. | 1,000,000 |
| `mail.new` | 0 | ليست لديك رسائل جديدة. | ليست لديك رسائل جديدة. | 0 |
| `mail.new` | 1200 | لديك 1,200 رسالة جديدة. | لديك 1,200 رسالة جديدة. | 1,200 |
| `race.rank` | 1 | وصلت في المركز 1. | وصلت في المركز 1. | 1 |
| `race.rank` | 23 | وصلت في المركز 23. | وصلت في المركز 23. | 23 |
| `report.average` | 1234567.891 | المتوسط: 1,234,567.891 | المتوسط: 1,234,567.891 | 1,234,567.891 |
| `cart.total` | 1234.5, EUR | المجموع: 1,234.50 € | المجموع: 1,234.50 € | 1,234.50 € |
| `cart.total` | 5000, JPY | المجموع: 5,000 JP¥ | المجموع: 5,000 JP¥ | 5,000 JP¥ |
| `sale.off` | 0.25 | خصم 25% | خصم 25% | 25% |
| `run.distance` | 42.195 | ركضت 42.195 كيلومتر. | ركضت 42.195 كيلومتر. | 42.195 كيلومتر |
| `meeting.start` | 2026-12-24T17:30:00Z | يبدأ الاجتماع يوم الخميس، 24 ديسمبر الساعة 6:30 م. | يبدأ الاجتماع يوم الخميس، 24 ديسمبر الساعة 6:30 م. | الخميس، 24 ديسمبر · 6:30 م |
| `photo.added` | Zoé, female | أضافت Zoé صورتك إلى ألبومها. | أضافت Zoé صورتك إلى ألبومها. |  |
| `photo.added` | ليلى, other | أضاف ليلى صورتك إلى ألبومه. | أضاف ليلى صورتك إلى ألبومه. |  |
| `post.likes` | Ada, 0 | لا أحد معجب بهذا بعد. | لا أحد معجب بهذا بعد. |  |
| `post.likes` | Ada, 2 | Ada وشخص آخر معجبان بهذا. | Ada وشخص آخر معجبان بهذا. |  |
| `post.likes` | Ada, 1235 | Ada و1,234 شخصًا آخر معجبون بهذا. | Ada و1,234 شخصًا آخر معجبون بهذا. | 1,234 |

## hi

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | 1 फ़ाइल हटाई गई। | 1 फ़ाइल हटाई गई। | 1 |
| `files.deleted` | 2 | 2 फ़ाइलें हटाई गईं। | 2 फ़ाइलें हटाई गईं। | 2 |
| `files.deleted` | 5 | 5 फ़ाइलें हटाई गईं। | 5 फ़ाइलें हटाई गईं। | 5 |
| `files.deleted` | 1000000 | 10,00,000 फ़ाइलें हटाई गईं। | 10,00,000 फ़ाइलें हटाई गईं। | 10,00,000 |
| `mail.new` | 0 | आपके लिए कोई नया संदेश नहीं है। | आपके लिए कोई नया संदेश नहीं है। | 0 |
| `mail.new` | 1200 | आपके लिए 1,200 नए संदेश हैं। | आपके लिए 1,200 नए संदेश हैं। | 1,200 |
| `race.rank` | 1 | आपको 1ला स्थान मिला। | आपको 1ला स्थान मिला। | 1 |
| `race.rank` | 23 | आपको 23वाँ स्थान मिला। | आपको 23वाँ स्थान मिला। | 23 |
| `report.average` | 1234567.891 | औसत: 12,34,567.891 | औसत: 12,34,567.891 | 12,34,567.891 |
| `cart.total` | 1234.5, EUR | कुल: €1,234.50 | कुल: €1,234.50 | €1,234.50 |
| `cart.total` | 5000, JPY | कुल: JP¥5,000 | कुल: JP¥5,000 | JP¥5,000 |
| `sale.off` | 0.25 | 25% की छूट | 25% की छूट | 25% |
| `run.distance` | 42.195 | आपने 42.195 किलोमीटर दौड़ लगाई। | आपने 42.195 किलोमीटर दौड़ लगाई। | 42.195 किलोमीटर |
| `meeting.start` | 2026-12-24T17:30:00Z | बैठक गुरुवार, 24 दिसंबर को शाम 6:30 पर शुरू होगी। | बैठक गुरुवार, 24 दिसंबर को 6:30 pm पर शुरू होगी। | गुरुवार, 24 दिसंबर · 6:30 pm |
| `photo.added` | Zoé, female | Zoé ने आपकी तस्वीर अपने एल्बम में जोड़ी। | Zoé ने आपकी तस्वीर अपने एल्बम में जोड़ी। |  |
| `photo.added` | ليلى, other | ليلى ने आपकी तस्वीर अपने एल्बम में जोड़ी। | ليلى ने आपकी तस्वीर अपने एल्बम में जोड़ी। |  |
| `post.likes` | Ada, 0 | अभी तक किसी को यह पसंद नहीं है। | अभी तक किसी को यह पसंद नहीं है। |  |
| `post.likes` | Ada, 2 | Ada और 1 अन्य व्यक्ति को यह पसंद है। | Ada और 1 अन्य व्यक्ति को यह पसंद है। |  |
| `post.likes` | Ada, 1235 | Ada और 1,234 अन्य लोगों को यह पसंद है। | Ada और 1,234 अन्य लोगों को यह पसंद है। | 1,234 |

## pl

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | Usunięto 1 plik. | Usunięto 1 plik. | 1 |
| `files.deleted` | 2 | Usunięto 2 pliki. | Usunięto 2 pliki. | 2 |
| `files.deleted` | 5 | Usunięto 5 plików. | Usunięto 5 plików. | 5 |
| `files.deleted` | 1000000 | Usunięto 1 000 000 plików. | Usunięto 1 000 000 plików. | 1 000 000 |
| `mail.new` | 0 | Nie masz nowych wiadomości. | Nie masz nowych wiadomości. | 0 |
| `mail.new` | 1200 | Masz 1200 nowych wiadomości. | Masz 1200 nowych wiadomości. | 1200 |
| `race.rank` | 1 | Masz 1. miejsce. | Masz 1. miejsce. | 1 |
| `race.rank` | 23 | Masz 23. miejsce. | Masz 23. miejsce. | 23 |
| `report.average` | 1234567.891 | Średnia: 1 234 567,891 | Średnia: 1 234 567,891 | 1 234 567,891 |
| `cart.total` | 1234.5, EUR | Razem: 1234,50 € | Razem: 1234,50 € | 1234,50 € |
| `cart.total` | 5000, JPY | Razem: 5000 JPY | Razem: 5000 JPY | 5000 JPY |
| `sale.off` | 0.25 | Rabat 25% | Rabat 25% | 25% |
| `run.distance` | 42.195 | Twój bieg: 42,195 kilometra. | Twój bieg: 42,195 kilometra. | 42,195 kilometra |
| `meeting.start` | 2026-12-24T17:30:00Z | Spotkanie: czwartek, 24 grudnia, godz. 18:30. | Spotkanie: czwartek, 24 grudnia, godz. 18:30. | czwartek, 24 grudnia · 18:30 |
| `photo.added` | Zoé, female | Zoé dodała Twoje zdjęcie do swojego albumu. | Zoé dodała Twoje zdjęcie do swojego albumu. |  |
| `photo.added` | ليلى, other | ليلى: Twoje zdjęcie jest teraz w albumie. | ليلى: Twoje zdjęcie jest teraz w albumie. |  |
| `post.likes` | Ada, 0 | Nikt jeszcze tego nie lubi. | Nikt jeszcze tego nie lubi. |  |
| `post.likes` | Ada, 2 | Ada i 1 inna osoba lubią to. | Ada i 1 inna osoba lubią to. |  |
| `post.likes` | Ada, 1235 | Ada i 1234 inne osoby lubią to. | Ada i 1234 inne osoby lubią to. | 1234 |

## ja

| Message | Values | This library | messageformat | Intl |
| --- | --- | --- | --- | --- |
| `files.deleted` | 1 | 1 個のファイルを削除しました。 | 1 個のファイルを削除しました。 | 1 |
| `files.deleted` | 2 | 2 個のファイルを削除しました。 | 2 個のファイルを削除しました。 | 2 |
| `files.deleted` | 5 | 5 個のファイルを削除しました。 | 5 個のファイルを削除しました。 | 5 |
| `files.deleted` | 1000000 | 1,000,000 個のファイルを削除しました。 | 1,000,000 個のファイルを削除しました。 | 1,000,000 |
| `mail.new` | 0 | 新しいメッセージはありません。 | 新しいメッセージはありません。 | 0 |
| `mail.new` | 1200 | 新しいメッセージが 1,200 件あります。 | 新しいメッセージが 1,200 件あります。 | 1,200 |
| `race.rank` | 1 | 1 位でした。 | 1 位でした。 | 1 |
| `race.rank` | 23 | 23 位でした。 | 23 位でした。 | 23 |
| `report.average` | 1234567.891 | 平均: 1,234,567.891 | 平均: 1,234,567.891 | 1,234,567.891 |
| `cart.total` | 1234.5, EUR | 合計: €1,234.50 | 合計: €1,234.50 | €1,234.50 |
| `cart.total` | 5000, JPY | 合計: ￥5,000 | 合計: ￥5,000 | ￥5,000 |
| `sale.off` | 0.25 | 25%オフ | 25%オフ | 25% |
| `run.distance` | 42.195 | 42.195 キロメートル走りました。 | 42.195 キロメートル走りました。 | 42.195 キロメートル |
| `meeting.start` | 2026-12-24T17:30:00Z | 会議は12月24日木曜日の18:30に始まります。 | 会議は12月24日木曜日の18:30に始まります。 | 12月24日木曜日 · 18:30 |
| `photo.added` | Zoé, female | Zoéさんがあなたの写真をアルバムに追加しました。 | Zoéさんがあなたの写真をアルバムに追加しました。 |  |
| `photo.added` | ليلى, other | ليلىさんがあなたの写真をアルバムに追加しました。 | ليلىさんがあなたの写真をアルバムに追加しました。 |  |
| `post.likes` | Ada, 0 | まだ「いいね！」はありません。 | まだ「いいね！」はありません。 |  |
| `post.likes` | Ada, 2 | Adaさんと他 1 人が「いいね！」しました。 | Adaさんと他 1 人が「いいね！」しました。 |  |
| `post.likes` | Ada, 1235 | Adaさんと他 1,234 人が「いいね！」しました。 | Adaさんと他 1,234 人が「いいね！」しました。 | 1,234 |
