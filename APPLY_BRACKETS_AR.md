# باتش تلوين النص داخل الأقواس

فك الضغط من جذر المشروع (حيث pubspec.yaml):

```bash
ditto -xk dictionary_brackets_patch.zip .
```

يستبدل ملفين ويضيف ملفاً واحداً:

- `widgets/entry_card.dart` — النص يُعرض الآن بأجزاء ملوّنة (SelectableText.rich).
- `widgets/dictionary_colors.dart` — أضيف لون `dictBracket`.
- `data/services/bracket_parser.dart` — جديد: يقسّم النص ويحدد ما داخل الأقواس.

الأقواس المدعومة: `( )` و`[ ]` و`{ }` و`« »` و`﴾ ﴿`، والمتداخلة منها
(كل شيء يبقى ملوّناً حتى يُغلق قوسه). قوس زائد بلا فتح يُعامَل كنص عادي.

لتغيير اللون: سطر واحد في `dictionary_colors.dart` (`dictBracket`).

ملاحظة: المحلل يمر بلا أخطاء على Flutter 3.50.1 واختبارات المقسّم ناجحة،
لكن العرض نفسه لم يُجرَّب على جهاز بعد — شغّل التطبيق وجرّب.
