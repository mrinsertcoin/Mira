# Mira

Mira is a Flutter-based conversational memory-support assistant designed for people with dementia and cognitive decline.

The application combines voice interaction, contextual AI conversation handling, and caregiver reporting tools into an accessibility-focused interface.

---

## Features

- AI-powered voice conversations
- Context-aware memory support
- Local LLM support via Ollama
- Weekly caregiver/family reports
- Multiple user roles
- Cross-platform Flutter frontend

---

## Tech Stack

### Frontend
- Flutter
- Dart

### AI / Backend
- Ollama
- Local LLM integration

---

## Project Structure

```text
lib/
├── active_conversation_screen.dart
├── context_filter_service.dart
├── conversation_service.dart
├── home_screen.dart
├── llm_voice_handler.dart
├── model_service.dart
├── report_screen.dart
├── report_service.dart
├── settings_screen.dart
├── voice_service.dart
└── welcome_screen.dart
```

---

## Getting Started

### Install dependencies

```bash
flutter pub get
```

### Start Ollama

```bash
ollama serve
```

Load a model:

```bash
ollama run mistral
```

### Run the application

```bash
flutter run -d macos
```

---

## Status

Recovered prototype repository after partial data loss.

Some configuration files and assets may still need reconstruction.

---

## License

MIT