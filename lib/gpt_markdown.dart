library tex_markdown;

import 'package:flutter/material.dart';

import 'md_widget.dart';

/// Custom builder for inline markdown links. Return the visual for the link;
/// the tap is handled by the markdown widget via `onLinkTab`.
typedef GptLinkBuilder = Widget Function(
  BuildContext context,
  String text,
  String url,
  TextStyle style,
);

/// Carries an optional [linkBuilder] down to the inline link component so link
/// styling can be customized without threading it through every span signature.
class GptMarkdownLinkConfig extends InheritedWidget {
  const GptMarkdownLinkConfig({super.key, required this.linkBuilder, required super.child});

  final GptLinkBuilder? linkBuilder;

  static GptMarkdownLinkConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GptMarkdownLinkConfig>();

  @override
  bool updateShouldNotify(GptMarkdownLinkConfig oldWidget) => oldWidget.linkBuilder != linkBuilder;
}

/// This widget create a full markdown widget as a column view.
class TexMarkdown extends StatelessWidget {
  const TexMarkdown(
    this.data, {
    super.key,
    this.style,
    this.followLinkColor = false,
    this.textDirection = TextDirection.ltr,
    this.latexWorkaround,
    this.textAlign,
    this.textScaler,
    this.onLinkTab,
    this.latexBuilder,
    this.codeBuilder,
    this.maxLines,
    this.linkBuilder,
  });
  final TextDirection textDirection;
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextScaler? textScaler;
  final void Function(String url, String title)? onLinkTab;
  final String Function(String tex)? latexWorkaround;
  final int? maxLines;
  final Widget Function(BuildContext context, String tex, TextStyle style, bool inline)? latexBuilder;
  final bool followLinkColor;
  final Widget Function(BuildContext context, String name, String code)? codeBuilder;
  final GptLinkBuilder? linkBuilder;

  @override
  Widget build(BuildContext context) {
    String tex = data.trim();
    if (!tex.contains(r"\(")) {
      tex = tex
          .replaceAllMapped(
              RegExp(
                r"(?<!\\)\$\$(.*?)(?<!\\)\$\$",
                dotAll: true,
              ),
              (match) => "\\[${match[1] ?? ""}\\]")
          .replaceAllMapped(
              RegExp(
                r"(?<!\\)\$(.*?)(?<!\\)\$",
              ),
              (match) => "\\(${match[1] ?? ""}\\)");
      tex = tex.splitMapJoin(
        RegExp(r"\[.*?\]|\(.*?\)"),
        onNonMatch: (p0) {
          return p0.replaceAll("\\\$", "\$");
        },
      );
    }
    Widget markdown = ClipRRect(
        child: MdWidget(
      tex,
      textDirection: textDirection,
      style: style,
      onLinkTab: onLinkTab,
      textAlign: textAlign,
      textScaler: textScaler,
      followLinkColor: followLinkColor,
      latexWorkaround: latexWorkaround,
      latexBuilder: latexBuilder,
      codeBuilder: codeBuilder,
      maxLines: maxLines,
    ));
    if (linkBuilder != null) {
      markdown = GptMarkdownLinkConfig(linkBuilder: linkBuilder, child: markdown);
    }
    return markdown;
  }
}
