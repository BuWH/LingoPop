# LingoPop

A lightweight macOS menu bar tool for text translation and Japanese language learning. Select text anywhere, press `Cmd+Shift+T`, and get instant results in a floating panel.

## Features

- **Auto Translate** - Translate selected text to your target language using any OpenAI-compatible LLM API
- **Japanese Helper** - Japanese learning assistant that provides:
  - Furigana readings for kanji
  - Translation (Chinese <-> Japanese, auto-detected)
  - Grammar point explanations

## Requirements

- macOS 14.0+
- Xcode 15+ (for building)
- An OpenAI-compatible API key

## Build & Run

### Using Xcode

```bash
# Install xcodegen if needed
brew install xcodegen

# Generate Xcode project
cd LingoPop
xcodegen generate

# Open in Xcode
open LingoPop.xcodeproj
```

### Using Swift Package Manager

```bash
swift build
# The binary will be at .build/debug/LingoPop
```

## Setup

1. Launch LingoPop - it appears as a menu bar icon
2. Open Settings (click menu bar icon -> Settings, or `Cmd+,`)
3. Enter your API key and endpoint
4. Grant Accessibility permission when prompted

## Usage

1. Select any text in any application
2. Press `Cmd+Shift+T`
3. Choose an action:
   - **Auto Translate** - translates to your configured target language
   - **Japanese Helper** - provides reading, translation, and grammar analysis
4. View results in the floating panel
5. Click "Copy" to copy the result

## Configuration

| Setting | Default | Description |
|---------|---------|-------------|
| API Key | - | Your OpenAI-compatible API key |
| API Endpoint | `https://api.openai.com/v1` | API endpoint URL |
| Model | `gpt-4.1-mini` | Model to use |
| Target Language | Chinese Simplified | For Auto Translate mode |

## License

MIT
