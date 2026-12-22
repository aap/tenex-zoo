#!/usr/bin/env python3
"""Make the EMACS libraries that have sources here: EINIT and PATCH, from
work/src (after `tools/stuffed prep emacs`, with edits.diff applied), by
purify.py, into work/lib/*.a5 for install.exp."""
import os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
src = os.path.join(HERE, 'work', 'src'); lib = os.path.join(HERE, 'work', 'lib')
os.makedirs(lib, exist_ok=True)
for name in ('einit', 'patch'):
    subprocess.run([sys.executable, '-I', os.path.join(HERE, 'purify.py'),
                    os.path.join(src, name + '.'), os.path.join(lib, name + '.ej.a5')], check=True)
