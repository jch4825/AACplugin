# AAC Card Maker

`aac-card-maker` is a Codex plugin whose `create-aac-cards` skill creates profile-adapted AAC artwork and passes card data to a deterministic offline A4 HTML editor.

## Runtime requirements

- Codex with this plugin installed
- Windows PowerShell 5.1 or later for initial HTML generation
- A current Chrome or Edge browser for offline editing and printing
- Local image files for the cards

Codex image generation and the browser's Save as PDF option are optional. Node.js, npm, Python, a web server, database, external JavaScript package, separate OpenAI API key, and separate PDF program are not required at runtime.

## Build an HTML file

Prepare UTF-8 JSON matching [sample-cards.json](examples/sample-cards.json), then run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File plugins/aac-card-maker/scripts/build-aac-html.ps1 -InputJson plugins/aac-card-maker/examples/sample-cards.json -OutputHtml result.html
```

The builder resolves images relative to the JSON file, embeds them, and refuses to overwrite an existing output.

## Edit and print

Open the generated HTML in Chrome or Edge. It works without a server or internet connection.

- Choose 1, 2, 4, or 8 cards per A4 page.
- Use **전체 글자 크기** to change every card label together.
- Double-click a picture to show its blue outline and corner handles.
- Drag the picture to reposition it inside the clipped image frame.
- Drag a corner handle to resize proportionally.
- Replace, clone, delete, or reorder cards from each card's controls.
- Use **HTML 저장** to preserve labels, layout, font size, images, positions, and scales.
- Use **인쇄** for A4 output or the browser's PDF destination. Editing controls do not print.

The skill uses pseudonymous profiles and does not request real names or diagnoses by default. It does not overwrite an existing profile or output HTML without explicit approval.

See the generated [sample AAC cards](examples/sample-aac-cards.html).
