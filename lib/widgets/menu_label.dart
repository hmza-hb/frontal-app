import 'package:material_ui/material_ui.dart';

class MenuLabel extends StatelessWidget {
  const MenuLabel(this.text, {super.key, required this.style, this.maxLines});

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        text,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
        style: style.copyWith(decoration: TextDecoration.none),
      ),
    );
  }
}
