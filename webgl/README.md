# WebGL profiles

These JSON documents are extracted from Camoufox's fingerprint database at the
pinned commit (`CloverLabsAI/camoufox` @ `2848aa19fe4fdc011445c62039de1cef79791275`):

```text
pythonlib/camoufox/webgl/webgl_data.db
CREATE TABLE webgl_fingerprints(vendor TEXT, renderer TEXT, win REAL, mac REAL, lin REAL, data TEXT)
```

Each file is the `data` column of one row, minus the `webGl2Enabled` flag:

| File | OS | vendor | renderer |
|---|---|---|---|
| `windows.json` | win | `Google Inc. (NVIDIA)` | `ANGLE (NVIDIA, NVIDIA GeForce GTX 980 Direct3D11 vs_5_0 ps_5_0)` |
| `macos.json` | mac | `Apple` | `Apple M1, or similar` |
| `linux.json` | lin | `Intel` | `Intel(R) HD Graphics 400, or similar` |

The JSON contains the same keys the Camoufox patches read:
`webGl:parameters`, `webGl:supportedExtensions`, `webGl:shaderPrecisionFormats`,
`webGl:contextAttributes`, the WebGL2 equivalents, and the vendor/renderer
strings. Mobautom merges these keys into `CAMOU_CONFIG` per identity at runtime.

The Android identity does not use a profile; it keeps the device GPU values.

Regenerate with:

```python
import sqlite3, json
con = sqlite3.connect('pythonlib/camoufox/webgl/webgl_data.db')
row = con.execute(
    'select data from webgl_fingerprints where vendor=? and renderer=? and win>0',
    ('Google Inc. (NVIDIA)',
     'ANGLE (NVIDIA, NVIDIA GeForce GTX 980 Direct3D11 vs_5_0 ps_5_0)'),
).fetchone()
data = json.loads(row[0]); data.pop('webGl2Enabled', None)
print(json.dumps(data, ensure_ascii=False, separators=(',', ':')))
```
