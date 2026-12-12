# Folder Depth Budget

Find excessive nesting and long relative paths in a portable, offline file inventory.

![Sample run from Folder Depth Budget](docs/demo.webp)

## Run

Install PowerShell 7 or newer. Run these commands from the repository root.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Replace `sample.json` with a JSON file following the same structure. The app prints a JSON report to standard output.

Paste unique slash-separated relative file paths. Depth counts parent directories. Length counts UTF-16 code units including separators. The tool reads only the input inventory.

The report includes the deepest and longest paths’ measurements across the entire inventory, so you can see how close it is to the limits even when there are no findings. Both measurements are zero for an empty inventory. Whitespace-only components and control characters are invalid.

## Verify

Run `python check.py` with Python 3.11 or newer after the build step when applicable. The check verifies the bundled scenario and confirms that an invalid input returns an error.
