# Raycast settings

Raycast stores settings in an encrypted SQLite database and a binary plist
under `~/Library/Application Support/com.raycast.macos/`. These are tied to the
machine/account and cannot be symlinked with Stow. The only portable mechanism
is Raycast's own export/import.

## Export (source machine)

1. Raycast → Settings → Advanced → Export Settings & Data
2. Choose a destination and (recommended) set a password.
3. Save the resulting `.rayconfig` file into this `raycast/` folder.
4. **Before committing**, verify the export does not contain plaintext secrets
   from extensions (snippets, quicklinks, credentials). If it might, keep it
   password-protected and confirm before committing.

## Import (target machine)

1. Copy the `.rayconfig` from this folder.
2. Raycast → Settings → Advanced → Import Settings & Data → select the file.

## Note

The `.rayconfig` is not auto-synced. Re-export after meaningful settings changes.
