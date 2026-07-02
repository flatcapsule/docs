#!/bin/sh
# Builds the docs of every release tag plus master HEAD from the clone at
# /flatcapsule-src onto the gh-pages branch of /docs.
set -eu

export PATH="/flatcapsule/docs/mkdocs/env/bin:$PATH"
config=/flatcapsule-src/docs/mkdocs/mkdocs.yml

# The mounted repositories belong to the host user, not the container's.
git config --global --add safe.directory /flatcapsule-src
git config --global --add safe.directory /docs

# mike commits to gh-pages
git config --global user.name mkdocs-publish
git config --global user.email mkdocs-publish@localhost

cd /docs

git -C /flatcapsule-src checkout --quiet master
mike deploy --config-file "$config" master

for tag in $(git -C /flatcapsule-src tag --list 'v*' --sort=v:refname); do
  git -C /flatcapsule-src checkout --quiet "$tag"
  mike deploy --config-file "$config" "$tag"
done

# Default to the newest tag if any were published, else to master (a tagless
# repo would otherwise leave $tag unset and crash under `set -u`).
if [ -n "${tag:-}" ]; then
  mike set-default --config-file "$config" "$tag"
else
  mike set-default --config-file "$config" master
fi
