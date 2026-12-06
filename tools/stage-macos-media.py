"""Copy the macOS media runtime and make its Mach-O library paths relocatable."""

import os
from pathlib import Path
import shutil
import subprocess
import sys


def relocate(binary, libraries, source):
    output = subprocess.check_output(["otool", "-L", str(binary)], text=True)
    dependencies = [line.strip().split(" (compatibility version", 1)[0] for line in output.splitlines()[1:]]
    install_ids = subprocess.check_output(["otool", "-D", str(binary)], text=True).splitlines()[1:]
    changes = []
    if install_ids and install_ids[0].startswith(f"{source}/"):
        changes.extend(["-id", f"@rpath/{Path(install_ids[0]).name}"])
    for dependency in dependencies:
        if dependency in install_ids:
            continue
        target = libraries.get(Path(dependency).name)
        if target:
            relative = os.path.relpath(target, binary.parent)
            new_dependency = f"@loader_path/{relative}"
            if dependency != new_dependency:
                changes.extend(["-change", dependency, new_dependency])
        elif dependency != "@rpath/ntdll.so" and not dependency.startswith(("/System/Library/", "/usr/lib/")):
            raise RuntimeError(f"{binary.name} depends on unbundled library {dependency}")

    load_commands = subprocess.check_output(["otool", "-l", str(binary)], text=True)
    for line in load_commands.splitlines():
        if line.strip().startswith(f"path {source}"):
            rpath = line.strip()[5:].rsplit(" (offset ", 1)[0]
            changes.extend(["-delete_rpath", rpath])

    if changes:
        subprocess.run(["install_name_tool", *changes, str(binary)], check=True)
        subprocess.run(["codesign", "--force", "--sign", "-", str(binary)], check=True)


def main():
    media, runtime = (Path(argument).resolve() / "lib" for argument in sys.argv[1:])
    libraries = {}
    for library in media.glob("*.dylib"):
        destination = runtime / library.name
        shutil.copy2(library, destination, follow_symlinks=False)
        libraries[library.name] = destination

    plugins = runtime / "gstreamer-1.0"
    plugins.mkdir()
    for plugin in (media / plugins.name).iterdir():
        if plugin.suffix in (".dylib", ".so"):
            shutil.copy2(plugin, plugins / plugin.name)
    binaries = [path for path in libraries.values() if not path.is_symlink()]
    binaries.extend(plugins.glob("*.dylib"))
    binaries.extend(plugins.glob("*.so"))
    binaries.extend(runtime / "wine/x86_64-unix" / module for module in ("winedmo.so", "winegstreamer.so"))
    for binary in binaries:
        relocate(binary, libraries, media.parent)


if __name__ == "__main__":
    main()
