# zig-html-tokenizer

The HTML and CSS tokenizers support Zig 0.17.0 and 0.17.1 and have no
runtime dependencies.
The HTML tokenizer reads a byte slice and
returns tags, text, comments, doctypes, and parse errors with positions in
the original input. Attribute mode exposes individual names and values.

## Using the package

Run `zig fetch --save=zig_html_tokenizer` with a `git+https://` package URL
ending in `#<commit>` to pin it in your project's `build.zig.zon`. In
`build.zig`, add the tokenizer to the module that uses it.

```zig
const dep = b.dependency("zig_html_tokenizer", .{
    .target = target,
    .optimize = optimize,
});
app.addImport("html-tokenizer", dep.module("html-tokenizer"));
```

Token spans store byte offsets. Pass the original input to `span.slice` to
read those bytes. This example returns the name of the first tag in a fragment.

```zig
const html = @import("html-tokenizer");

pub fn firstTagName(source: []const u8) ?[]const u8 {
    var tokenizer: html.Tokenizer = .{ .language = .html };
    while (tokenizer.next(source)) |token| switch (token) {
        .tag => |tag| return tag.name.slice(source),
        else => {},
    };
    return null;
}
```

| Import | API |
| --- | --- |
| `html-tokenizer` | Tokenizer, language selection, and source spans. Set `.return_attrs = true` to scan attributes. |
| `css-tokenizer` | CSS tokens with byte ranges from `token.span()`. Set `.return_comments = true` to include comments. |
| `template-syntax` | Recognizes directive names such as `:if` and locates expressions in attributes. |
| `syntax-types` | Shared language, span, and source position types. |

## Building and testing

Run `zig build` to compile the public modules and `zig build test` to run
their tests.

With Zig 0.17.1, run `zig build version` to check and print the manifest
version or `zig build version -- set X.Y.Z` to change it. Only this step
uses `versions.zon` and `zig-package-version`, pinned in `tools/version`.
Run it online once before using `--system` for version checks. Ordinary
builds and consumers need no release dependencies.

## Source and license

The HTML, template, and CSS sources and their tests come from SuperHTML 0.7.1 and retain its MIT
license. The named character reference matcher is adapted from Ryan Liptak's
0BSD-licensed implementation. [SuperHTML source](https://github.com/alogic0/superhtml/tree/c987b4632d7d37b01cd037a7a4b971faab0531a7/src) · [MIT license](LICENSE) · [Matcher attribution and license](NOTICE)
