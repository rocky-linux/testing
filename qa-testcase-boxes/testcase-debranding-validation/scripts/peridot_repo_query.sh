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
  printf "[-h] [-a x86_64|aarch64|ppc64le|s390x|src] [-s] [-c search|info|download] [others... see -h] [package(s)]\n"
  printf "\n"

  cat <<- "EOF"

  -h                        provide this help
  -a                        specify architecture for packages
                              x86_64 and aarch64 are available pre 9 while
                              ppc64le and s390x will be added for Rocky Linux 9
  -s                        source package
  -c                        specify dnf command
EOF
}



# Defaults
PDOT_ARCH="$(arch)"
PDOT_YUMREPOFS_HOST="$(yq .prod.host peridot_yumrepofs.yml)"
PDOT_PROJECT_ID="$(yq .prod.projectID peridot_yumrepofs.yml)"
PDOT_DNF_COMMAND="search"
PDOT_SOURCE_PACKAGE="false"

optstring="hsa:b:c:"

while getopts ${optstring} arg; do
  case ${arg} in
    h)
      usage
      exit 0
      ;;
    s)
      PDOT_SOURCE_PACKAGE="true"
      ;;
    c)
      PDOT_DNF_COMMAND="${OPTARG}"
      ;;
    a)
      PDOT_ARCH="${OPTARG}"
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
declare -a all_pkgs=()
for pkg in "$@"; do
  all_pkgs+=("${pkg}")
done

export PS4="# "

for pkg in "${all_pkgs[@]}"
do
  case "${PDOT_SOURCE_PACKAGE}" in
    true)
      set -x
      if [[ "${PDOT_DNF_COMMAND}" == "download" ]]; then
        dnf \
          --refresh \
          --repofrompath=pdot-"${PDOT_ARCH},https://${PDOT_YUMREPOFS_HOST}/v1/projects/${PDOT_PROJECT_ID}/repo/all/src" \
          --repo=pdot-"${PDOT_ARCH}" \
          "${PDOT_DNF_COMMAND}" --source \
          "${pkg}"
      else
        dnf \
          --refresh \
          --repofrompath=pdot-"${PDOT_ARCH},https://${PDOT_YUMREPOFS_HOST}/v1/projects/${PDOT_PROJECT_ID}/repo/all/src" \
          --repo=pdot-"${PDOT_ARCH}" \
          "${PDOT_DNF_COMMAND}" \
          "${pkg}"
      fi
      set +x
      ;;
    false)
      set -x
      dnf \
        --refresh \
        --forcearch="${PDOT_ARCH}" \
        --repofrompath=pdot-"${PDOT_ARCH},https://${PDOT_YUMREPOFS_HOST}/v1/projects/${PDOT_PROJECT_ID}/repo/all/${PDOT_ARCH}" \
        --repo=pdot-"${PDOT_ARCH}" \
        "${PDOT_DNF_COMMAND}" \
        "${pkg}"
      set +x
      ;;
    *)
      ;;
  esac
done

exit $?
