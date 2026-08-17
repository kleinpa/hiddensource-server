"""Builds the server's mapcycle from the maps that are actually installed."""

# The tutorial maps ship with the mod but are single-player walkthroughs, and
# `hidden_maps` in gameinfo.txt marks them as such. dev_physworld is a test map.
def _is_excluded(name):
    return "tutorial" in name or name == "dev_physworld"

def _mapcycle_file(ctx):
    maps = {}
    for f in ctx.files.srcs:
        path = f.short_path
        if not path.endswith(".bsp"):
            continue
        parts = path.split("/")
        if len(parts) >= 3 and parts[-3] == "hidden" and parts[-2] == "maps":
            name = parts[-1][:-4]
            if name and not _is_excluded(name):
                maps[name] = True

    if not maps:
        fail("No hidden/maps/*.bsp entries found in srcs of {}".format(ctx.label))

    output_file = ctx.actions.declare_file("{}.txt".format(ctx.label.name))
    ctx.actions.write(output_file, "\n".join(sorted(maps)) + "\n")
    return [DefaultInfo(files = depset([output_file]))]

mapcycle_file = rule(
    implementation = _mapcycle_file,
    doc = "Writes a mapcycle.txt naming every level found under hidden/maps/ in `srcs`.",
    attrs = {
        "srcs": attr.label_list(
            allow_files = True,
            mandatory = True,
            doc = "File targets to scan for `hidden/maps/*.bsp` entries.",
        ),
    },
)
