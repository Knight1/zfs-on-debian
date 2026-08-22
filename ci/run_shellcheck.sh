#!/bin/bash

set -o pipefail
set -o errexit
set -o nounset
set -o errtrace
shopt -s inherit_errexit

# Always download the latest version:
#
# - it's fast and stable enough not to worry about it;
# - the workflow is basically single-person, so there's no risk of a new dev encountering an error found
#   by a new shellcheck version.

mkdir -p /opt/shellcheck

# Release assets are named after the machine architecture, so the runner can be amd64 or arm64.
case "$(uname -m)" in
  x86_64)        c_shellcheck_arch=x86_64 ;;
  aarch64|arm64) c_shellcheck_arch=aarch64 ;;
  *)             echo "Unsupported CI architecture: $(uname -m)!"; exit 1 ;;
esac

wget -qO- "https://github.com/koalaman/shellcheck/releases/download/stable/shellcheck-stable.linux.$c_shellcheck_arch.tar.xz" \
  | tar xJv -O shellcheck-stable/shellcheck \
  > /opt/shellcheck/shellcheck

chmod +x /opt/shellcheck/shellcheck

/opt/shellcheck/shellcheck --version

grep -lZP '^#!/bin/\w+sh' -R | xargs -0 /opt/shellcheck/shellcheck