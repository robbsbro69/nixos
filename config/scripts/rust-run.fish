#!/usr/bin/env fish
# rust-run — run/test/check the Cargo crate around the current file.
#
#   rust-run [run|test|check] [extra cargo args...]
#
# The starting point is $ZED_FILE (set automatically inside Zed tasks),
# otherwise the current directory. rust-run walks up to the nearest
# Cargo.toml and runs cargo there. If there is no crate at all, `run`
# falls back to compiling the file on its own with rustc.

set cmd run
if set -q argv[1]; and string match -qr '^(run|test|check)$' -- $argv[1]
    set cmd $argv[1]
    set -e argv[1]
end

# Start from the open buffer's directory when we have one.
set file
if set -q ZED_FILE; and test -n "$ZED_FILE"; and test -f "$ZED_FILE"
    set file $ZED_FILE
end
set start $PWD
test -n "$file"; and set start (path dirname $file)

# Walk up to the nearest Cargo.toml.
set dir (realpath $start)
while test "$dir" != "/"; and not test -f $dir/Cargo.toml
    set dir (path dirname $dir)
end

if test -f $dir/Cargo.toml
    echo "▸ cargo $cmd — $dir" >&2
    cd $dir
    cargo $cmd $argv
    exit $status
end

if test -z "$file"
    echo "rust-run: no Cargo.toml found and no file to compile" >&2
    exit 1
end
if test "$cmd" != run
    echo "rust-run: '$cmd' needs a Cargo.toml, none found above "(path dirname $file) >&2
    exit 1
end

set out /tmp/zed-run
echo "▸ rustc $file" >&2
cd (path dirname $file)
rustc $file -o $out; and $out
