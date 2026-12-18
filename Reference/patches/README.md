<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# Reference-only patches

`Reference/build.py` applies every `*.patch` here, in name order (`01-…`, `02-…`), with `git apply` to the
exported reference source. Each patch starts with a comment saying which phase's captures need it. None is ever
committed to the reference repository. There are none yet.
