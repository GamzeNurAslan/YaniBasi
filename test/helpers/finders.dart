import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/widgets/app_text_field.dart';
import 'package:yanibasi_app/core/widgets/big_value_field.dart';

/// Etiketiyle metin alanı bulur.
///
/// `AppTextField` etiketi alanın üstünde ayrı bir `Text` olarak çizer (YT2.1),
/// bu yüzden `find.widgetWithText(TextFormField, etiket)` artık eşleşmez. Bu
/// bulucu üç durumu kapsar: `AppTextField(label)` içindeki alan, alanın kendi
/// `labelText`'i ve alanda yazılı olan değer.
Finder labeledField(String label) => find.byElementPredicate((element) {
  if (element.widget is! TextFormField) return false;

  var ownedByLabel = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if ((widget is AppTextField && widget.label == label) ||
        (widget is BigValueField && widget.label == label)) {
      ownedByLabel = true;
      return false;
    }
    return true;
  });
  if (ownedByLabel) return true;

  var found = false;
  void visit(Element child) {
    if (found) return;
    final widget = child.widget;
    if ((widget is Text && widget.data == label) ||
        (widget is EditableText && widget.controller.text == label)) {
      found = true;
      return;
    }
    child.visitChildren(visit);
  }

  element.visitChildren(visit);
  return found;
}, description: 'metin alanı "$label"');

/// Ana sayfa selamlaması (saate göre değişir): "Günaydın" / "İyi günler" /
/// "İyi akşamlar", ad varsa virgül ve adla.
Finder greetingText([String? name]) => find.byWidgetPredicate((widget) {
  if (widget is! Text || widget.data == null) return false;
  const greetings = ['Günaydın', 'İyi günler', 'İyi akşamlar'];
  return greetings.any((g) => widget.data == (name == null ? g : '$g, $name'));
}, description: 'selamlama ${name ?? ''}');
