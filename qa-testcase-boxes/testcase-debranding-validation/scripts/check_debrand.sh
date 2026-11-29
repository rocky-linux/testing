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

echo -e "======== DEBRANDED PKGS ========"
mapfile -t debrand_pkgs < <(yq '.debrand.r9 + .debrand.all | sort() | .[]' patch.yml | tr '\n' ' ')

for pkg in "${debrand_pkgs[@]}"
do
  koji list-builds --after=2022-05-10T00:00:00 --quiet --owner=distrobuild --package="${pkg}" --reverse | head -n 1
  koji list-builds --after=2022-05-10T00:00:00 --quiet --owner=mbs --package="${pkg}" --reverse | head -n 1
done
