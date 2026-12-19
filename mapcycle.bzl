"""Builds the server's mapcycle from the maps that are actually installed."""

# The tutorial maps ship with the mod but are single-player walkthroughs, and
# `hidden_maps` in gameinfo.txt marks them as such. dev_physworld is a test map.
# Stock hdn_decay and hdn_origin are broken and replaced by the _fixed versions
# from hiddensource-maps.
_EXCLUDED_MAPS = {
    "dev_physworld": True,
    "hdn_decay": True,
    "hdn_origin": True,
}

def _is_excluded(name):
    return "tutorial" in name or name in _EXCLUDED_MAPS

def _mapcycle_file(ctx):
    maps = {}
    for f in ctx.files.srcs:
        path = f.short_path
        if not path.endswith(".bsp"):
            continue
        parts = path.split("/")
        if len(parts) >= 2 and parts[-2] == "maps":
            name = parts[-1][:-4]
            if name and not _is_excluded(name):
                maps[name] = True

    if not maps:
        fail("No maps/*.bsp entries found in srcs of {}".format(ctx.label))

    output_file = ctx.actions.declare_file("{}.txt".format(ctx.label.name))
    ctx.actions.write(output_file, "\n".join(sorted(maps)) + "\n")
    return [DefaultInfo(files = depset([output_file]))]

mapcycle_file = rule(
    implementation = _mapcycle_file,
    doc = "Writes a mapcycle.txt naming every level found under maps/ in `srcs`.",
    attrs = {
        "srcs": attr.label_list(
            allow_files = True,
            mandatory = True,
            doc = "File targets to scan for `maps/*.bsp` entries.",
        ),
    },
)
