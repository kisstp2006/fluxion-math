// SPDX-License-Identifier: BSL-1.0
const std = @import("std");

pub fn add(b: *std.Build, directory: std.Build.LazyPath, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const translation = b.addTranslateC(.{
        .root_source_file = directory.path(b, "include/fluxion_math_impl.h"),
        .target = target,
        // The compiler-evaluation header needs only compiler-provided C headers.
        .link_libc = false,
        .optimize = .Debug,
    });
    translation.addIncludePath(directory.path(b, "include"));
    translation.defineCMacro("FXM_COMPILER_EVAL", "1");
    const prepare = b.addExecutable(.{
        .name = "math-prepare-eval",
        .root_module = b.createModule(.{
            .root_source_file = directory.path(b, "tools/prepare_eval.zig"),
            .target = b.graph.host,
            .optimize = .ReleaseSafe,
        }),
    });
    const run = b.addRunArtifact(prepare);
    run.addFileArg(translation.getOutput());
    const output = run.addOutputFileArg("math_eval.zig");
    const result = b.createModule(.{ .root_source_file = output, .target = target, .optimize = optimize });
    result.addImport("math_eval_builtins", b.createModule(.{
        .root_source_file = directory.path(b, "native/zig/eval_builtins.zig"),
        .target = target,
        .optimize = optimize,
    }));
    return result;
}
