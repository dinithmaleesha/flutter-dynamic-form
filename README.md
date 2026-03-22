# Flutter Dynamic Form

A full-stack tutorial project that demonstrates how to build a **server-driven dynamic form system** using Flutter (Web + Android) and a NestJS backend.

Forms are defined as JSON on the server. The Flutter app fetches and renders them at runtime, with no app update required to change a form.

---

## What is a Dynamic Form?

A **dynamic form** is a form whose structure (fields, labels, types, validation rules) is not hardcoded in the client. Instead, the client receives a **JSON schema** from a server and renders the appropriate UI from it.

```json
{
  "id": "registration",
  "title": "User Registration",
  "fields": [
    {
      "id": "email",
      "label": "Email Address",
      "type": "text",
      "validations": [
        { "type": "required", "message": "Email is required" },
        { "type": "email",    "message": "Must be a valid email" }
      ]
    }
  ]
}
```

The client does not know what fields are coming. It reads the schema and builds the form on the fly.

---

## Why Use Dynamic Forms?

### The problem with static forms

In a traditional app, every form is hardcoded. If a product team wants to add a new field, change a label, or update a validation rule, a developer has to change the code, submit a PR, wait for review, and release a new app version. On mobile, users also have to update the app.

That's a lot of overhead for something as simple as renaming a field.

### What dynamic forms solve

| Scenario | Static Form | Dynamic Form |
|---|---|---|
| Add a new field | Code change + release | Update JSON on server |
| Change validation rule | Code change + release | Update JSON on server |
| Run an A/B test with different form layouts | Requires feature flags + code | Serve different JSON per user segment |
| Support multiple form types from one screen | Hard to scale | Just add a new JSON file |
| Localize field labels | Requires i18n in code | Server sends the correct language |

---

## Real-World Use Cases

- **Onboarding flows**: different questions based on user role or plan
- **Survey and feedback tools**: marketing teams change surveys without waiting for developers
- **Healthcare intake forms**: patient forms that vary by clinic, specialty, or region
- **Insurance and finance**: quote forms with conditional fields depending on product type
- **Admin dashboards**: internal tools where non-technical teams configure their own data entry screens
- **E-commerce checkout**: shipping/billing forms that adapt by country (different postal code rules, etc.)
- **Low-code / no-code platforms**: the entire premise is dynamic forms rendered from a schema

---

## Tech Stack

| Layer | Technology | Why |
|---|---|---|
| Mobile & Web | Flutter | Single codebase for Android and Web |
| State management | Riverpod | Predictable, testable, compile-safe providers |
| Backend | NestJS (Node.js + TypeScript) | Structured, scalable, decorator-based REST API |
| Form schema | Flat JSON files | Simple to edit, no database needed for a tutorial |
| HTTP | `package:http` | Lightweight, no code-gen needed |

---

## Project Structure

```
flutter-dynamic-form/
├── app/                          # Flutter application
│   └── lib/
│       ├── main.dart
│       ├── models/               # FormDefinition, FormFieldModel, ValidationRule
│       ├── services/             # HTTP calls to the backend
│       ├── providers/            # Riverpod providers (form list, loaded form, values)
│       ├── utils/                # Pure validation logic
│       ├── screens/              # HomeScreen
│       └── widgets/
│           ├── dynamic_form.dart         # Form renderer (Form + GlobalKey)
│           ├── form_skeleton.dart        # Loading skeleton animation
│           └── fields/                   # One widget per field type
│               ├── text_field_widget.dart
│               ├── number_field_widget.dart
│               ├── dropdown_field_widget.dart
│               ├── radio_field_widget.dart
│               ├── checkbox_field_widget.dart
│               └── date_field_widget.dart
│
└── backend/                      # NestJS API
    ├── src/
    │   ├── main.ts               # Bootstrap, CORS, global prefix /api
    │   ├── app.module.ts
    │   └── forms/
    │       ├── forms.module.ts
    │       ├── forms.controller.ts   # GET /api/forms, GET /api/forms/:id
    │       └── forms.service.ts      # Reads JSON files from disk
    └── data/
        └── forms/                # JSON form definitions
            ├── registration.json
            ├── job-application.json
            └── feedback.json
```

---

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/forms` | Returns a list of available form IDs |
| `GET` | `/api/forms/:id` | Returns the full JSON schema for a form |

---

## Form Schema Reference

```json
{
  "id": "string",
  "title": "string",
  "fields": [
    {
      "id": "string",
      "label": "string",
      "type": "text | number | dropdown | checkbox | radio | date",
      "placeholder": "string (optional)",
      "options": ["string"] ,
      "validations": [
        {
          "type": "required | minLength | maxLength | min | max | email | pattern",
          "message": "string",
          "value": "number or string (for rules that need a threshold)"
        }
      ]
    }
  ]
}
```

---

## Getting Started

### Prerequisites

- Flutter SDK (≥ 3.9)
- Node.js (≥ 18) and npm
- Chrome browser (for Flutter web)

### 1. Start the backend

```bash
cd backend
npm install
npm run start:dev
# API is now running at http://localhost:3000/api
```

### 2. Run the Flutter app

**Web (Chrome)**
```bash
cd app
flutter pub get
flutter run -d chrome
```

**Android device / emulator**

Before running, update the base URL in `app/lib/services/api_service.dart`:

```dart
// For Android emulator:
static const String _baseUrl = 'http://10.0.2.2:3000/api';

// For a physical device (use your machine's local IP):
static const String _baseUrl = 'http://192.168.x.x:3000/api';
```

Then run:
```bash
flutter run -d <your-device-id>
```

### 3. Add a new form

Create a new `.json` file in `backend/data/forms/`. It will appear in the dropdown automatically with no backend or Flutter code changes needed.

---

## How It Works

```
┌─────────────────────────────────────────┐
│              Flutter App                │
│                                         │
│  [Dropdown] registration ▾  [Get]       │
│                                         │
│  ┌───────────────────────────────────┐  │
│  │  User Registration                │  │
│  │                                   │  │
│  │  Full Name  [________________]    │  │
│  │  Email      [________________]    │  │
│  │  Age        [________________]    │  │
│  │  Gender     ○ Male  ○ Female      │  │
│  │  Country    [Select ▾]            │  │
│  │  Birthdate  [Pick date 📅]        │  │
│  │  ☐ I agree to the Terms           │  │
│  │                                   │  │
│  │  [Submit Form →]                  │  │
│  └───────────────────────────────────┘  │
└────────────────────┬────────────────────┘
                     │ GET /api/forms/registration
                     ▼
┌─────────────────────────────────────────┐
│              NestJS Backend             │
│                                         │
│  reads → data/forms/registration.json   │
│  returns → JSON schema                  │
└─────────────────────────────────────────┘
```

1. The app calls `GET /api/forms` to populate the dropdown
2. User selects a form and taps **Get**
3. The app calls `GET /api/forms/:id` and gets the JSON schema
4. The `DynamicForm` widget iterates over `fields[]` and renders the matching widget for each `type`
5. Validation rules from the JSON are applied in real time using Flutter's `Form` + `FormField` system
6. On submit, all fields validate inline with no toast and no redirect

---

## Key Implementation Details

### Validation is data, not code

Every validation rule lives in the JSON schema. The Flutter app has one generic `validate()` function that interprets any rule:

```dart
// utils/validator.dart
String? validate(dynamic value, List<ValidationRule> rules, FieldType type) {
  for (final rule in rules) {
    // checks: required, minLength, maxLength, min, max, email, pattern
  }
}
```

Adding a new validation type means updating `validator.dart` once, and every form that uses that rule type gets it automatically.

### Flutter Form + FormField for inline errors

Each field widget is a thin wrapper around Flutter's `FormField<T>`. The parent `DynamicForm` holds a `GlobalKey<FormState>`. On submit:

```dart
if (_formKey.currentState!.validate()) {   // shows inline errors on all fields
  _formKey.currentState!.save();           // collects values via onSaved callbacks
  // show success dialog
}
```

`autovalidateMode: AutovalidateMode.onUserInteraction` means errors appear as the user fills in the form, not only on submit.

---

