# 3D Printing: BenchBear and SliceBear Integration

This document describes the **3D Printing** tab in BenchBear (`v1.9.0+`) and the
two-way integration contract implemented across BenchBear and SliceBear (`v1.22.0+`).

BenchBear is local-first. The bridge is manual. BenchBear never reads or writes
SliceBear files on a timer. The user chooses **Sync from SliceBear** or **Push to
SliceBear** (or **Send to BenchBear** / **Get from BenchBear** inside SliceBear).

## 1. Current state

### Done in BenchBear

- A **3D Printing** tab in the Inventory Hub.
- Filament spools: add, edit, use, refill, delete, low-filament count and weight bar.
- Per-spool and per-printer filament calibration (`filament_spools.calibration_json`
  SQLite column with automatic migration): stores optional spool-wide
  `default_settings` plus per-printer `machine_settings` (`[spools.machines.<machine_id>]`),
  displays per-printer tuning badges in the Spools table, and provides a
  collapsible **Per-printer filament tuning (optional)** scope editor in the spool form.
- Printers: add, edit, delete. Build volume supports box beds and round delta beds.
- Print jobs: add, mark printing, mark done, delete. A job can link one existing
  BenchBear part by SKU. The row shows the part name and its projects.
- A finished job deducts its filament from the linked spool one time. The job
  stores a `deducted` flag.
- **Sync from SliceBear** imports `filament.toml` spools (including spool-wide
  defaults and `[spools.machines.<machine_id>]` calibration overrides) and printer
  profiles. It keeps a local record when only BenchBear changed it. When both apps
  changed the same record (including calibration edits), it asks which value to
  keep. It keeps BenchBear-only fields such as spool brand, price and location,
  and printer notes.
- **Push to SliceBear** merges BenchBear spools and per-printer calibration into
  `filament.toml`. It removes a spool that you deleted in BenchBear and kept
  deleted. It keeps spools that exist only in SliceBear. It keeps unknown TOML
  keys at the top level, inside each spool, and inside each `[spools.machines.<machine_id>]`
  table.
- Spool and printer edit forms save in place. Hidden fields are kept: spool brand,
  link, notes, price, location, SliceBear ID and calibration overrides; printer
  profile path, SliceBear ID, filament diameter and notes.
- Use and Refill write to the BenchBear audit log at `data/audit.jsonl`. The tool
  names are `use_filament` and `refill_filament`.
- SQLite tables: `filament_spools`, `print_machines`, `print_jobs`.
- REST API under `/api/printing`.
- Focused tests cover spool limits, one-time deduction, SliceBear round trip,
  per-machine calibration sync and push, merge safety, unknown TOML keys, conflict
  choices and delta profile reading.

### SliceBear integration (`v1.22.0+`)

SliceBear (`v1.22.0+`) implements the matching side using the **File bridge** plus
optional HTTP triggers from the **Spools** tab (**Send to BenchBear** / **Get from
BenchBear**):

1. **File bridge (default / offline-safe).** SliceBear owns `filament.toml`, keeps
   spool IDs and `[spools.machines.<machine_id>]` calibration tables intact, writes
   atomically, and lets the user run Sync or Push in BenchBear at any time (works
   even when one app is closed).
2. **HTTP bridge (manual buttons in SliceBear).** SliceBear calls BenchBear on
   `http://127.0.0.1:8090` (`POST /api/printing/slicebear/sync` and
   `POST /api/printing/slicebear/push`, followed by reloading `filament.toml`),
   while leaving conflict resolution in the BenchBear 3D Printing tab.

### Not done, or limited

- **A local delete is a conflict.** If BenchBear synced a spool or printer before
  and you delete it in BenchBear, Sync shows a prompt and writes nothing until you
  choose. "Keep BenchBear" keeps it deleted. "Use SliceBear" adds it back. Sync
  asks again when the SliceBear record changes after you kept the delete, so the
  choice can be undone. A spool or printer that SliceBear has and BenchBear never
  synced is still added without a prompt.
- **Push sends spools only.** Printer edits stay in BenchBear. The next Sync can
  replace them only when you did not edit them locally. Push also removes a spool
  that you kept deleted in BenchBear, so the delete reaches SliceBear.
- **No automatic sync.** Do not expect changes to move without a user action.
- **No lock.** BenchBear writes with a temporary file and rename, but two apps can
  still write the same file at the same time. Avoid this.
- **No refund.** Changing a done job to failed or deleting it does not add filament
  back. The 3D Printing tab has no history view and no Undo. The audit log records
  use and refill, but the tab does not show it.
- **One spool and one part per job.** Multi-material jobs are not supported.
- **No MCP tools.** The printing API is REST only.
- **No printer write-back.** BenchBear never writes printer profile files.

## 2. Where the data lives

| Data | Owner | Location |
| --- | --- | --- |
| Spools, printers, jobs | BenchBear | `data/inventory.db` (or the folder from `--data-dir`) |
| Last sync values | BenchBear | `app_meta` table, key `printing_sync_baseline_v1` |
| Spool list | SliceBear | `filament.toml` |
| Printer profiles | SliceBear | `*.toml` files with a `[machine]` table |

On the tested machine:

- `~/.config/slicebear/filament.toml`
- `~/.local/share/slicebear/configs/3dls.toml`
- `~/.local/share/slicebear/configs/bearpole.toml`
- `~/.local/share/slicebear/configs/materials.toml` (not a printer)

### Path resolution

BenchBear uses this order for the SliceBear folder:

1. `slicebear_dir` in `wiki.toml` or `config.toml`.
2. Environment variable `SLICEBEAR_DIR`.
3. Environment variable `SLICEBEAR_CONFIG_DIR`.
4. Default: `$XDG_CONFIG_HOME/slicebear`, or `~/.config/slicebear`.

The environment variables win over the config file. A relative path in the config
file is resolved from the wiki root.

To read `filament.toml`, BenchBear tries:

- `<base>/filament.toml`
- `$XDG_CONFIG_HOME/slicebear/filament.toml`
- `~/.config/slicebear/filament.toml`

To find printer profiles, BenchBear uses the first folder that contains a TOML file
with a `[machine]` table:

- `<base>`
- `<base>/configs`
- `$XDG_DATA_HOME/slicebear/configs`
- `~/.local/share/slicebear/configs`

Push writes to the existing `filament.toml`. If no file exists, it writes
`<base>/filament.toml`.

Example config:

```toml
slicebear_dir = "~/.config/slicebear"
```

## 3. `filament.toml` contract

BenchBear reads and writes this structure:

```toml
selected = 3
next_id = 4

[[spools]]
id = 3
name = "PLA Black"
material = "pla"
color_name = "Black"
color = "#1A1A1A"
full_g = 1000.0
remaining_g = 640.0
link = ""
notes = ""

# Optional spool-wide default calibration overrides
nozzle_temp_c = 212.0
flow_ratio = 0.98

# Optional per-printer calibration overrides ([spools.machines.<machine_id>])
[spools.machines.bearpole]
nozzle_temp_c = 215.0
bed_temp_c = 60.0
max_volumetric_flow_mm3_s = 14.0
pressure_advance = 0.04
retract_mm = 0.8
wipe_mm = 0.5
```

### Field rules

| Field | Type | Rule |
| --- | --- | --- |
| `selected` | integer, optional | Kept only when its spool ID is still in the file. |
| `next_id` | integer, optional | Kept, and raised to at least highest ID + 1. |
| `id` | integer | Must be stable and unique. Missing or 0 gets a new ID on Push. |
| `name` | string | Required. An entry with no name is skipped. |
| `material` | string | BenchBear stores it in lower case. |
| `color_name` | string | Free text, for example `Black`. |
| `color` | string | `#RRGGBB`. A 3-digit value is expanded. A bad value becomes `#C9CDD4`. |
| `full_g` | float | At least 1.0. A smaller or bad value becomes 1000.0. |
| `remaining_g` | float | Clamped between 0 and `full_g`. |
| `link` | string | Optional URL. |
| `notes` | string | Optional text. |
| `nozzle_temp_c` | float, optional | Clamped to `150.0 – 300.0` °C (spool default, or inside `[spools.machines.<machine_id>]`). |
| `bed_temp_c` | float, optional | Clamped to `0.0 – 130.0` °C (spool default, or inside `[spools.machines.<machine_id>]`). |
| `flow_ratio` | float, optional | Clamped to `0.5 – 1.5` (spool default, or inside `[spools.machines.<machine_id>]`). |
| `max_volumetric_flow_mm3_s` | float, optional | Clamped to `0.1 – 60.0` mm³/s (spool default, or inside `[spools.machines.<machine_id>]`). |
| `pressure_advance` | float, optional | Clamped to `0.0 – 2.0` (spool default, or inside `[spools.machines.<machine_id>]`). |
| `retract_mm` | float, optional | Clamped to `0.0 – 5.0` mm (spool default, or inside `[spools.machines.<machine_id>]`). |
| `wipe_mm` | float, optional | Clamped to `0.0 – 20.0` mm (spool default, or inside `[spools.machines.<machine_id>]`). |
| `machines.<machine_id>` | table, optional | Per-printer `SpoolCalibration` overrides keyed by SliceBear `machine.id`. Empty scopes are omitted on write. |

### Push merge behavior

Push reads the current file, then writes a merged file:

1. An existing spool whose ID is in the kept-delete list is removed.
2. Other existing spools keep their order and IDs.
3. If an existing spool ID matches a BenchBear `slicebear_id`, BenchBear replaces
   its name, material, color, weights, link, notes, spool-wide `default_settings`,
   and `[spools.machines.<machine_id>]` entries (removing keys or machine tables
   cleared in BenchBear).
4. If an existing spool has no BenchBear match, it is kept unchanged.
5. BenchBear spools with no match are added at the end. BenchBear uses their
   `slicebear_id` when it is free, or the next free integer.
6. `selected` is kept when its ID exists in the merged list.
7. `next_id` is at least highest ID + 1.
8. Unknown top-level keys, unknown keys inside each spool, and unknown keys
   inside each `[spools.machines.<machine_id>]` table are copied to the new file.

This means a spool added in SliceBear after the last sync is not lost. A newer
SliceBear field is also not lost when BenchBear Push runs. A spool you deleted in
BenchBear and kept deleted is gone from both apps after Push.

### Safety rules

- If `filament.toml` exists but is not valid TOML, Push fails and does not change
  the file.
- Push writes a temporary file and renames it over the target.
- Push removes a spool whose ID is in the kept-delete list. It does not remove a
  spool that exists only in SliceBear.
- Push does not write BenchBear-only fields: `brand`, `price`, `location`,
  `diameter_mm`, `percent_left`, timestamps.
- Push keeps unknown top-level TOML keys and unknown keys inside each spool. It
  still drops a spool entry that has no `name`.

## 4. Printer profile contract

BenchBear reads profiles. It does not write them.

```toml
[machine]
id = "bearpole"
name = "Bearpole"
kinematics = "delta"
firmware = "klipper"
nozzle_diameter_mm = 0.4
filament_diameter_mm = 1.75

[bounds]
shape = "delta_cone"
bed_radius_mm = 130.0
max_z_mm = 336.999
delta_radius_mm = 151.773201
```

### Rules

- A file counts as a printer only when it has a `[machine]` table.
- `machine.name` is required.
- `materials.toml` is always skipped.
- Files without a `[machine]` table, such as `ui.toml`, are skipped.
- `machine.id` becomes BenchBear `slicebear_id`.
- `nozzle_diameter_mm` defaults to 0.4.
- `filament_diameter_mm` defaults to 1.75.
- The profile path is saved in BenchBear as `config_path`.
- For a box bed, `bounds.bed_x_mm`, `bed_y_mm` and `max_z_mm` are used.
- For a delta bed, if `bed_x_mm` is missing or 0, BenchBear uses
  `bed_radius_mm`. If that is missing, it uses `delta_radius_mm`.
  Diameter is `2 * radius`. A delta volume is shown as `Round <diameter> x <height> mm`.
- Sync matches an existing printer by `slicebear_id`, then by `config_path`.

BenchBear can read a profile added by SliceBear after the next Sync. BenchBear
cannot create or change a profile file.

## 5. REST API

Default base: `http://127.0.0.1:8090`

- Local only. No authentication.
- JSON request and response bodies.
- Error body: `{"error":"message"}`.
- CORS is enabled.
- The port can change with `benchbear serve --port <port>`.

### Endpoints

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/api/printing` | Spools, printers, jobs, summary and SliceBear status |
| POST | `/api/printing/filament` | Create or update a spool |
| DELETE | `/api/printing/filament/{id}` | Delete a spool |
| POST | `/api/printing/filament/{id}/use` | Remove grams from a spool |
| POST | `/api/printing/filament/{id}/refill` | Add grams to a spool |
| POST | `/api/printing/machines` | Create or update a printer |
| DELETE | `/api/printing/machines/{id}` | Delete a printer |
| POST | `/api/printing/jobs` | Create or update a print job |
| PUT | `/api/printing/jobs/{id}` | Update a print job |
| POST | `/api/printing/jobs/{id}/status` | Set job status |
| DELETE | `/api/printing/jobs/{id}` | Delete a job |
| POST | `/api/printing/slicebear/sync` | Read SliceBear files into BenchBear |
| POST | `/api/printing/slicebear/resolve` | Apply choices for Sync conflicts |
| POST | `/api/printing/slicebear/push` | Merge BenchBear spools into `filament.toml` |

### Overview response

`GET /api/printing` returns:

```json
{
  "spools": [],
  "machines": [],
  "jobs": [],
  "summary": {
    "spools": 0,
    "machines": 0,
    "jobs": 0,
    "low_filament": 0,
    "grams_left": 0.0,
    "grams_full": 0.0
  },
  "slicebear": {
    "detected": true,
    "base_dir": "/home/user/.config/slicebear",
    "filament_file": "/home/user/.config/slicebear/filament.toml",
    "profile_dir": "/home/user/.local/share/slicebear/configs",
    "spool_count": 1,
    "machine_count": 2
  }
}
```

A spool has this shape:

```json
{
  "id": 2,
  "name": "Test PLA",
  "material": "pla",
  "color_name": "Black",
  "color_hex": "#123456",
  "brand": "",
  "diameter_mm": 1.75,
  "full_g": 1000.0,
  "remaining_g": 940.0,
  "percent_left": 94.0,
  "price": 0.0,
  "location": "",
  "link": "",
  "notes": "",
  "slicebear_id": "3",
  "default_settings": {
    "nozzle_temp_c": 212.0,
    "flow_ratio": 0.98
  },
  "machine_settings": {
    "bearpole": {
      "nozzle_temp_c": 215.0,
      "pressure_advance": 0.04,
      "retract_mm": 0.8
    }
  },
  "created_at": "2026-12-14T00:00:00Z",
  "updated_at": "2026-12-14T00:00:00Z"
}
```

### Upsert a spool

`POST /api/printing/filament`

```json
{
  "id": 2,
  "name": "Test PLA",
  "material": "pla",
  "color_name": "Black",
  "color_hex": "#123456",
  "brand": "",
  "diameter_mm": 1.75,
  "full_g": 1000,
  "remaining_g": 940,
  "price": 0,
  "location": "",
  "link": "",
  "notes": "",
  "slicebear_id": "3",
  "default_settings": {
    "nozzle_temp_c": 212.0,
    "flow_ratio": 0.98
  },
  "machine_settings": {
    "bearpole": {
      "nozzle_temp_c": 215.0,
      "pressure_advance": 0.04,
      "retract_mm": 0.8
    }
  }
}
```

Rules:

- `name` is required.
- With `id`, BenchBear updates that row.
- Without `id` but with `slicebear_id`, BenchBear updates the row with that
  `slicebear_id`.
- `default_settings` and `machine_settings` are optional (`{}` / omitted keeps empty
  overrides, persisted as JSON in `filament_spools.calibration_json`) and
  participate in two-way sync conflict detection.
- This is a full replace. Send every field you want to keep. Missing fields use
  defaults and can erase values.
- `id` is a BenchBear ID. `slicebear_id` is the integer from `filament.toml`,
  stored as a string.

### Use and refill

```json
{ "grams": 50 }
```

- Use never goes below 0.
- Refill never goes above `full_g`.
- Both return the updated spool.
- Both write an entry to `data/audit.jsonl`. Use writes `use_filament` with
  `used_g` and `left_g`. Refill writes `refill_filament` with `added_g` and
  `left_g`. A done job deduction writes a `use_filament` entry too.

### Upsert a printer

`POST /api/printing/machines`

```json
{
  "name": "Bearpole",
  "kinematics": "delta",
  "firmware": "klipper",
  "nozzle_mm": 0.4,
  "filament_mm": 1.75,
  "bed_x_mm": 260,
  "bed_y_mm": 260,
  "bed_z_mm": 337,
  "config_path": "/home/user/.local/share/slicebear/configs/bearpole.toml",
  "slicebear_id": "bearpole",
  "notes": ""
}
```

Send `id` to update a known BenchBear row. Without `id`, BenchBear matches by
`slicebear_id`, then by `config_path`.

### Sync and push

`POST /api/printing/slicebear/sync`

```json
{
  "ok": true,
  "spools": 1,
  "machines": 2,
  "kept_spools": 1,
  "kept_machines": 0,
  "stay_deleted": 0,
  "conflicts": [
    {
      "kind": "spool",
      "key": "3",
      "name": "PLA Black",
      "fields": ["remaining_g"],
      "local": { "remaining_g": 800.0 },
      "remote": { "remaining_g": 600.0 }
    }
  ],
  "status": { "...": "..." }
}
```

Sync applies records that changed on only one side. A record that changed on both
sides is returned in `conflicts` and is not written. The user chooses in the 3D
Printing tab.

If BenchBear no longer has a record that it synced before, Sync returns a conflict
with `"local": null`. The `remote` object holds the SliceBear values. `"choice":
"local"` keeps the delete. `"choice": "remote"` adds the record back. A tombstone
in the sync baseline keeps the record deleted.

The baseline stores the SliceBear values that were current when the delete was
kept. Sync asks again when those values change, so the delete can be undone.
`"choice": "local"` keeps the delete and stores the new values. `"choice":
"remote"` adds the record back and removes the tombstone.

If SliceBear no longer has the record, Sync removes the tombstone and its stored
values. The baseline does not keep keys for records that are gone.

A kept delete counts in `stay_deleted`, not in `kept_spools` or `kept_machines`.
Each later Sync reports the same count, so the user can see that the record stays
deleted. A delete with no choice yet counts in none of these fields; it comes back
in `conflicts`.

`POST /api/printing/slicebear/resolve`

```json
{
  "choices": [
    { "kind": "spool", "key": "3", "choice": "local" },
    { "kind": "machine", "key": "id:testprinter", "choice": "remote" }
  ]
}
```

- `kind` is `spool` or `machine`.
- `key` is the value from the Sync conflict.
- `choice` is `local` for BenchBear or `remote` for SliceBear.

The response has the same shape as Sync. If a conflict has no choice, it is
returned again in `conflicts`.

`POST /api/printing/slicebear/push`

```json
{
  "ok": true,
  "path": "/home/user/.config/slicebear/filament.toml"
}
```

Sync returns counts and conflicts, not the imported records. Call `GET
/api/printing` after it.

### Print jobs

Kinds: `stl`, `gcode`, `project`.

Statuses: `queued`, `printing`, `done`, `failed`.

```json
{
  "title": "Test bracket",
  "kind": "stl",
  "status": "queued",
  "file_path": "/tmp/test-bracket.gcode",
  "machine_id": 3,
  "spool_id": 2,
  "part_sku": "MCU-017",
  "grams_used": 50,
  "minutes": 30,
  "notes": ""
}
```

- `part_sku` must match an existing BenchBear part, or be empty.
- When a job becomes `done` with a spool and grams above 0, BenchBear deducts the
  grams once.
- `POST /api/printing/jobs/{id}/status` takes `{"status":"done"}`.

## 6. Field mapping

| SliceBear TOML | BenchBear field | Direction |
| --- | --- | --- |
| `spools[].id` | `slicebear_id` (string) | Both |
| `spools[].name` | `name` | Both |
| `spools[].material` | `material` | Both |
| `spools[].color_name` | `color_name` | Both |
| `spools[].color` | `color_hex` | Both |
| `spools[].full_g` | `full_g` | Both |
| `spools[].remaining_g` | `remaining_g` | Both |
| `spools[].link` | `link` | Both |
| `spools[].notes` | `notes` | Both |
| `spools[].{nozzle_temp_c, bed_temp_c, flow_ratio, max_volumetric_flow_mm3_s, pressure_advance, retract_mm, wipe_mm}` | `default_settings` (in `calibration_json`) | Both |
| `spools[].machines.<machine_id>.*` | `machine_settings.<machine_id>` (in `calibration_json`) | Both |
| not stored | `brand`, `price`, `location`, `diameter_mm` | BenchBear only |
| not stored | `percent_left`, timestamps | BenchBear only |
| `machine.id` | `slicebear_id` | Read only |
| `machine.name` | `name` | Read only |
| `machine.kinematics` | `kinematics` | Read only |
| `machine.firmware` | `firmware` | Read only |
| `machine.nozzle_diameter_mm` | `nozzle_mm` | Read only |
| `machine.filament_diameter_mm` | `filament_mm` | Read only |
| `bounds.bed_x_mm`, `bed_y_mm`, `max_z_mm` | bed size | Read only |
| `bounds.bed_radius_mm` or `delta_radius_mm` | bed diameter | Read only |
| file path | `config_path` | Read only |

## 7. Work for the SliceBear agent

Use the file bridge first. It is the smallest change and it does not need BenchBear
to run. SliceBear may already read and write `filament.toml`. If it does, check
its writer against these rules.

### Minimum SliceBear changes

1. Keep spool IDs stable. Never renumber existing spools.
2. When adding a spool, take `next_id`, use it for the new `id`, and increment
   `next_id`.
3. Keep `selected` pointing to an existing ID, or omit it.
4. Write `filament.toml` atomically: write a temporary file, then rename it.
5. Do not drop fields or spools that your version does not understand.
6. Reload `filament.toml` after BenchBear Push runs.
7. BenchBear Push keeps unknown keys, but do not rely on BenchBear to understand
   them. Keep important SliceBear state in a file BenchBear does not rewrite.
8. When reading printer profiles, keep the `[machine]` table and `machine.name`.
   BenchBear ignores a file without them.
9. Do not sync on a timer. Sync and Push only when the user asks for them.

### Optional SliceBear buttons

- **Send to BenchBear:** call `POST /api/printing/slicebear/sync`. This imports the
  SliceBear file into BenchBear. BenchBear shows the new data after its next load
  or refresh. If the response has `conflicts`, do not choose a value in SliceBear.
  Tell the user to resolve it in the BenchBear 3D Printing tab.
- **Get from BenchBear:** call `POST /api/printing/slicebear/push`, then reload
  `filament.toml`. This merges BenchBear spools into the SliceBear file.

Both calls need BenchBear running. If the call fails, show a message and keep the
local file. Do not block the app. After Push, reload `filament.toml` before the
next save. An old in-memory copy can overwrite the merged file.

An HTTP-only bridge is also possible:

1. Read `GET /api/printing`.
2. Match spools by `slicebear_id`.
3. Update with `POST /api/printing/filament`, sending all fields.
4. Create new spools with `slicebear_id` set to the new TOML ID.

Do not use the HTTP bridge for printers unless you send a full printer object.
BenchBear replaces the whole row.

### Conflict policy

BenchBear Sync owns and implements the conflict prompt. SliceBear must not build a
second prompt or pick a winner on its own. The prompt is in the BenchBear 3D
Printing tab.

- Keep both values available to the user.
- Apply a result only after BenchBear Sync returns it.
- Never silently drop a spool that exists on only one side.

BenchBear Push already keeps SliceBear-only spools. BenchBear Sync keeps a local
edit when only BenchBear changed the record. It asks when both sides changed. It
also asks when BenchBear deleted a record that it synced before. "Keep BenchBear"
keeps the delete. "Use SliceBear" adds the record back. It asks again if the
SliceBear record changes later, so the user is never stuck with a kept delete.

### Test checklist for SliceBear

- Add a spool in SliceBear after the last BenchBear sync. Run BenchBear Push.
  The new spool must still be in the file.
- Add an unknown top-level key and an unknown key on a spool. Run BenchBear Push.
  Both keys must still be in the file.
- Run a round trip. Every spool keeps its ID, weight, color, link and notes.
- Change the same spool in both apps. Run Sync. BenchBear must ask and must not
  write either value until the user chooses.
- Keep `selected` and `next_id` valid.
- Add a printer profile. BenchBear Sync must show it once.
- Add a delta profile with `bed_radius_mm`. BenchBear must show a round volume.
- Put a file without `[machine]` in the profile folder. BenchBear must skip it.
- Corrupt `filament.toml`. BenchBear Push must fail and leave the file unchanged.
- Stop BenchBear. The SliceBear buttons must show an error and keep working offline.
- Start two writes at the same time. The result must be one complete file, not a
  mix. Use atomic rename.

## 8. Verification commands

Build and test:

```bash
cargo build --locked
cargo test --locked printing::
cargo test --locked per_machine_spool_calibration_syncs_and_pushes_cleanly
cargo test --locked db::tests::spool_remaining_clamps_and_refill_stops_at_full
cargo test --locked db::tests::done_job_deducts_filament_once
```

Run against temporary folders. Never point a test at the user's real SliceBear
config.

```bash
mkdir -p /tmp/sb-test /tmp/bb-test
cp ~/.config/slicebear/filament.toml /tmp/sb-test/filament.toml
SLICEBEAR_DIR=/tmp/sb-test ./target/debug/benchbear serve \
  --port 18092 --data-dir /tmp/bb-test
```

In another shell:

```bash
curl -s http://127.0.0.1:18092/api/printing
curl -s -X POST http://127.0.0.1:18092/api/printing/slicebear/sync
curl -s -X POST http://127.0.0.1:18092/api/printing/slicebear/push
cat /tmp/sb-test/filament.toml
```

## 9. Definition of done for the SliceBear side

The SliceBear side is done when:

1. It keeps spool IDs stable across save, sync and push.
2. It keeps every valid spool, and it does not lose SliceBear-only data when
   BenchBear Push writes the file.
3. `selected` and `next_id` stay valid.
4. It writes `filament.toml` atomically.
5. It reloads the file after a BenchBear Push.
6. It shows a clear error when BenchBear is offline.
7. It does not build its own conflict prompt. Conflict choices stay in BenchBear
   Sync.
8. The test checklist above passes.
