# Themes

A theme sets the colours, fonts and logos of the generated documents.
It lives in `themes/<id>/theme.xml` and follows [dtd/theme.xsd](../dtd/theme.xsd).
Values a theme leaves out come from [default/theme.xml](default/theme.xml), so a theme only lists what it changes:

```xml
<theme>
  <colors>
    <main>#0055aa</main>
  </colors>
  <logos>
    <cover>../themes/example/logo.svg</cover>
  </logos>
</theme>
```

Select a theme with the `theme` attribute on the root element of a document, like `<pentest_report theme="example">`.
The `THEME` stylesheet parameter takes precedence, like `THEME=example` on the Saxon command line.

Paths in a theme are relative to `xslt/`.
Fonts need to be registered in the FOP configuration, which is `fonts/fop.conf` for local builds.
