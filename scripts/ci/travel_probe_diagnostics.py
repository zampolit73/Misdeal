"""Accept exactly the software-X11 startup V-Sync capability diagnostic.

The raw log is never rewritten; all other warnings/errors (including exit
leaks) remain strict failures. The allowed pair must precede the OpenGL
llvmpipe startup banner, not occur during execution or teardown.
"""
import re

VSYNC = 'WARNING: Could not set V-Sync mode, as changing V-Sync mode is not supported by the graphics driver.'
LOCATION = re.compile(r'\s+at: set_use_vsync \(platform/linuxbsd/x11/gl_manager_x11\.cpp:[0-9]+\)')


def inspect(lines, renderer):
    allowed = []
    if (renderer == 'X11' and len(lines) >= 4
            and lines[0].startswith('Godot Engine v')
            and lines[1] == VSYNC and LOCATION.fullmatch(lines[2])
            and lines[3].startswith('OpenGL API ') and 'Mesa' in lines[3] and 'llvmpipe' in lines[3]):
        allowed = lines[1:3]
    diagnostics = [line for i, line in enumerate(lines)
                   if line.startswith(('SCRIPT ERROR', 'ERROR:', 'WARNING:'))
                   and not (allowed and i == 1)]
    if diagnostics:
        raise ValueError('engine diagnostics: ' + '; '.join(diagnostics))
    return allowed
