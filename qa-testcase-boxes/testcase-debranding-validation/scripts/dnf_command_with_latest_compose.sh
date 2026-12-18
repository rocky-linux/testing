#!/usr/bin/env bash

# Copyright (c) 2026 Rocky Enterprise Software Foundation
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice (including the next
# paragraph) shall be included in all copies or substantial portions of the
# Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
# Author: Trevor Cooper <tcooper@rockylinux.org>
#

set -e

function usage {
  printf "Usage: %s " "$(basename "${BASH_SOURCE[1]}")"
  printf "[-h] [-a x86_64|aarch64|ppc64le|riscv64|s390x] [-v 8|9|10] [dnf command + options]\n"

  cat <<- "EOF"

  -h                        provide this help
  -a                        specify architecture for packages
                              x86_64 and aarch64 are available pre 9 while
                              ppc64le, riscv64 and s390x will be added for Rocky Linux 9 and 10
  -v                        specify Rocky Linux Major release (eg. 8, 9 or 10)

EOF
}

full_path="$(realpath "$0")"
dir_path="$(dirname "$full_path")"
parent_path="$(dirname "$dir_path")"

# Defaults
compose_version="10"
compose_arch="$(arch)"

optstring="ha:v:"

while getopts ${optstring} arg; do
  case ${arg} in
    h)
      usage
      exit 0
      ;;
    a)
      compose_arch="${OPTARG}"
      ;;
    v)
      compose_version="${OPTARG}"
      ;;
    :)
      echo "$0: Must supply an argument to -$OPTARG." >&2
      exit 1
      ;;
    ?)
      echo "Invalid option: -${OPTARG}."
      echo
      exit 1
      ;;
  esac
done

# The rest of the arguments are package names
shift "$((OPTIND -1))"
declare -a dnf_command_opts=()
for command_opt in "$@"; do
  dnf_command_opts+=("${command_opt}")
done

dnf --refresh --disablerepo=* \
  --repofrompath=koji_BaseOS,"https://kojidev.rockylinux.org/kojifiles/compose/${compose_version}/latest-Rocky-${compose_version}/compose/BaseOS/${compose_arch}/os/" \
  --repofrompath=koji_AppStream,"https://kojidev.rockylinux.org/kojifiles/compose/${compose_version}/latest-Rocky-${compose_version}/compose/AppStream/${compose_arch}/os/" \
  --repofrompath=koji_CRB,"https://kojidev.rockylinux.org/kojifiles/compose/${compose_version}/latest-Rocky-${compose_version}/compose/CRB/${compose_arch}/os/" \
  --repofrompath=koji_devel,"https://kojidev.rockylinux.org/kojifiles/compose/${compose_version}/latest-Rocky-devel-${compose_version}/compose/devel/${compose_arch}/os/" \
  --repofrompath=koji_extras,"https://kojidev.rockylinux.org/kojifiles/compose/${compose_version}/latest-Extras-${compose_version}/compose/extras/${compose_arch}/os/" \
  "${dnf_command_opts[@]}"
