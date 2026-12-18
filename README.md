# PaperInsight-Word

> Turn scientific papers into editable Word documents with Codex, your templates, and page-by-page visual review.

**Author** [@DaColumbidae24](https://github.com/DaColumbidae24)

**License** MIT

---

## 📖 Project overview

PaperInsight-Word runs in a Codex session with native image viewing. It reads each paper, matches research articles and reviews to your Word templates, and writes an interpretation in Chinese by default. You can request English or another output language in your prompt.

Codex examines the figures in the session and independently extracts the original legends from the PDF. When an image and a legend disagree, the interpretation follows the legend and flags the discrepancy. If the legend is missing, the corresponding conclusion stays pending.

## 🚀 Quick start on Windows

1. Install the Codex CLI using npm and sign in. Choose a session that supports image viewing. The Windows launcher uses the npm installation at `%APPDATA%\npm\codex.cmd`.
2. Clone the repository and install the local document and rendering libraries in your Python environment.

   ```powershell
   git clone https://github.com/DaColumbidae24/PaperInsight-Word.git
   cd PaperInsight-Word
   python -m pip install python-docx pypdf pdfplumber pypdfium2 Pillow
   ```

3. Provide Word templates in `Templates/Research/` and `Templates/Review/`. Place your paper PDFs in `Inputs/`. To inspect the finished layout, the session also needs a local way to export Word documents to PDF, such as Word or LibreOffice.
4. Run `start_PaperInsight.bat`. It creates a separate backup, copies the task prompt to the clipboard, and opens Codex in the project directory. Paste the prompt with **Ctrl+V**, add any language or paper selection preferences, and press **Enter**.

You can also open this folder in Codex and ask it to process the PDFs in `Inputs/` following `AGENTS.md`. The batch file handles the automatic startup backup.

## 🔎 What gets verified

- **Existing work.** Codex checks the paper's output folder before reading the PDF. Ask for regeneration explicitly to replace completed work.
- **Article type.** Codex selects research or review templates and reports its decision. Ambiguous cases wait for clarification while other papers proceed.
- **Figure evidence.** Codex views individual panels, records observations separately from the extracted legends, and checks the original text for support.
- **Page layout.** Codex reviews every rendered page for character display, figures, captions, tables, and pagination. It identifies any figures or pages that still need manual review.

The optional Python helper validates project-relative image paths for the session viewer. For example, once you have rendered an image, run

```powershell
python -m agent_vision paths "temp/Example paper/page-01.png"
```

The command prints the verified path. Open that path with the image viewer in Codex to perform the visual check. The helper runs locally and requires only the Python standard library. Native vision uses the current Codex session and requires no separate vision API key.

## 📂 Project files

| Path | Purpose |
| --- | --- |
| [AGENTS.md](AGENTS.md) · [AGENTS_zh.md](AGENTS_zh.md) | English project instructions and their Chinese source |
| [start_PaperInsight.bat](start_PaperInsight.bat) | Windows launcher and automatic backup |
| [agent_vision.py](agent_vision.py) | Local path validation for image review |
| `Templates/Research/` · `Templates/Review/` | Your read-only Word templates |
| `Inputs/` | Source papers and supporting Word documents |
| `Outputs/<paper name>/` | Final editable Word documents |
| `temp/<paper name>/` | Inspection PDFs, rendered pages, and intermediate files |
| `Backups/` | Separate snapshots for recovery |

Git ignores the contents of the working folders above except for directory placeholders. The rule synchronization instructions in `AGENTS.md` refer to the maintainer's local publishing setup. Reading papers requires only the project files and the tools described above.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/DaColumbidae24/PaperInsight-Word/issues).

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
