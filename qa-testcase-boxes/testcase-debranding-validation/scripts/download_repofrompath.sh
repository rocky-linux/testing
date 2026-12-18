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

VER="10.3"
VER_MAJOR="10"
SUFFIX="-BETA"
ARCH="x86_64"

# From dl.r.o
CONTENT_DIR="stg/rocky"
REPO_BASE="http://download.rockylinux.org"
REPO_RELOCATE=""
REPO_BASE_DIR="${REPO_BASE}/${CONTENT_DIR}/${VER}${SUFFIX}"
DEVEL_REPO_BASE_DIR="${REPO_BASE_DIR}"
EXTRAS_REPO_BASE_DIR="${REPO_BASE_DIR}"

#${REPO_BASE}/${CONTENT_DIR}/${VER}${SUFFIX}/BaseOS/source/tree/
#${REPO_BASE}/${CONTENT_DIR}/${VER_MAJOR}/latest-Rocky-${VER_MAJOR}/compose/BaseOS/source/tree/

# From koji compose
#CONTENT_DIR="kojifiles/compose"
#REPO_BASE="https://kojidev.rockylinux.org"
##REPO_RELOCATE="/compose"
#REPO_BASE_DIR="${REPO_BASE}/${CONTENT_DIR}/${VER_MAJOR}/latest-Rocky-${VER_MAJOR}/compose/"
#DEVEL_REPO_BASE_DIR="${REPO_BASE}/${CONTENT_DIR}/${VER_MAJOR}/latest-Rocky-devel-${VER_MAJOR}/compose/"
#EXTRAS_REPO_BASE_DIR="${REPO_BASE}/${CONTENT_DIR}/${VER_MAJOR}/Extras-10.2-20260522.0/compose"

dnf download \
    --archlist=src \
    --disablerepo=* \
    --repofrompath="baseos-${VER}${SUFFIX}-src,${REPO_BASE_DIR}/BaseOS/source/tree/" \
    --repofrompath="appstream-${VER}${SUFFIX}-src,${REPO_BASE_DIR}/AppStream/source/tree/" \
    --repofrompath="crb-${VER}${SUFFIX}-src,${REPO_BASE_DIR}/CRB/source/tree/" \
    --repofrompath="devel-${VER}${SUFFIX}-src,${DEVEL_REPO_BASE_DIR}/devel/source/tree/" \
    --repofrompath="extras-${VER}${SUFFIX}-src,${EXTRAS_REPO_BASE_DIR}/extras/source/tree/" \
    --source $(awk '/src/ {print $2}' "r${VER}-combinations" | rev | cut -d\- -f3- | rev | sed 's/shim-x64/shim/')

dnf download \
    --archlist="${ARCH},noarch" \
    --disablerepo=* \
    --repofrompath="baseos-${VER}${SUFFIX},${REPO_BASE_DIR}/BaseOS/x86_64/os/" \
    --repofrompath="appstream-${VER}${SUFFIX},${REPO_BASE_DIR}/AppStream/x86_64/os/" \
    --repofrompath="crb-${VER}${SUFFIX},${REPO_BASE_DIR}/CRB/x86_64/os/" \
    --repofrompath="devel-${VER}${SUFFIX},${DEVEL_REPO_BASE_DIR}/devel/x86_64/os/" \
    --repofrompath="extras-${VER}${SUFFIX},${EXTRAS_REPO_BASE_DIR}/extras/x86_64/os/" \
    $(awk '!/src/ {print $2}' "r${VER}-combinations" | rev | cut -d\- -f3- | rev)
