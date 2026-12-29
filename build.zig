const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    // Existing SuperHTML consumers pass this option when requesting these modules.
    _ = b.option(bool, "tokenizers_only", "Accepted for compatibility with SuperHTML builds");

    const syntax_types = b.addModule("syntax-types", .{
        .root_source_file = b.path("src/syntax_types.zig"),
        .target = target,
        .optimize = optimize,
    });
    const html = b.addModule("html-tokenizer", .{
        .root_source_file = b.path("src/html_tokenizer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "syntax-types", .module = syntax_types }},
    });
    _ = b.addModule("css-tokenizer", .{
        .root_source_file = b.path("src/css_tokenizer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "syntax-types", .module = syntax_types }},
    });
    _ = b.addModule("template-syntax", .{
        .root_source_file = b.path("src/template_syntax.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "html-tokenizer", .module = html }},
    });

    const check = b.step("check", "Compile the public modules for the selected target");
    b.default_step = check;
    const test_step = b.step("test", "Run the tokenizer and template syntax tests");
    for (b.modules.keys(), b.modules.values()) |name, module| {
        const object = b.addObject(.{ .name = name, .root_module = module });
        check.dependOn(&object.step);
        const tests = b.addTest(.{ .name = name, .root_module = module });
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }

    // Consumers can build the public module without fetching release tools.
    if (!b.isRoot()) return;
    const version_step = b.step("version", "Check and print the package version or set it with -- set X.Y.Z");
    if (comptime @import("builtin").zig_version.order(.{ .major = 0, .minor = 17, .patch = 1 }) == .lt) {
        version_step.dependOn(&b.addFail("Use Zig 0.17.1 for version management").step);
        return;
    }
    const updater = b.dependency("package_version", .{ .target = b.graph.host });
    const run_version = b.addRunArtifact(updater.artifact("zig-package-version"));
    run_version.setCwd(b.path("."));
    run_version.addPassthruArgs();
    run_version.has_side_effects = true;
    version_step.dependOn(&run_version.step);
}
