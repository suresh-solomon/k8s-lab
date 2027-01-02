# Documentation & MkDocs Standards

## File & Folder Naming
- Use lowercase `kebab-case` for all `.md` files and directories (e.g., `step-02-jumpbox-setup.md`).
- Remove spaces and special characters from filenames.
- Rename files that has logical ordering prefixes to something suitable(e.g., `01-`, `02-`).

## MkDocs Configuration (`mkdocs.yml`)
- Configure `docs_dir` appropriately (note: if `mkdocs.yml` is in the root alongside the markdown folders, set `docs_dir: .` or move docs into a `docs/` subfolder).
- Build a clean, hierarchical `nav:` section matching the renamed files and folders.
- Use clear, human-readable titles in the `nav` mapping.

## Markdown Content Standards
- Start every `.md` file with a single `# H1` title.
- Use clear, concise technical writing with active voice.
- Format all terminal commands, file paths, and configs in fenced code blocks with language tags (e.g., `bash`, `yaml`).
- Fix broken relative links if filenames change.
- where scripts files exist , convert to appropriate MD file preserving the code with explaination on how to run.